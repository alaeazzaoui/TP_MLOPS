# TP6 - Comparaison (mesures faites sur ce poste, 3 series de 50 appels par modele)

| Critere              | Manuel (TP 3)      | H2O AutoML                         | FLAML                 |
|----------------------|--------------------|------------------------------------|-----------------------|
| F1 sur le jeu test   | 0.8669             | 0.8613 (enonce : 0.8464)           | 0.8441                |
| Modele retenu        | foret 500 arbres   | Stacked Ensemble (10 modeles)      | LightGBM              |
| Latence mediane      | 50 a 61 ms         | 268 ms au demarrage, puis 64 a 68  | 15 a 16 ms            |
| Taille du modele     | 22,2 Mo            | 5,4 Mo (dossier MLflow)            | ~50 Ko                |
| Dependances en prod  | Python             | Python + Java 17 + serveur H2O     | Python (+ lightgbm)   |
| Explicabilite        | importances, SHAP  | faible : ensemble de 10 modeles    | bonne : arbres boostes|
| Survit a un redemarrage | oui             | NON : modele perdu si H2O redemarre| oui                   |

Conclusion : pour autoriser un paiement en temps reel, FLAML ou la foret : autonomes et
explicables. FLAML est 4 a 17 fois plus rapide que H2O sur ce poste (environ 50 fois dans
l'enonce). H2O ajoute Java, un serveur a maintenir et une panne silencieuse au redemarrage
(etape 7) : /ping repond toujours 200 alors que les predictions echouent.
