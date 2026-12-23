---
name: securite
description: Tester la sécurité d'un projet de l'agence en deux temps, Red Team (attaquer sa propre appli en local) puis Blue Team (corriger et prouver), à la fin de chaque sprint de code et avant toute mise en ligne.
---

# Sécurité : attaquer, puis défendre

À la fin de chaque sprint (après la dernière US, avant la skill `relecture`).
Tu attaques **ta propre appli, sur cette machine, en local (`127.0.0.1`) seulement**.

## Interdits absolus
- Jamais une adresse autre que `127.0.0.1` / `localhost` : ni le serveur de production,
  ni un site tiers, ni aucun service en ligne.
- Jamais de déni de service (pas de milliers de requêtes, pas de test de charge).
- Jamais de vrai compte, de vraie donnée, de vrai mail : comptes de démo du realm de dev seulement.
- Tu ne désactives aucune protection pour « faire passer » un test.

## 1. Red Team : chercher les failles
Lance la pile du projet (base, Keycloak, Mailpit, API, front), puis, pour chaque route
de l'API ajoutée ou modifiée pendant le sprint :

| Attaque | Ce que tu essaies | Ce qui doit arriver |
|---|---|---|
| Sans jeton, jeton expiré, faux, signé par une autre clé, mauvaise audience | appeler la route | 401 |
| Mauvais rôle | un utilisateur simple appelle une route d'administration | 403 |
| **Données d'un autre (IDOR)** | avec le jeton de A, lire, modifier ou supprimer une ressource de B (changer l'id dans l'URL ou le corps) | 403 ou 404, jamais les données de B |
| **Se donner des droits** | envoyer `role` ou `userId` dans le corps | ignoré : l'identité vient du jeton |
| Injection | `' OR 1=1 --`, `<script>alert(1)</script>`, très longues chaînes, caractères spéciaux, JSON mal formé | 400 propre, rien d'exécuté, rien de cassé en base |
| Valeurs hors limites | négatifs, zéro, énormes, dates futures, champs manquants | 400 avec un message par champ |
| Erreurs bavardes | provoquer une erreur 500 | ProblemDetails sans trace Java, sans requête SQL, sans chemin de fichier |
| CORS | `Origin: https://pirate.example` | refusé |
| Front | du HTML ou un script dans un champ texte, puis l'afficher | affiché comme du texte, jamais exécuté |

Puis les outils automatiques (gratuits, dans Docker, contre `127.0.0.1` seulement) :
- **Scanner web** : `docker run --rm --network host zaproxy/zap-stable zap-baseline.py -t http://127.0.0.1:<port front>`
  (scan passif, sans attaque lourde). Garde le rapport.
- **Bibliothèques avec failles connues** : `docker run --rm -v "$PWD:/src" aquasec/trivy fs --scanners vuln,secret,misconfig /src`
  depuis le dossier du projet, plus `npm audit --omit=dev` dans le front.
- Si un outil ne tourne pas (image absente, erreur) : c'est un blocage écrit avec l'erreur exacte,
  pas un « OK ».

## 2. Blue Team : corriger et prouver
Pour chaque faille trouvée :
1. **Un test d'abord** qui reproduit l'attaque et échoue (intégration MockMvc ou e2e).
2. **La correction** dans le code (jamais en désactivant un contrôle).
3. Le test passe ; `./mvnw verify` et `npm test` restent verts.
4. Les attaques IDOR et de rôle de la Red Team deviennent des **tests permanents**
   (une classe `*SecurityIT` par fonctionnalité) : elles se rejouent à chaque build.

Bibliothèque vulnérable : monte la version si une correction existe et que les tests passent ;
sinon note-la (CVE, gravité, raison) dans le rapport. Faille **critique** ou **haute** non corrigée :
le sprint n'est pas fini, et c'est la première ligne du rapport.

## 3. Le rapport sécurité
Dans `projets/<nom>/securite/sprint-<n>.md`, et résumé dans le rapport du sprint :

| # | Attaque | Route / écran | Résultat | Correction | Test qui la rejoue |
|---|---|---|---|---|---|
| 1 | IDOR lecture d'une commande (exemple) | `GET /api/orders/{id}` | **Faille** : 200 avec les données de B | contrôle du propriétaire dans le service | `OrderSecurityIT.otherUserGets404` |
| 2 | Mauvais rôle | `GET /api/admin/users` | OK : 403 | — | `AdminUserControllerIT` |

Plus : résumé ZAP (alertes par niveau), résumé Trivy et `npm audit` (failles par gravité).

## « Fini »
- [ ] Chaque route nouvelle ou modifiée a été attaquée (tableau rempli).
- [ ] ZAP, Trivy et `npm audit` lancés, ou blocage écrit.
- [ ] Aucune faille critique ou haute ouverte ; chaque faille corrigée a son test permanent.
- [ ] Rien n'a visé autre chose que `127.0.0.1` ; tout ce qui a été lancé est arrêté.
