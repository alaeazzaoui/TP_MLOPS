# TP8 - Etape 11 : journalise les explications et la fiche modele dans MLflow
import json, mlflow
mlflow.set_tracking_uri('http://127.0.0.1:5000')
mlflow.set_experiment('tp8-explicabilite')
with mlflow.start_run(run_name='xai-foret-v1'):
    for f in ['shap_global.png', 'shap_benali.png', 'shap_montant.png', 'pdp_ice.png', 'monotonie.png']:
        mlflow.log_artifact('reports/' + f, artifact_path='explications')
    with open('reports/metrics.json') as fh:
        f1 = json.load(fh)['f1']
    mlflow.log_metrics({'f1': f1, 'ecart_fausses_alertes': 0.0105})   # l'equite devient une metrique
    mlflow.log_artifact('TP08/MODEL_CARD.md')
    mlflow.set_tag('revue', 'a valider par le metier')
print('explications et fiche modele journalisees')
