# TP6 - Comparaison (valeurs obtenues lors de la preparation ; remplacez les latences par les votres)

| Critere              | Manuel (TP 3)      | H2O AutoML                         | FLAML                 |
|----------------------|--------------------|------------------------------------|-----------------------|
| F1 sur le jeu test   | 0.8669             | 0.8464                             | 0.8441                |
| Modele retenu        | foret 500 arbres   | Stacked Ensemble (10 modeles)      | LightGBM              |
| Latence mediane      | ~10 ms (MLflow)    | ~480 ms                            | ~8 ms                 |
| Taille du modele     | ~29 Mo (500 arbres)| ~4,7 Mo (dossier MLflow)           | ~50 Ko                |
| Dependances en prod  | Python             | Python + Java 17 + serveur H2O     | Python (+ lightgbm)   |
| Explicabilite        | importances, SHAP  | faible : ensemble de 10 modeles    | bonne : arbres boostes|
| Survit a un redemarrage | oui             | NON : modele perdu si H2O redemarre| oui                   |

Conclusion : pour autoriser un paiement en temps reel, FLAML (ou la foret) : 50x plus rapide,
autonome, explicable. H2O gagne quelques milliemes d'AUC mais ajoute Java, un serveur a
maintenir et une panne silencieuse au redemarrage (etape 7).
