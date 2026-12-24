# TP1 - Etape 2 : serveur de suivi MLflow. Laissez ce terminal ouvert.
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
# --workers 1 : sous Windows, avec les 4 processus par defaut, le serveur se fige par moments
mlflow server --host 127.0.0.1 --port 5000 --workers 1 `
  --backend-store-uri sqlite:///mlflow.db `
  --default-artifact-root ./mlartifacts
