# TP1 - Etape 5 : enregistre la meilleure execution dans le registre et pose l'alias production
# Usage : python TP01/src/enregistrer.py            -> choisit seul l'execution de meilleur f1_test
#         python TP01/src/enregistrer.py <RUN_ID>   -> enregistre le Run ID copie depuis l'interface
import sys, mlflow
from mlflow import MlflowClient
mlflow.set_tracking_uri('http://127.0.0.1:5000')
client = MlflowClient()
if len(sys.argv) > 1:
    RUN_ID = sys.argv[1]
else:
    exp = client.get_experiment_by_name('tp1-decouverte')
    best = client.search_runs([exp.experiment_id], order_by=['metrics.f1_test DESC'],
                              max_results=1)[0]
    RUN_ID = best.info.run_id
    print('meilleure execution :', best.info.run_name, RUN_ID,
          'F1 =', round(best.data.metrics['f1_test'], 4))
mv = mlflow.register_model(f'runs:/{RUN_ID}/model', 'fraude-tp1')
client.set_registered_model_alias('fraude-tp1', 'production', mv.version)
print('version', mv.version, 'promue en production')
