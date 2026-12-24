# TP1 - Etape 8 : rejoue l'integralite du TP en une commande
# Prerequis : le serveur MLflow tourne dans un autre terminal (.\TP01\serveur_mlflow.ps1)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
python TP01/donnees.py                           # 1. donnees
foreach ($p in '100 4', '200 8', '300 12', '500 16', '600 24') {
    $a = $p -split ' '
    python TP01/src/train.py $a[0] $a[1]         # 2. serie d'entrainements
}
python TP01/src/enregistrer.py                   # 3. meilleure execution -> registre, alias production
python TP01/src/predire.py                       # 4. rechargement par l'alias
Write-Host 'TP1 termine - consultez http://127.0.0.1:5000'
