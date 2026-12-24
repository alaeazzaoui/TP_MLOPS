# TP7 - Etape 4 : worker Prefect qui execute les flux planifies (terminal 3, laisser ouvert)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
prefect worker start --pool pool-tp
