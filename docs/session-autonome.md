# Une session sans surveillance

Le script [`nuit.sh`](../outils/nuit.sh) enchaîne les fonctionnalités d'un ou plusieurs sprints.

```mermaid
flowchart TD
    D["Lire les stories du sprint"] --> U["Conversation neuve<br/>pour une story"]
    U --> Q{"Résultat ?"}
    Q -->|finie| P{"Autre story ?"}
    Q -->|besoin d'un humain| N["Noter et passer"] --> P
    Q -->|limite d'usage| W["Attendre, puis reprendre<br/>la même conversation"] --> Q
    P -->|oui| U
    P -->|non| F["Sécurité, relecture,<br/>relecteur"] --> R["Rapport du matin"]
```

## Les choix

- **Une phrase de fin exacte** (« US5.1 : FINIE »). Le script ne devine pas si le travail est terminé : sans cette phrase, il relance, puis abandonne après trois essais.
- **Trois façons de s'arrêter** : une heure limite, un plafond de coût, ou trois pannes de suite.
- **La reprise.** À la limite d'usage, le script lit l'heure de retour, attend, et reprend la même conversation.
- **Deux modes.** La nuit, l'agent met la question de côté et continue. Le jour, il s'arrête et attend la réponse.
- **Rien n'est envoyé sur GitHub.** L'agent fait ses commits en local, je décide de l'envoi.
