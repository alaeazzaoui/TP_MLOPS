# TP7 - Etapes 6 a 9 : Node-RED avec les deux flux deja construits (terminal 4, laisser ouvert)
# Prerequis : Node.js 18+ ; deploiement Prefect cree par run_tp7.ps1
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
if (-not (Get-Command node-red -ErrorAction SilentlyContinue)) { npm install -g node-red }
# Genere TP07/nodered/flows.json avec VOTRE id de deploiement et le chemin de reports/alertes.log
if (-not (Test-Path TP07/nodered/flows.json)) { python TP07/src/nodered_flows.py }
# -u TP07\nodered : Node-RED lit ET enregistre ses flux dans TP07/nodered/flows.json (versionne avec Git)
node-red.cmd -u TP07\nodered
