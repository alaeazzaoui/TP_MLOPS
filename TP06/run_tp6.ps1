# TP6 - AutoML H2O + FLAML, registre et alias (etapes 2, 4 et 6)
# Prerequis : terminal 1 = .\TP06\h2o_serveur.ps1 ; serveur MLflow lance (.\TP01\serveur_mlflow.ps1)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
# h2o 3.46.0.12 OBLIGATOIRE : les versions 3.48+ exigent une licence payante (H2O LICENSE ERROR)
pip install "h2o==3.46.0.12" "flaml[automl]" requests joblib -q
New-Item -ItemType Directory -Force models, reports | Out-Null

Write-Host "`n=== Etape 2 : AutoML H2O (environ 1 min) ===" -ForegroundColor Cyan
python TP06/src/h2o_automl.py
Write-Host "`n=== Etape 4 : promotion de fraude-h2o ===" -ForegroundColor Cyan
python TP06/src/promouvoir.py fraude-h2o
Write-Host "`n=== Etape 6 : chaine FLAML ===" -ForegroundColor Cyan
python TP06/src/flaml_automl.py
python TP06/src/promouvoir.py fraude-flaml
Write-Host "`nSuite :"
Write-Host "  terminal 3 : .\TP06\servir_tp6.ps1 h2o     terminal 4 : .\TP06\servir_tp6.ps1 flaml"
Write-Host "  terminal 2 : python TP06/src/client.py 8100   puis   python TP06/src/client.py 8101"
Write-Host "  H2O Flow   : http://127.0.0.1:54321 (getLeaderboard affiche ci-dessus)"
