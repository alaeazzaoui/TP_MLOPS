# TP3 - modeles et artefacts dans MLflow (etapes 1 a 5)
# Prerequis : serveur MLflow lance dans un autre terminal (.\TP01\serveur_mlflow.ps1)
# A lancer UNE seule fois (sinon le registre 'fraude' recoit 3 versions de plus)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install requests -q
New-Item -ItemType Directory -Force reports | Out-Null

Write-Host "`n=== Etape 1 : trois executions completes ===" -ForegroundColor Cyan
foreach ($p in '200 8', '300 12', '500 16') {
    $a = $p -split ' '
    python TP03/src/train_complet.py $a[0] $a[1]
}
Write-Host "`n=== Etape 2 : contenu du modele package ===" -ForegroundColor Cyan
python TP03/src/tp3_inspecter.py
Write-Host "`n=== Etape 3 : trois versions dans le registre ===" -ForegroundColor Cyan
python TP03/src/tp3_registre.py
Write-Host "`n=== Etape 4 : alias staging / production ===" -ForegroundColor Cyan
python TP03/src/tp3_alias.py
Write-Host "`n=== Etape 5 : retour arriere ===" -ForegroundColor Cyan
python TP03/src/tp3_retour_arriere.py
Write-Host "`nSuite : terminal 3 -> .\TP03\servir_tp3.ps1 ; terminal 2 -> python TP03/src/tp3_client.py"
