# TP3 - Etape 2 : inspecte le modele packagé de la derniere execution de tp3-registre
import os, mlflow
from mlflow import MlflowClient
mlflow.set_tracking_uri('http://127.0.0.1:5000')
c = MlflowClient()
exp = c.get_experiment_by_name('tp3-registre')
run = c.search_runs([exp.experiment_id], order_by=['start_time DESC'], max_results=1)[0]
dossier = mlflow.artifacts.download_artifacts(f'runs:/{run.info.run_id}/model')
# NB : avec MLflow 3, le modele est range dans mlartifacts/<exp>/models/m-.../artifacts
print('contenu du dossier model :', sorted(os.listdir(dossier)))
print(open(os.path.join(dossier, 'MLmodel')).read())
