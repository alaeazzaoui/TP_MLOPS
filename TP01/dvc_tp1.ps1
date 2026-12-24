# TP1 - Etape 7 : premier contact avec DVC, puis premier commit Git (livrable)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
git init                                    # depot Git du projet
dvc init                                    # initialise DVC par-dessus Git
dvc add data/transactions.csv               # sort le CSV de Git, cree le pointeur
Get-Content data/transactions.csv.dvc       # le pointeur : empreinte, taille, chemin
(Get-Item data/transactions.csv.dvc).Length # moins de 100 octets
git add .
git commit -m "TP1 : boite a outils MLOps (MLflow, registre, DVC)"
