# TP2 - Defis bonus 1, 2 et 3 (le defi 4 se fait avec un autre binome)
# Prerequis : serveur MLflow lance, run_tp2.ps1 deja execute
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1

Write-Host "`n=== Defi 3 : validation des donnees ===" -ForegroundColor Cyan
python TP02/src/valider.py
python TP02/src/corrompre.py
python TP02/src/valider.py data/transactions_corrompu.csv
Write-Host "code de sortie : $LASTEXITCODE"

Write-Host "`n=== Defi 2 : seuil qui coute le moins cher (foret de base) ===" -ForegroundColor Cyan
python TP02/src/seuil_cout.py

Write-Host "`n=== Defi 1 : modele de base ===" -ForegroundColor Cyan
python TP02/src/mesurer.py
Write-Host "-> notez votre latence, divisez-la par 3 et mettez le resultat dans params.yaml (defi: latence_max_ms)"
python TP02/pipeline_defi.py binome-07          # remplacez binome-07 par votre binome

Write-Host "`n=== Defi 1 : modele logistique (algo: logreg) ===" -ForegroundColor Cyan
(Get-Content params.yaml) -replace 'algo: rf  ', 'algo: logreg' | Set-Content -Encoding ascii params.yaml
python TP02/pipeline_defi.py binome-07          # ajoutez l'adresse du serveur du prof en 2e argument
python TP02/src/seuil_cout.py
(Get-Content params.yaml) -replace 'algo: logreg', 'algo: rf  ' | Set-Content -Encoding ascii params.yaml
python TP02/src/entrainer.py                    # remet le modele de base dans models/model.pkl
