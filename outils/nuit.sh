#!/usr/bin/env bash
# Mode nuit : enchaîne les sprints d'un projet sans le responsable, une conversation neuve par US.
#
#   ./outils/nuit.sh <projet> <premier sprint> <dernier sprint>
#   ex. FIN_HEURE=08:00 ./outils/nuit.sh mon-projet 5 12
#
# - Chaque US = une conversation neuve (petite, donc moins de consommation) : l'agent relit
#   CLAUDE.md, STATUT.md et ses skills, fait l'US, commite. Puis une conversation de fin de
#   sprint : securite, relecture, agent relecteur.
# - Limite d'usage atteinte : attend l'heure annoncée, puis reprend la même conversation.
# - Une US qui a besoin du responsable est SAUTÉE (notée) et la nuit continue. Un sprint BLOQUÉ
#   est noté et la nuit passe au suivant.
# - La nuit s'arrête : à FIN_HEURE (heure de Paris), au plafond MAX_USD, ou après 3 arrêts
#   anormaux de suite (agent en panne).
# - Le matin : projets/<projet>/RAPPORT-NUIT.md.
# Variables : FIN_HEURE (ex. 08:00, défaut : pas d'heure de fin), MAX_USD (défaut 400, coût cumulé
# au tarif API : avec un abonnement, ce n'est pas de l'argent dépensé), CLAUDE_BIN (pour les tests).
set -uo pipefail

PROJET="${1:?projet manquant}"; DEBUT="${2:?premier sprint manquant}"; FIN="${3:?dernier sprint manquant}"
RACINE="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE_BIN="${CLAUDE_BIN:-$(command -v claude || echo "$HOME/.local/bin/claude")}"
MAX_USD="${MAX_USD:-400}"; FIN_HEURE="${FIN_HEURE:-}"
RUNS="$RACINE/.runs"; RAPPORT="$RACINE/projets/$PROJET/RAPPORT-NUIT.md"; VERROU="$RUNS/nuit.lock"
US_FILE="$RACINE/projets/$PROJET/conception/05-user-stories.md"

[ -d "$RACINE/projets/$PROJET" ] || { echo "Projet introuvable : projets/$PROJET"; exit 1; }
mkdir -p "$RUNS"
exec 9>"$VERROU"; flock -n 9 || { echo "Une nuit tourne déjà."; exit 1; }
cd "$RACINE" || exit 1

COUT_TOTAL=0; ANORMAUX=0; ARRET=""
ecrire() { printf '%s\n' "$*" >> "$RAPPORT"; }

# Heure de fin (Paris) → epoch. Vide = pas de limite.
FIN_EPOCH=0
if [ -n "$FIN_HEURE" ]; then
  FIN_EPOCH=$(python3 -I - "$FIN_HEURE" <<'PY'
import sys, datetime as dt
from zoneinfo import ZoneInfo
h, m = map(int, sys.argv[1].split(":")); tz = ZoneInfo("Europe/Paris")
now = dt.datetime.now(tz); fin = now.replace(hour=h, minute=m, second=0, microsecond=0)
if fin <= now: fin += dt.timedelta(days=1)
print(int(fin.timestamp()))
PY
)
fi
trop_tard() { [ "$FIN_EPOCH" -gt 0 ] && [ "$(( $(date +%s) + ${1:-0} ))" -ge "$FIN_EPOCH" ]; }

# Les US d'un sprint, dans l'ordre du fichier (ex. 5.1 5.2 5.3).
lister_us() { python3 -I - "$US_FILE" "$1" <<'PY'
import re, sys
texte = open(sys.argv[1], encoding="utf-8").read(); n = sys.argv[2]
m = re.search(rf"^## SPRINT {n}\b.*?(?=^## |\Z)", texte, re.M | re.S)
vus = []
for us in re.findall(rf"\bUS{n}\.(\d+)\b", m.group(0) if m else ""):
    if us not in vus: vus.append(us)
print(" ".join(f"{n}.{u}" for u in vus))
PY
}

# Lit un journal stream-json : session, coût (déjà cumulé sur la session), texte final.
lire_resultat() { python3 -I - "$1" <<'PY'
import json, sys
sid, cout, texte = "", 0.0, ""
for ligne in open(sys.argv[1], encoding="utf-8", errors="replace"):
    try: d = json.loads(ligne)
    except Exception: continue
    sid = d.get("session_id") or sid
    if d.get("type") == "result":
        cout = max(cout, float(d.get("total_cost_usd") or 0))
        texte = d.get("result") or texte
print(sid); print(f"{cout:.2f}"); print(texte.replace("\n", "\\n"))
PY
}

