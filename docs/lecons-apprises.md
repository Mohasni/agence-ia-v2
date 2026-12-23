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
**Le changement prévu.** Un fichier court pour l'essentiel, et un historique ouvert seulement au besoin.

## Ce que j'en retiens

Un agent n'a pas besoin d'être parfait, mais ses erreurs doivent être **visibles, réversibles et utiles à la fois suivante**.
