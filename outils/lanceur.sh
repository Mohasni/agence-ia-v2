#!/usr/bin/env bash
# Lanceur de l'agence : un sprint, une conversation neuve par user story (US), de jour comme de nuit.
#
#   ./outils/lanceur.sh <projet> <sprint> <us>...
#   ex. ./outils/lanceur.sh mon-projet 5 5.1 5.2 5.3
#
# - Code courant sur un modèle économique, fin de sprint sur un modèle plus fort.
# - Fin de sprint en 3 conversations neuves : sécurité, tests, relecture.
# - Limite d'usage (de la session ou de la semaine) : attend l'heure annoncée, puis reprend la même conversation.
# - Question pour le responsable : s'arrête. La réponse va dans .runs/<nom>-reponse.txt, puis on relance.
# - Une étape finie laisse un fichier .ok : relancer le script reprend là où il en était.
# Version adaptée pour la publication. CLAUDE_BIN permet de tester avec un faux agent.
set -uo pipefail

PROJET="${1:?projet manquant}"; N="${2:?sprint manquant}"; shift 2
[ $# -gt 0 ] || { echo "Aucune US donnée."; exit 1; }
cd "$(dirname "$0")/.." || exit 1
CLAUDE_BIN="${CLAUDE_BIN:-claude}"
R=.runs; NOM="$PROJET-s$N"; OUT="$R/$NOM.out"; REPONSE="$R/$NOM-reponse.txt"
mkdir -p "$R"
exec 9>>"$R/lanceur.lock"; flock -n 9 || { echo "Déjà lancé."; exit 1; }
note() { echo "$(date '+%d/%m %H:%M') $*" >> "$OUT"; }

# Lit le journal d'une conversation : identifiant, texte final, secondes à attendre si limite d'usage.
lire() { python3 -I - "$1" <<'PY'
import datetime as dt, json, re, sys
base = sys.argv[1]; sid = texte = ""
for ligne in open(base + ".jsonl", encoding="utf-8", errors="replace"):
    try: d = json.loads(ligne)
    except ValueError: continue
    sid = d.get("session_id") or sid
    if d.get("type") == "result": texte = d.get("result") or texte
if sid: open(base + ".sid", "w").write(sid)
open(base + ".fin", "w").write(texte + "\n")
attente = 0
if len(texte) < 400 and re.search(r"hit your .*limit|usage limit", texte, re.I):
    attente = 3600
    # « resets 11pm (UTC) », ou avec une date pour la limite de la semaine : « resets Dec 28, 6am (UTC) »
    m = re.search(r"resets\s+(?:([A-Z][a-z]{2})[a-z]*\s+(\d{1,2})(?:,|\s+at)?\s+)?(\d{1,2})(?::(\d{2}))?\s*(am|pm)", texte)
    if m:
        heure = int(m[3]) % 12 + (12 if m[5] == "pm" else 0)
        ici = dt.datetime.now(dt.timezone.utc)
        retour = ici.replace(hour=heure, minute=int(m[4] or 0), second=0)
        if m[1]:
            mois = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split().index(m[1]) + 1
            retour = retour.replace(day=1).replace(month=mois, day=int(m[2]))
            if (ici - retour).days > 180: retour = retour.replace(year=retour.year + 1)
        elif retour <= ici: retour += dt.timedelta(days=1)
        attente = max(60, int((retour - ici).total_seconds()) + 120)
open(base + ".attente", "w").write(str(attente))
PY
}

# etape <nom> <modèle> <consigne> <ligne de fin attendue>
etape() {
  local B="$R/$NOM-$1" MSG="$3" SID="" ATTENTE
  [ -f "$B.ok" ] && return 0
  [ ! -s "$B.sid" ] && [ -s "$B.jsonl" ] && lire "$B"   # après un arrêt brutal
  if [ -s "$B.sid" ]; then
    SID=$(cat "$B.sid"); MSG="Reprends là où tu t'es arrêté, mêmes consignes et même ligne de fin."
    [ -s "$REPONSE" ] && { MSG="Réponse du responsable : $(cat "$REPONSE"). $MSG"; mv "$REPONSE" "$REPONSE.lu"; }
  fi
  while :; do
    note "$1 : début ($2)"
    "$CLAUDE_BIN" -p "$MSG" ${SID:+--resume "$SID"} --model "$2" --permission-mode acceptEdits \
      --output-format stream-json --verbose < /dev/null > "$B.jsonl" 2>> "$R/$NOM.err" 9>&-
    lire "$B"; SID=$(cat "$B.sid" 2>/dev/null); ATTENTE=$(cat "$B.attente")
    [ "$ATTENTE" = 0 ] && break
    note "$1 : limite d'usage, reprise dans $((ATTENTE / 60)) min"; sleep "$ATTENTE" 9>&-
    MSG="La limite d'usage est levée. Reprends exactement là où tu t'es arrêté, même ligne de fin."
  done
  if grep -qE "^(QUESTION :|POINT D'ARRÊT)" "$B.fin"; then note "ARRÊT : question ($1)"; exit 0; fi
  # Le script ne devine pas si le travail est fini : il faut la ligne exacte.
  grep -qE "$4" "$B.fin" || { note "ARRÊT : pas de ligne de fin ($1)"; exit 1; }
  touch "$B.ok"; note "$1 : fini"
}

BASE="Projet : projets/$PROJET. Lis LECONS.md, STATUT.md, CLAUDE.md et tes skills. Un détail sans conséquence : décide et note-le. Un choix fonctionnel, un compte, une clé ou de l'argent : termine par « QUESTION : <question claire, avec ta recommandation> ». Aucun envoi sur GitHub. Dernière ligne exacte :"
for US in "$@"; do
  etape "us$US" sonnet "Sprint $N : fais UNIQUEMENT l'US$US (API et tests, appel réel, écran, vrai navigateur), puis un commit. $BASE « US$US : FINIE »." "US${US//./\\.} : FINIE"
done

KO="Corrige chaque défaut et commite. Un défaut qui résiste : écris-le dans STATUT.md avec le mot KO."
etape securite opus "Fin du sprint $N, partie 1 sur 3 : skill securite sur tout le sprint, en local. $KO $BASE « SECURITE $N : FAITE »." "SECURITE $N : FAITE"
etape tests opus "Fin du sprint $N, partie 2 sur 3 : tous les tests, puis chaque page et chaque bouton de la maquette. $KO $BASE « TESTS $N : FAITS »." "TESTS $N : FAITS"
etape relecture opus "Fin du sprint $N, partie 3 sur 3 : reprends les KO notés dans STATUT.md, skill relecture, puis l'agent relecteur. Si tu changes du code, relance tous les tests. S'il reste un KO, le sprint est bloqué. $BASE « SPRINT $N : FINI » ou « SPRINT $N : BLOQUÉ : <raison> »." "SPRINT $N : (FINI|BLOQUÉ)"
note "FIN : sprint $N traité"
