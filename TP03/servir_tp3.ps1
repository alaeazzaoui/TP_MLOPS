# TP3 - Etape 6 : sert le modele @production en HTTP sur le port 8000 (laisser ouvert)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
$env:MLFLOW_TRACKING_URI = 'http://127.0.0.1:5000'
mlflow models serve -m 'models:/fraude@production' -p 8000 --env-manager local
