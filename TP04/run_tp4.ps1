# TP4 - Versionner donnees et experimentations avec DVC
# Prerequis : TP1 a TP3 faits (git + dvc deja initialises par dvc_tp1.ps1)
# Le script s'arrete entre les etapes : faites vos captures puis appuyez sur Entree.
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
$projet = (Get-Location).Path
function Pause-Etape($titre) { Read-Host "`n--- $titre terminee. Entree pour continuer" | Out-Null }

Write-Host "`n=== Installation : DVC + stockage distant C:\dvcstore ===" -ForegroundColor Cyan
pip install "dvc[all]" -q
if (-not (Test-Path .git)) { git init }
if (-not (Test-Path .dvc)) { dvc init }
New-Item -ItemType Directory -Force C:\dvcstore | Out-Null
dvc remote add -d -f local C:\dvcstore
# data/prepare a pu etre commite au TP2 : DVC doit en devenir le seul responsable
git rm -r -q --cached data/prepare 2>$null
git add .
git commit -q -m 'chore: initialisation DVC et etat apres TP3'
$branche = git branch --show-current          # main ou master
Write-Host "branche courante : $branche"

Write-Host "`n=== Etape 1 : un gros fichier dans Git ===" -ForegroundColor Cyan
python TP04/src/tp4_gros.py
'gros.csv : {0:N1} Mo' -f ((Get-Item data/gros.csv).Length / 1MB)
git add -f data/gros.csv; git commit -q -m 'test: gros fichier'
'.git apres commit : {0:N1} Mo' -f ((Get-ChildItem .git -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
git reset -q --hard HEAD~1                    # on annule ce test (tout le reste est commite)
Remove-Item -Force data/gros.csv -ErrorAction SilentlyContinue
'.git apres annulation : {0:N1} Mo (ne redescend pas)' -f ((Get-ChildItem .git -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
Pause-Etape 'Etape 1'

Write-Host "`n=== Etape 2 : jeu de donnees v1 ===" -ForegroundColor Cyan
dvc add data/transactions.csv
Get-Content data/transactions.csv.dvc
"pointeur : $((Get-Item data/transactions.csv.dvc).Length) octets"
git add data/transactions.csv.dvc data/.gitignore
git commit -q -m 'data: jeu de donnees v1'
git tag -f v1
dvc push
Pause-Etape 'Etape 2'

Write-Host "`n=== Etape 3 : jeu de donnees v2 (montants x 1.3) ===" -ForegroundColor Cyan
python TP04/src/tp4_collecte_v2.py
dvc status
dvc add data/transactions.csv
git add data/transactions.csv.dvc; git commit -q -m 'data: jeu de donnees v2'
git tag -f v2; dvc push
Pause-Etape 'Etape 3'

Write-Host "`n=== Etape 4 : retour arriere complet ===" -ForegroundColor Cyan
# on ne vise que le CSV : le modele et data/prepare du TP2 ne sont pas encore dans DVC, un "dvc checkout" complet echouerait
git checkout -q v1; dvc checkout data/transactions.csv.dvc
Get-Content data/transactions.csv -TotalCount 2
git checkout -q $branche; dvc checkout data/transactions.csv.dvc
Get-Content data/transactions.csv -TotalCount 2
Write-Host "-> la 2e valeur de montant = la 1re x 1.3"
Pause-Etape 'Etape 4'

Write-Host "`n=== Etape 5 : pipeline dvc.yaml ===" -ForegroundColor Cyan
dvc repro
dvc dag
Pause-Etape 'Etape 5'

Write-Host "`n=== Etape 6 : cache et declenchement cible ===" -ForegroundColor Cyan
dvc repro                                     # rien n'a change
(Get-Content params.yaml) -replace 'max_depth: 12', 'max_depth: 6' | Set-Content -Encoding ascii params.yaml
dvc repro                                     # seuls entrainer et evaluer se relancent
dvc metrics show
Pause-Etape 'Etape 6'

Write-Host "`n=== Etape 7 : experimentations ===" -ForegroundColor Cyan
dvc exp run -S entrainement.max_depth=8
dvc exp run -S entrainement.max_depth=16
dvc exp run -S entrainement.n_estimators=600 -S entrainement.max_depth=20
dvc exp show --only-changed --drop Created --no-pager
dvc metrics diff HEAD
Pause-Etape 'Etape 7'

Write-Host "`n=== Etape 8 : un collegue clone le depot ===" -ForegroundColor Cyan
dvc push; git add .; git commit -q -m 'pipeline DVC complet'; git tag -f v3
Set-Location $env:TEMP
if (Test-Path collegue) { Remove-Item -Recurse -Force collegue }
git clone -q $projet collegue; Set-Location collegue
Get-ChildItem data -Name                      # le CSV n'est pas la
dvc pull
(Get-Item data/transactions.csv).Length
Get-FileHash data/transactions.csv -Algorithm MD5
Set-Location $projet
Get-FileHash data/transactions.csv -Algorithm MD5   # meme empreinte chez vous
Pause-Etape 'Etape 8'

Write-Host "`n=== Etape 9 (ajoutee) : retour aux donnees v1 et aux reglages de base ===" -ForegroundColor Cyan
# Les TP 5 a 11 supposent les donnees v1 et la foret 300 arbres / profondeur 12
# (dossier de Mme Benali = 0,8899). Avec les donnees v2 on obtiendrait 0,6738.
git checkout v1 -- data/transactions.csv.dvc
dvc checkout data/transactions.csv.dvc
(Get-Content params.yaml) -replace 'n_estimators: \d+', 'n_estimators: 300' -replace 'max_depth: \d+', 'max_depth: 12' | Set-Content -Encoding ascii params.yaml
dvc repro                                     # F1 0.8636
dvc push
git add .; git commit -q -m 'retour donnees v1 et reglages de base pour les TP suivants'; git tag -f tp4-fin
Write-Host 'TP4 termine.'
