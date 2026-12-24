# TP5 - partie code (etapes 1 a 3) ; Orange et KNIME : voir TP05\guide_orange_knime.md
# Prerequis : serveur MLflow lance (.\TP01\serveur_mlflow.ps1)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install "flaml[automl]" -q
python -c "import flaml; print('flaml', flaml.__version__)"
New-Item -ItemType Directory -Force reports, workflows | Out-Null

Write-Host "`n=== Etape 1 : reference ===" -ForegroundColor Cyan
python TP05/src/reference.py
Write-Host "`n=== Etape 2 : FLAML sur 3 budgets (environ 3 min 30) ===" -ForegroundColor Cyan
foreach ($b in 10, 60, 120) { python TP05/src/automl.py $b }
Write-Host "`n=== Etape 3 : historique de la recherche ===" -ForegroundColor Cyan
python TP05/src/tp5_inspecter.py
Write-Host "`nSuite : .\TP05\orange.ps1 puis KNIME (TP05\guide_orange_knime.md), et reports\comparatif.md"
