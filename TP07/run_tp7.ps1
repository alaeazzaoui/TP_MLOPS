# TP7 - Prefect (etapes 1 a 4)
# Prerequis : terminal 1 = .\TP07\prefect_serveur.ps1 ; TP4 termine (dvc repro fonctionne)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install prefect -q
prefect version
prefect config set PREFECT_API_URL=http://127.0.0.1:4200/api      # une seule fois

Write-Host "`n=== Etape 2 : reglages de reference puis workflow ===" -ForegroundColor Cyan
(Get-Content params.yaml) -replace 'n_estimators: \d+', 'n_estimators: 300' -replace 'max_depth: \d+', 'max_depth: 12' | Set-Content -Encoding ascii params.yaml
Select-String -Path params.yaml -Pattern 'n_estimators|max_depth'
python TP07/flow_mlops.py

Write-Host "`n=== Etape 3 : regle de qualite (max_depth 2 -> echec attendu) ===" -ForegroundColor Cyan
(Get-Content params.yaml) -replace 'max_depth: 12', 'max_depth: 2' | Set-Content -Encoding ascii params.yaml
python TP07/flow_mlops.py
(Get-Content params.yaml) -replace 'max_depth: 2 ', 'max_depth: 12' | Set-Content -Encoding ascii params.yaml
Write-Host "-> on relance : DVC reprend le modele depuis son cache, le flux repasse au vert"
python TP07/flow_mlops.py

Write-Host "`n=== Etape 4 : planification chaque lundi a 6 h ===" -ForegroundColor Cyan
prefect work-pool create --type process pool-tp
prefect --no-prompt deploy TP07/flow_mlops.py:reentrainement --name hebdomadaire --pool pool-tp --cron '0 6 * * 1'
prefect deployment inspect 'reentrainement-fraude/hebdomadaire'
Write-Host "`nSuite :"
Write-Host "  terminal 3 : .\TP07\worker_tp7.ps1        (le worker qui execute)"
Write-Host "  interface  : Deployments > hebdomadaire > Run > Quick run (etape 5)"
Write-Host "  terminal 5 : .\TP06\servir_tp6.ps1 flaml  (modele surveille, port 8101)"
Write-Host "  terminal 4 : .\TP07\nodered_tp7.ps1        (etapes 6 a 8)"
