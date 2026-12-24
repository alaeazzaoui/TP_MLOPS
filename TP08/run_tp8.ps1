# TP8 - XAI, partie A (etapes 1 a 11) + garde-fou Prefect (etape 14)
# Prerequis : serveur MLflow lance ; models/model.pkl = foret 300/12 sur donnees v1 (fin du TP4)
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install shap lime interpret fairlearn matplotlib -q
python -c "import shap, lime, interpret, fairlearn; print('shap', shap.__version__)"
New-Item -ItemType Directory -Force reports | Out-Null
if (-not (Test-Path models/model.pkl)) { dvc repro }      # recree la foret si besoin

$etapes = [ordered]@{
  'Etape 1 : Mme Benali + importances (MDI / permutation)' = 'TP08/src/xai_importance.py'
  'Etape 2 : PDP et ICE'                                  = 'TP08/src/xai_pdp.py'
  'Etape 3 : SHAP local (Mme Benali)'                     = 'TP08/src/xai_local.py'
  'Etape 4 : SHAP global'                                 = 'TP08/src/xai_global.py'
  'Etape 5 : LIME et stabilite'                           = 'TP08/src/xai_lime.py'
  'Etape 6 : contrefactuels'                              = 'TP08/src/contrefactuel.py'
  'Etape 7 : fuite de donnees'                            = 'TP08/src/fuite.py'
  'Etape 8 : modeles lisibles'                            = 'TP08/src/lisibles.py'
  'Etape 9 : EBM, monotonie, substitut'                   = 'TP08/src/ebm_monotonie.py'
  'Etape 10 : equite (Fairlearn)'                         = 'TP08/src/equite.py'
  'Etape 11 : journalisation MLflow + fiche modele'       = 'TP08/src/journaliser.py'
}
foreach ($e in $etapes.GetEnumerator()) {
    Write-Host "`n=== $($e.Key) ===" -ForegroundColor Cyan
    python $e.Value
}
Write-Host "`n=== Etape 14 : garde-fou d'explicabilite (Prefect) ===" -ForegroundColor Cyan
python TP08/src/flow_xai.py
python TP08/src/flow_xai.py models/model_fuite.pkl data/transactions_fuite.csv
Write-Host "`nPartie B : TP08\guide_orange.md (etape 12) ; H2O : .\TP06\h2o_serveur.ps1 puis python TP08/src/h2o_xai.py (etape 13)"
