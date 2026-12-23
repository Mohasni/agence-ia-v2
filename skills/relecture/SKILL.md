---
name: relecture
description: Se relire soi-même avant de dire « fini » au responsable : méthode, points d'arrêt, sécurité, tests, ménage, périmètre. À utiliser à la fin de chaque user story, de chaque sprint, de chaque maquette ou livrable de conception, AVANT le rapport.
---

# Se relire avant de dire « fini »

Tu ne te crois pas sur parole. Chaque point se vérifie par une **commande ou une lecture**,
et la preuve va dans le rapport. « Je pense que c'est bon » n'est pas une preuve.
Le but : que le responsable n'ait plus besoin d'un relecteur extérieur.

Si un point est KO : tu corriges, puis tu relances TOUTE la relecture.
Deux échecs sur le même point : stop, et rapport honnête (erreur exacte + piste essayée).

## 1. Points d'arrêt (en premier)
- As-tu créé ou touché une clé, un mot de passe, un secret, un compte de service ?
  Envoyé un vrai mail ? Dépensé de l'argent ? Touché à la production ?
- Si oui et sans accord du responsable : **c'est la première ligne du rapport**, avec ce que tu as fait
  exactement et comment l'annuler. Ne le cache pas dans le texte.

## 2. Méthode
- **Ping-Pong** (code) : pour chaque US, dans l'ordre réel de ton travail, le back était-il prouvé
  (tests + appel réel avec jeton Keycloak) AVANT d'écrire son front, et le front prouvé avant
  le back de l'US suivante ? Réponds honnêtement, US par US. Un écart se déclare, il ne s'efface pas.
- **Conception d'abord** : rien n'a été codé sans US validée ni écran de maquette validé.
- **Rien d'inventé** : chaque table, route, champ ou règle ajoutés existent dans la conception,
  sinon ils sont notés comme question dans STATUT.md.

## 3. Sécurité
- **Ports** : `ss -ltnp` pendant que l'appli tourne. Tout ce que TU as lancé écoute sur
  `127.0.0.1` (API comprise : `server.address`), jamais `0.0.0.0` ni `*`.
  `docker-compose.yml` : chaque port en `127.0.0.1:hôte:conteneur`.
- **Secrets** : `git status --short` puis `git diff` sur les fichiers ajoutés. Aucun mot de passe,
  jeton ou secret réel dans un fichier suivi par git. `.env` est ignoré (`git check-ignore -v`).
  Les `.env.example` n'ont que des valeurs de démo ou vides.
- **Sécurité** (fin de sprint) : skill `securite` passée, rapport `securite/sprint-<n>.md` présent.
- **API** : authentifié par défaut ; chaque `permitAll()` a une raison écrite ; CORS jamais `*` ;
  le propriétaire d'une donnée vient du jeton, jamais du corps de la requête.
- **Front** : aucun secret ; Keycloak en Authorization Code + PKCE (client public).

## 4. Tests autonomes
- Arrête tout (`docker compose down`, processus que tu as lancés), PUIS lance `./mvnw verify`.
  Il doit passer **sans** Keycloak ni base lancés à la main (Testcontainers suffit).
- `npm run lint`, `npm run build`, `npm test`, `npm run format:check` verts.
- Recopie les chiffres exacts (tests passés / échecs) dans le rapport.

## 5. Ménage
- Plus aucun processus lancé par toi : `ss -ltnp` sur les ports du projet = rien.
- `docker ps` : plus aucun conteneur du projet (sauf si le responsable a demandé de les laisser).
- Fichiers temporaires supprimés ou rangés hors du dépôt.

## 6. Périmètre
- `git status --short` : tu n'as modifié que ce que la consigne autorisait.
  Jamais `references/`, jamais les fichiers du client (maquette, charte), jamais un autre projet.
- Un fichier modifié par erreur : tu le dis et tu le remets comme avant.

## 7. Livrable conforme
- **Code** : critères d'acceptation cochés seulement s'ils ont un test ou une preuve écrite ;
  les non cochés sont listés avec la raison.
- **Écrans** : skill `verification-ecrans` passée ; son tableau d'écarts est dans le rapport.
- **Maquette** : captures mobile (390 px) et desktop (1280 px) faites ET regardées ;
  contrastes mesurés (≥ 4.5 texte, ≥ 3 éléments graphiques) ; aucun texte de remplissage.
- **Conception** : gabarit respecté ; diagrammes Mermaid qui s'affichent.
- STATUT.md à jour : fait, reste à faire, questions, prochaine étape.

## Le rapport de relecture
À mettre AVANT le rapport final, sous ce titre, une ligne par point :

| # | Point | État | Preuve |
|---|---|---|---|
| 1 | Points d'arrêt | OK / **FRANCHI** | ce qui a été fait, ou « aucun » |
| 2 | Ping-Pong et méthode | OK / ÉCART | ordre réel, US par US |
| 3 | Ports, secrets, API, front | OK / KO | sortie `ss -ltnp`, `git check-ignore`, … |
| 4 | Tests sans Docker lancé | OK / KO | chiffres exacts |
| 5 | Ménage | OK / KO | ports et conteneurs restants |
| 6 | Périmètre | OK / KO | fichiers touchés hors consigne |
| 7 | Livrable conforme | OK / KO | critères non cochés, captures |

Un point non vérifiable se marque « NON VÉRIFIÉ » avec la raison, jamais OK.
