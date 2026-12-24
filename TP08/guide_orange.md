# TP8 - Etape 12 : Orange, les memes explications sans code

1. Add-on : `& $HOME\orange-env\Scripts\pip install orange3-explain` (ou Options > Add-ons > Explain), redemarrer Orange.
2. File -> `tp-mlops\data\transactions.csv` (fraude = target, categorical) -> Data Sampler (75 %, replicable, stratified).
3. Random Forest : 100 arbres, Replicable training. Lien Data Sampler -> Random Forest (Data Sample -> Data).
4. Categorie Explain : Feature Importance, Explain Model, ICE <- Model de Random Forest + Remaining Data sur Data.
5. Explain Prediction : Model = Random Forest ; Background Data = Data Sample ; Data = 2e widget File sur
   `tp-mlops\data\benali.csv` (fichier deja cree : 1800.0, 30, 4, 1).
6. **Target class = 1** dans Explain Model, ICE et Explain Prediction ; ICE sur `montant`.
7. Relever : Feature Importance (montant 0,275 > nuit 0,094 > freq_24h 0,083 > anciennete 0,058),
   Explain Prediction (P 0,91 ; base 0,11 ; montant +0,38 ; nuit=0 +0,18 et nuit=1 +0,17 ; anciennete +0,09 ; freq -0,03).
8. File > Save As -> `tp-mlops\workflows\explication-tp8.ows`.

Si la base vaut 0,89 et la prediction 0,09 : la classe cible est restee sur 0.
