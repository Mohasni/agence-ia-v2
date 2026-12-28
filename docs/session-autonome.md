# Une session sans surveillance

Le script [`lanceur.sh`](../outils/lanceur.sh) enchaîne les fonctionnalités d'un sprint, de jour comme de nuit. Il tourne sur le serveur : mon ordinateur peut être éteint.

```mermaid
flowchart TD
    D["Sprint à faire"] --> U["Conversation neuve<br/>pour une story"]
    U --> Q{"Résultat ?"}
    Q -->|finie| P{"Autre story ?"}
    Q -->|question| N["Arrêt : je réponds"] --> U
    Q -->|limite d'usage| W["Attendre, puis reprendre<br/>la même conversation"] --> Q
    P -->|oui| U
    P -->|non| S["1. Sécurité"] --> T["2. Tests et écrans"] --> F["3. Relecture<br/>et relecteur"]
    F --> R["Rapport et demande d'envoi"]
```

## Les choix

- **Une phrase de fin exacte** (« US5.1 : FINIE »). Le script ne devine pas si le travail est terminé : sans cette phrase, il s'arrête.
- **La reprise.** À la limite d'usage, celle de la session ou celle de la semaine, le script lit l'heure de retour, attend, et reprend la même conversation. Après une coupure, il repart de la dernière étape finie.
- **Une question arrête tout.** L'agent décide seul des détails et les note. Pour un vrai choix, il s'arrête et propose une réponse.
- **La fin de sprint en trois conversations.** Chacune repart à zéro et passe le relais par le fichier d'état. Les contrôles restent les mêmes.
- **Rien n'est envoyé sur GitHub sans mon accord.** L'agent fait ses commits en local, puis demande.

## Piloter depuis le téléphone

Un bot Telegram me permet de suivre l'agent, de répondre à ses questions, de l'arrêter et d'accepter un envoi.

```mermaid
flowchart LR
    M["Moi<br/>Telegram"] --> B["Bot<br/>compte Linux à part"] -->|un seul droit| P["Pilote"] --> A["Agent"]
    A -->|demande d'envoi| B
    M -->|accord| E["Script d'envoi<br/>recherche de secrets"] --> G["GitHub"]
```

- Le bot n'obéit qu'à une personne et n'a qu'un seul droit sur le serveur : appeler le pilote.
- Mon accord vaut pour **un commit précis**, pendant 24 heures.
- Le script d'envoi cherche les secrets avec gitleaks, n'écrase jamais l'historique et refuse au moindre doute.
- L'agent ne peut pas modifier ces scripts : ils appartiennent à l'administrateur du serveur.

## Ce qui a été abandonné

Une première version avait un « mode nuit » séparé : l'agent sautait les stories qui posaient question et continuait. Les deux lanceurs ont fini par faire presque la même chose. J'en ai gardé un seul, qui s'arrête au lieu de sauter.
