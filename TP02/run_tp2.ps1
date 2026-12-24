# TP2 - pipeline MLOps simple (etapes 5 a 7)
# Prerequis : serveur MLflow lance dans un autre terminal (.\TP01\serveur_mlflow.ps1)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install pyyaml matplotlib -q
New-Item -ItemType Directory -Force reports, models | Out-Null

Write-Host "`n=== Etape 5 : pipeline complet (modele accepte) ===" -ForegroundColor Cyan
python TP02/pipeline.py

Write-Host "`n=== Etape 6 : garde-fou (max_depth 2 -> modele refuse) ===" -ForegroundColor Cyan
(Get-Content params.yaml) -replace 'max_depth: 12', 'max_depth: 2' | Set-Content -Encoding ascii params.yaml
python TP02/pipeline.py
Write-Host "code de sortie : $LASTEXITCODE"          # different de 0
(Get-Content params.yaml) -replace 'max_depth: 2 ', 'max_depth: 12' | Set-Content -Encoding ascii params.yaml
Select-String -Path params.yaml -Pattern 'max_depth'   # verifie : 12

Write-Host "`n=== Etape 7 : pipeline portable avec mlflow run ===" -ForegroundColor Cyan
$env:MLFLOW_TRACKING_URI = 'http://127.0.0.1:5000'
mlflow run TP02 --env-manager local --experiment-name tp2-pipeline
Write-Host 'TP2 termine - experimentation tp2-pipeline sur http://127.0.0.1:5000'
