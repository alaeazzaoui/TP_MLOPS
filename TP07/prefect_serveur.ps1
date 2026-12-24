# TP7 - Etape 1 : serveur Prefect + tableau de bord http://127.0.0.1:4200 (terminal 1, laisser ouvert)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
prefect server start
