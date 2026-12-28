# Agence IA v2

> Un agent principal, onze savoir-faire et un relecteur indépendant, à la place des 28 agents de la [première version](https://github.com/Mohasni/agence-ia-multi-agents). Projet personnel, décembre 2026.

**English summary.** After running a 28-agent "web agency" and measuring where it failed, I rebuilt it around a single main agent (Claude Code) with on-demand skills, an independent reviewer, strict guardrails and unattended runs. This repository shows the design, selected skills, the run script and what I learned from real mistakes.

> **Dépôt vitrine.** L'agence tourne dans un dépôt privé. On trouve ici son architecture, une sélection de ses règles et de ses scripts, et les leçons tirées. Aucun secret, aucune donnée de projet.

---

## En bref

| | |
|---|---|
| **Objectif** | Mener une application web de la conception au déploiement, avec un humain qui décide aux moments importants |
| **Organisation** | 1 agent principal, 11 skills chargées à la demande, 1 relecteur qui n'écrit jamais de code |
| **Moteur** | Claude Code sur un serveur Ubuntu ARM (Oracle Cloud), avec un utilisateur Linux dédié et sans droits d'administration |
| **Autonomie** | Travaille seul pendant des heures, attend les limites d'usage, reprend, et s'arrête quand il a besoin d'un humain |
| **Pilotage** | Depuis le téléphone, avec un bot Telegram : suivre, répondre, arrêter, accepter un envoi |
| **Statut** | En service sur un projet pilote web et mobile (Java Spring Boot, React, React Native, PostgreSQL) |

## De 28 agents à 1

| | Version 1 | Version 2 |
|---|---|---|
| **Agents** | 28, en 9 pôles | 1 agent principal et 1 relecteur |
| **Savoir-faire** | Un agent permanent par métier | Des skills, ouvertes seulement au bon moment |
| **Coordination** | Messages entre agents, contexte perdu à chaque relais | Un seul contexte par tâche |
| **Mémoire** | Dispersée dans chaque profil | Des fichiers versionnés : état du projet, leçons, commits |
| **« C'est fini »** | Déclaré par l'agent | Prouvé par des tests, puis relu par un autre |

## Architecture

```mermaid
flowchart TD
    H["Moi<br/>je décide et je valide"]
    A["Agent principal"]
    S["11 skills<br/>chargées à la demande"]
    M[("Mémoire<br/>STATUT, LEÇONS, commits")]
    T["Preuves<br/>tests, navigateur, scans"]
    R["Relecteur<br/>ne modifie rien"]
    H -->|conception validée| A
    A <--> S
    A <--> M
    A --> T --> R
    R -->|défauts à corriger| A
    R -->|résultat relu| H
```

**Les 11 skills :** démarrage d'un projet, conception, maquette, développement, mobile, vérification des écrans, relecture, sécurité, suivi GitHub, RGPD, déploiement.

Détails : [docs/architecture.md](docs/architecture.md)

## Ce que contient ce dépôt

| Dossier | Contenu |
|---|---|
| [`docs/`](docs/) | Architecture, déroulement d'une session autonome, erreurs réelles et corrections |
| [`skills/`](skills/) | Deux skills : attaquer sa propre application, et se relire avec des preuves |
| [`agents/`](agents/) | Les consignes du relecteur indépendant |
| [`outils/`](outils/) | Le lanceur Bash : enchaîne les stories, attend, reprend, s'arrête sur une question |
| [`garde-fous/`](garde-fous/) | Un exemple de permissions : autorisé, à demander, interdit |
| [`memoire/`](memoire/) | Un extrait des leçons que l'agent écrit après ses erreurs |

> Les fichiers sont adaptés pour la publication : noms et détails du projet pilote retirés.

## Résultats mesurés

Deux sprints du projet pilote :

| | Une longue conversation | Une conversation par fonctionnalité |
|---|---|---|
| **Fonctionnalités livrées** | 7 | 9 |
| **Coût équivalent API** | environ 52 $ | environ 41 $ |
| **Coût par fonctionnalité** | environ 7,40 $ | environ 4,50 $ |

Soit près de **40 % de moins** par fonctionnalité. Deux choses ont changé en même temps : le découpage, et un modèle moins cher pour le code courant. Je ne peux donc pas dire quelle part revient à chacune.

**Où part la consommation.** Sur 24 heures et environ 3 000 actions, l'agent relisait en médiane **165 000 jetons à chaque action**, et jusqu'à 367 000. Les plus longues conversations étaient les fins de sprint. Je les ai donc découpées en trois. La première a coûté environ 13 $, contre 19 à 45 $ pour les trois précédentes, mais sur un sprint plus petit : le gain reste à confirmer.

## Ce que j'en ai appris

1. **Un seul contexte vaut mieux qu'une hiérarchie.** Chaque passage de relais perdait de l'information.
2. **La mémoire doit être dans des fichiers.** Une conversation neuve relit l'état du projet et repart proprement.
3. **Un agent se trompe surtout quand il dit « fini ».** Il faut des preuves, un relecteur, et un humain qui utilise vraiment le produit.
4. **Les règles écrites ne suffisent pas.** Les limites importantes sont dans les permissions et les droits Linux.
5. **Le projet doit pouvoir s'arrêter proprement.** Poser une question vaut mieux que deviner.
6. **Une longue conversation coûte cher.** L'agent la relit à chaque action : mieux vaut plusieurs conversations courtes et un bon fichier d'état.

Les erreurs réelles sont racontées dans [docs/lecons-apprises.md](docs/lecons-apprises.md).

## Compétences mobilisées

- **IA appliquée** : conception d'agents, skills, choix de modèles, maîtrise des coûts
- **DevOps et Linux** : Bash, isolation par utilisateur, permissions, services systemd, reprise après interruption, Docker
- **Sécurité** : moindre privilège, tests d'intrusion en local, OWASP ZAP, Trivy
- **Méthode** : user stories, sprints, preuves, retours d'expérience

## La suite

- [x] Conception, développement, tests, sécurité et relecture
- [x] Sessions autonomes de plusieurs heures
- [x] Skill pour les applications mobiles
- [x] Pilotage depuis le téléphone, envoi sur GitHub après accord
- [x] Application du projet pilote codée en entier, web et mobile
- [ ] Confirmer le gain de la fin de sprint découpée
- [ ] Un plafond de consommation par session
- [ ] Premier déploiement réel sur AWS
- [ ] Un projet complet, du premier besoin à la mise en ligne

## Auteur

**Mohamed Hasni** · Concepteur Développeur d'Applications (titre RNCP niveau 6) · Licence Informatique · Objectif : Cloud et DevOps

Publié sous licence MIT.
