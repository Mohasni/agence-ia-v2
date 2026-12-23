# Leçons (extrait)

Une leçon tient en une ligne concrète et datée, rangée sous la skill qu'elle complète. L'agent relit ce fichier au début de chaque session. Une leçon complète une règle, elle n'en enlève jamais.

## Développement
- (21/12/2026) Une règle dépend de la date : l'horloge du test est figée.
- (22/12/2026) Un test rouge que je n'ai pas touché n'est pas « de la malchance » : je le relance, je lis l'écart exact et je corrige la cause.
- (22/12/2026) Un nombre entier saisi : `Integer` laisse Jackson tronquer `2.5` en `2` sans erreur. Pour un vrai refus, `BigDecimal` et `@Digits(fraction = 0)`.
- (23/12/2026) Un lien ajouté sur un écran déjà testé : relancer les tests navigateur de tous les parcours qui passent par cet écran.

## Relecture
- (21/12/2026) Ce qui est dit « local » ou « sur GitHub » doit être vrai aujourd'hui, pas le jour où la phrase a été écrite.

## Sécurité
- (22/12/2026) Une route locale qui relaie vers un service en ligne compte comme ce service : ne pas l'attaquer, rejouer l'attaque dans un test où le client externe est simulé.
- (22/12/2026) Une correction qui sépare des cas : un test par branche, y compris celle qui ne change pas.

## Général
- (22/12/2026) Une commande refusée : la réécrire plus simplement avant de conclure qu'une permission manque.