# « resets 3:20pm (UTC) » → secondes à attendre (+ 2 min de marge). Rien trouvé → 1 h.
attente_limite() { python3 -I - "$1" <<'PY'
import re, sys, datetime as dt
m = re.search(r"resets\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?", sys.argv[1], re.I)
now = dt.datetime.now(dt.timezone.utc)
if not m: print(3600); sys.exit()
h, mi, ap = int(m.group(1)), int(m.group(2) or 0), (m.group(3) or "").lower()
if ap == "pm" and h != 12: h += 12
if ap == "am" and h == 12: h = 0
cible = now.replace(hour=h % 24, minute=mi, second=0, microsecond=0)
if cible <= now: cible += dt.timedelta(days=1)
print(int((cible - now).total_seconds()) + 120)
PY
}

# Une conversation de l'agent, jusqu'à une ligne de fin attendue.
#   tache <nom court> <consigne> <motif FINI> <motif SAUTÉ/BLOQUÉ>
# Résultat dans ETAT (FINI, PAS FINI = sautée ou bloquée, POINT D'ARRÊT, ARRÊT ANORMAL, HEURE DE FIN) et TEXTE.
tache() {
  local NOM="$1" CONSIGNE="$2" OK="$3" KO="$4" SESSION="" ESSAIS=0 COUT=0 AVANT=$COUT_TOTAL DEBUT_S REPRISE="" C JOURNAL S FIN_TXT
  DEBUT_S=$(date +%s); ETAT="ARRÊT ANORMAL"; TEXTE=""
  while :; do
    ESSAIS=$((ESSAIS+1)); JOURNAL="$RUNS/nuit-$PROJET-$NOM-$ESSAIS.jsonl"
    if [ -z "$SESSION" ]; then
      "$CLAUDE_BIN" -p "$CONSIGNE" --permission-mode acceptEdits --output-format stream-json --verbose > "$JOURNAL" 2>>"$RUNS/nuit.err"
    else
      "$CLAUDE_BIN" -p "$REPRISE" --resume "$SESSION" --permission-mode acceptEdits --output-format stream-json --verbose > "$JOURNAL" 2>>"$RUNS/nuit.err"
    fi
    mapfile -t R < <(lire_resultat "$JOURNAL")
    SESSION="${R[0]:-$SESSION}"; C="${R[1]:-0}"; TEXTE="$(printf '%b' "${R[2]:-}")"
    COUT=$(python3 -c "print(round(max($COUT,$C),2))"); COUT_TOTAL=$(python3 -c "print(round($AVANT+$COUT,2))")

    if grep -qiE "hit your .*limit|usage limit" <<<"$TEXTE"; then
      S=$(attente_limite "$TEXTE")
      if trop_tard "$S"; then ETAT="HEURE DE FIN"; ecrire "- $(date '+%H:%M') limite d'usage, reprise prévue après l'heure de fin : arrêt."; break; fi
      ecrire "- $(date '+%H:%M') limite d'usage : pause de $((S/60)) min, puis reprise de la même conversation."
      sleep "$S"; REPRISE="La limite d'usage est levée. Reprends exactement là où tu t'es arrêté, mêmes consignes."; continue
    fi
    if grep -q "POINT D'ARRÊT" <<<"$TEXTE"; then ETAT="POINT D'ARRÊT"; break; fi
    if grep -qE "$OK" <<<"$TEXTE"; then ETAT="FINI"; break; fi
    if grep -qE "$KO" <<<"$TEXTE"; then ETAT="PAS FINI"; break; fi
    if [ "$ESSAIS" -ge 3 ] || [ -z "$SESSION" ]; then ETAT="ARRÊT ANORMAL"; break; fi
    REPRISE="Tu t'es arrêté sans la ligne de fin demandée. Continue jusqu'au bout, puis termine par la ligne de fin de la consigne."
  done
  ecrire "- **$NOM** : $ETAT — $(( ($(date +%s)-DEBUT_S)/60 )) min — $COUT \$ (tarif API) — conversation \`$SESSION\`"
  FIN_TXT=$(printf '%s\n' "$TEXTE" | grep -v '^[[:space:]]*$' | tail -n 4 | sed 's/^/    /')
  [ -n "$FIN_TXT" ] && printf '%s\n' "$FIN_TXT" >> "$RAPPORT"
  if [ "$ETAT" = "ARRÊT ANORMAL" ]; then ANORMAUX=$((ANORMAUX+1)); else ANORMAUX=0; fi
  python3 -c "import sys; sys.exit(0 if $COUT_TOTAL < $MAX_USD else 1)" || ARRET="plafond MAX_USD $MAX_USD \$ atteint ($COUT_TOTAL \$)"
  [ "$ETAT" = "HEURE DE FIN" ] && ARRET="heure de fin $FIN_HEURE"
  [ "$ANORMAUX" -ge 3 ] && ARRET="3 arrêts anormaux de suite"
  return 0
}

