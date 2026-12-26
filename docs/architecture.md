# Architecture

## Pourquoi un seul agent

Dans la première version, un agent séparé existait pour chaque métier. Ici, un agent séparé doit se justifier par un **regard indépendant** ou des **droits différents**. Seul le relecteur remplit ces conditions : celui qui a fait le travail ne doit pas être le seul à le valider.

Tout le reste est une **skill** : une fiche de savoir-faire lue au moment utile.

| Skill | Rôle |
|---|---|
| Projet client | Démarrer un nouveau projet : besoins, dossier, première étape |
| Conception | Sept étapes : besoins, cahier des charges, personas, arborescence, user stories, données, cas d'utilisation |
| Maquette | Charte, écrans et états, avant tout code |
| Développement | Une fonctionnalité à la fois : API et tests, puis interface |
| Mobile | Application React Native et Expo, sans règle de calcul : l'API reste la seule source |
| Vérification des écrans | Vrai navigateur, téléphone et ordinateur, comparaison avec la maquette |
| Relecture | Sept contrôles avec une preuve chacun |
| Sécurité | Attaquer en local, corriger, garder l'attaque comme test |
| GitHub | Issues, jalons et tableau du projet |
| RGPD | Données personnelles, registre, droits des utilisateurs |
| Déploiement | Prépare Docker, Jenkins, Kubernetes et Terraform ; un humain lance |

## Le cycle d'une fonctionnalité

```mermaid
flowchart LR
    L["Lire la story"] --> B["API et tests"] --> C["Appel réel"] --> F["Interface"]
    F --> N["Vrai navigateur"] --> K["Commit"]
```

En fin de sprint s'ajoutent la sécurité, les tests complets, la relecture, puis le relecteur indépendant, en [trois conversations](session-autonome.md). Si le même défaut revient deux fois, l'agent s'arrête et le dit.

## La mémoire

Chaque fonctionnalité démarre dans une conversation neuve. L'agent ne se souvient donc de rien, sauf de ce qui est écrit :

| Fichier | Contenu |
|---|---|
| Règles générales | Stack, points d'arrêt, définition de « fini » |
| État du projet | Où on en est, décisions prises, questions ouvertes |
| Leçons générales | Une ligne par erreur corrigée, utile à tous les projets ([extrait](../memoire/lecons-exemple.md)) |
| Leçons du projet | Les cas précis, lus seulement pour ce projet |
| Historique | Le détail des sprints finis, ouvert seulement au besoin |
| Commits et Issues | Ce qui a été fait, et pourquoi |

## Les garde-fous

Les consignes disent ce qu'il faut faire. Les barrières techniques limitent ce qui peut mal tourner :

1. **Un utilisateur Linux dédié**, sans droits d'administration, séparé du reste du serveur.
2. **Trois listes de permissions** : autorisé, à demander, interdit ([exemple](../garde-fous/settings.exemple.json)).
3. **Rien d'exposé** : tout ce qu'il lance écoute sur la machine locale.
4. **Aucune clé de production** à sa portée. Il prépare les fichiers de déploiement, je lance.
5. **Des points d'arrêt** : cahier des charges, email réel, dépense, mise en ligne, envoi vers GitHub.
6. **Un envoi contrôlé.** L'agent demande, j'accepte depuis Telegram, puis un script qu'il ne peut pas modifier cherche les secrets et envoie.
