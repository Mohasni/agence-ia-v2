# Leçons apprises

Des erreurs réelles, et ce qu'elles ont changé.

## 1. La page oubliée
**Le fait.** Un sprint a été déclaré fini, avec tous les tests au vert et l'accord du relecteur. Une page prévue dans la maquette n'existait pas. Je l'ai vu en utilisant l'application.
**La cause.** Les critères étaient couverts, mais sur d'autres écrans. Personne ne comparait la liste des pages.
**Le changement.** Un audit compare la maquette et l'application, page par page et bouton par bouton. Son efficacité reste à confirmer.

## 2. Le compteur de coût faux
**Le fait.** Le rapport annonçait 287 $ pour une session qui en valait environ 52.
**La cause.** Le script additionnait des montants déjà cumulés.
**Le changement.** Il garde le montant le plus élevé de chaque conversation. Une mesure se vérifie avant de servir à décider.

## 3. La permission inutile
**Le fait.** L'agent demandait une autorisation pour enregistrer son travail, alors qu'il l'avait déjà.
**La cause.** Il enchaînait plusieurs commandes en une seule, une forme refusée par sécurité.
**Le changement.** Au lieu d'élargir les droits, une leçon : une commande simple à la fois. Lire le vrai message de refus évite d'ouvrir une porte pour rien.

## 4. Les « restes » que personne ne prend
**Le fait.** Des décisions notées « à faire » sont restées sans suite. L'une d'elles a fini par casser les tests entre minuit et une heure du matin.
**La cause.** Elles étaient dans une liste, rattachées à aucun sprint.
**Le changement.** Un reste a toujours un sprint. Sinon, il n'est pas prévu.

## 5. La mémoire trop lourde
**Le fait.** Le fichier d'état, relu à chaque conversation, a atteint 90 000 caractères. L'agent n'en lisait parfois que des morceaux.
**Le changement.** Un fichier d'état limité à 10 000 caractères, et un historique ouvert seulement au besoin.

## 6. La conversation trop longue
**Le fait.** Une fin de sprint a demandé 625 actions dans la même conversation. L'agent y relisait jusqu'à 367 000 jetons à chaque action.
**La cause.** Sécurité, tests, relecture et corrections s'enchaînaient sans jamais repartir à zéro.
**Le changement.** Trois conversations neuves, reliées par le fichier d'état. La première fin de sprint découpée a coûté environ 13 $, contre 19 à 45 $ pour les trois précédentes. Le sprint était aussi plus petit : c'est encourageant, pas une preuve.

## 7. L'attaque qui a vraiment touché
**Le fait.** Pendant un test de sécurité en local, le script de l'agent a modifié un compte de démonstration.
**La cause.** Faute de trouver la cible prévue, il en avait pris une autre, sur laquelle l'action était autorisée.
**Le changement.** L'agent a remis les données en état et l'a écrit dans son rapport. Un script d'attaque n'a plus de cible de secours, et compare les données avant et après.

## 8. Tout était vert, et il restait dix défauts
**Le fait.** Plus de 1 900 tests réussis, le relecteur d'accord, le projet annoncé fini. Un contrôle dans un vrai navigateur, sous Windows et à plusieurs largeurs, a trouvé des pages qui débordent, un message d'erreur hors de l'écran et une valeur coupée.
**La cause.** Les tests vérifiaient deux largeurs d'écran, un seul système, et la présence d'un message, pas qu'on puisse le lire.
**Le changement.** L'agent a corrigé lui-même, et un test mesure maintenant chaque page à sept largeurs.

## 9. L'arrêt de la semaine
**Le fait.** Le script savait attendre la limite d'usage de quelques heures. Devant celle de la semaine, il s'est arrêté pour la nuit.
**La cause.** Ce cas n'avait jamais été rencontré, donc jamais testé.
**Le changement.** Il lit aussi une date de retour, attend et reprend seul.

## Ce que j'en retiens

Un agent n'a pas besoin d'être parfait, mais ses erreurs doivent être **visibles, réversibles et utiles à la fois suivante**.