ENTETE="Mode nuit (voir CLAUDE.md, section « Mode nuit »). Projet : projets/$PROJET. Le responsable est absent : ne lui demande rien. Relis STATUT.md, CLAUDE.md et tes skills. S'il te manque quelque chose (un paquet npm ou Maven, une image Docker de la stack, un écran de maquette), tu le fais toi-même : version fixée, gratuit, noté dans STATUT.md. Ce qui a vraiment besoin du responsable (un choix fonctionnel, un compte, une clé, de l'argent) : tu le notes dans STATUT.md et l'Issue, tu le laisses de côté et tu continues."
ecrire ""; ecrire "## Nuit du $(date '+%d/%m/%Y %H:%M') : sprints $DEBUT à $FIN${FIN_HEURE:+ (fin à $FIN_HEURE)}"

for (( N=DEBUT; N<=FIN; N++ )); do
  [ -n "$ARRET" ] && break
  trop_tard && { ARRET="heure de fin $FIN_HEURE"; break; }
  ecrire ""; ecrire "### Sprint $N (début $(date '+%H:%M'))"
  LISTE=$(lister_us "$N")

  if [ -z "$LISTE" ]; then
    tache "s$N" "$ENTETE Fais le sprint $N tel qu'il est décrit dans conception/05-user-stories.md (Ping-Pong, un commit par US qui ferme son Issue, fin de sprint : securite, relecture, agent relecteur). Ta dernière ligne doit être exactement « SPRINT $N : FINI » ou « SPRINT $N : BLOQUÉ : <raison> »." \
      "SPRINT $N : FINI" "SPRINT $N : BLOQUÉ"
    continue
  fi

  PREMIERE=1
  for US in $LISTE; do
    [ -n "$ARRET" ] && break
    trop_tard && { ARRET="heure de fin $FIN_HEURE"; break; }
    EN_PLUS=""
    [ "$PREMIERE" = 1 ] && EN_PLUS=" C'est la première US du sprint $N : avant elle, crée les Issues et le jalon du sprint s'ils n'existent pas (skill github-projet), et fais les tâches que STATUT.md place au début du sprint $N."
    tache "us$US" "$ENTETE Sprint $N : fais UNIQUEMENT l'US$US de conception/05-user-stories.md.$EN_PLUS Si elle est déjà faite et prouvée, vérifie-le et dis-le. Sinon : Ping-Pong (back, appel réel, front, navigateur avec la skill verification-ecrans), puis un commit qui ferme son Issue. Arrête ce que tu as lancé (API, Vite, docker compose). Pas de sécurité ni de relecteur maintenant : ils viennent en fin de sprint. Ta dernière ligne doit être exactement « US$US : FINIE » ou « US$US : SAUTÉE : <raison> » (si elle a besoin du responsable : note la question dans STATUT.md et l'Issue)." \
      "US$US : (FINIE|DÉJÀ FAITE)" "US$US : SAUTÉE"
    PREMIERE=0
  done
  [ -n "$ARRET" ] && break

  tache "s$N-fin" "$ENTETE Fin du sprint $N : toutes ses US ont été traitées, une conversation chacune (git log et STATUT.md le montrent). Fais la fin de sprint de CLAUDE.md : skill securite, skill relecture, puis l'agent relecteur ; corrige chaque KO (deux tours KO sur le même point : tu notes et tu t'arrêtes). Mets STATUT.md à jour. Ta dernière ligne doit être exactement « SPRINT $N : FINI » ou « SPRINT $N : BLOQUÉ : <raison> »." \
    "SPRINT $N : FINI" "SPRINT $N : BLOQUÉ"
done

# Ménage de sécurité : rien du projet ne doit rester allumé.
( cd "projets/$PROJET/back-end" 2>/dev/null && docker compose down >/dev/null 2>&1 )
ecrire ""; ecrire "Fin : $(date '+%d/%m/%Y %H:%M')${ARRET:+ — arrêt : $ARRET} — coût total $COUT_TOTAL \$ (tarif API). Rien n'est poussé sur GitHub : c'est le responsable qui pousse."
echo "Nuit terminée. Rapport : $RAPPORT"
