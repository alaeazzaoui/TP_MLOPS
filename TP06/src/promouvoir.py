# TP6 - Etapes 4 et 6 : pose l'alias production sur la DERNIERE version d'un modele du registre
# Usage : python TP06/src/promouvoir.py fraude-h2o   |   python TP06/src/promouvoir.py fraude-flaml
import sys, mlflow
from mlflow import MlflowClient
nom = sys.argv[1]
mlflow.set_tracking_uri('http://127.0.0.1:5000')
c = MlflowClient()
v = max(int(m.version) for m in c.search_model_versions(f"name='{nom}'"))
c.set_registered_model_alias(nom, 'production', v)   # derniere version
print(nom, ': version', v, 'promue en production')
