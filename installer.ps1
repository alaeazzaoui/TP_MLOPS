# Installation de l'environnement du module (a lancer UNE fois, dans le dossier tp-mlops)
# Si le script est refuse : Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip -q
pip install -r requirements.txt
New-Item -ItemType Directory -Force data, models, reports | Out-Null
mlflow --version
dvc --version
