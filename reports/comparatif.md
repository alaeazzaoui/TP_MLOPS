# TP5 - Tableau comparatif

Les cases marquees ? sont a remplir avec VOS mesures (Orange et KNIME se font a la souris).
FLAML mesure sur ce poste : 10 s -> 0.8359 (LightGBM), 60 s -> 0.8614 (XGBoost), 120 s -> 0.8582 (XGBoost).

| Approche                | F1 cl. 1 | Temps humain | Temps machine | Cout  | Explicabilite                         | Export            |
|-------------------------|----------|--------------|---------------|-------|---------------------------------------|-------------------|
| Reference (log. brute)  | 0.7407   | 5 min        | < 1 s         | 0 MAD | totale (coefficients)                 | joblib            |
| Manuel (TP 3)           | 0.8669   | ~2 h         | 5 min         | 0 MAD | bonne (importances)                   | MLflow            |
| FLAML 60 s              | 0.8614   | 5 min        | 1 min         | 0 MAD | moyenne : modele choisi + journal     | MLflow            |
| Orange, Grad. Boosting  | 0.837    | ?            | quelques s    | 0 MAD | widgets visuels (matrice, ROC)        | .pkcls (Orange)   |
| KNIME, meilleur modele  | ?        | ?            | ?             | 0 MAD | ?                                     | workflow KNIME    |
| KNIME, composant AutoML | ?        | ?            | ?             | 0 MAD | classement des modeles dans la vue    | workflow deploiem.|

Commentaire (a adapter a vos chiffres) :
- **Reference** : toujours la calculer ; elle donne le "plancher" et montre ici que le probleme
  n'est pas lineaire tant que le montant n'est pas passe au log.
- **Manuel** : meilleur F1 et controle total, mais couteux en temps humain ; pour un modele
  critique qu'il faudra expliquer et maintenir.
- **FLAML** : quasi le meme F1 en quelques minutes, trace dans MLflow ; pour obtenir vite une
  base solide ou comparer des familles de modeles. Rendement decroissant : passer de 10 a 60 s
  gagne 0.026 de F1, passer de 60 a 120 s ne gagne plus rien.
- **Orange** : ideal pour explorer et enseigner, analyste sans code ; mais le modele .pkcls
  ne se sert pas en production sans code Python.
- **KNIME** : workflows plus industriels (noeuds, deploiement) ; la mise en service (REST,
  planification) demande KNIME Business Hub, payant.
