# TP6 - Etapes 4 et 6 : sert un modele @production
# Usage : .\TP06\servir_tp6.ps1 h2o    (port 8100, terminal 3)
#         .\TP06\servir_tp6.ps1 flaml  (port 8101, terminal 4)
param([string]$quoi = 'h2o')
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
$env:MLFLOW_TRACKING_URI = 'http://127.0.0.1:5000'
if ($quoi -eq 'flaml') { $port = 8101 } else { $port = 8100 }
mlflow models serve -m "models:/fraude-$quoi@production" -p $port --env-manager local
