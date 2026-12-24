# TP7 - Workflow Prefect : rejoue le pipeline DVC, lit les metriques, valide, notifie
# Usage : python TP07/flow_mlops.py   (serveur Prefect lance : .\TP07\prefect_serveur.ps1)
import os, sys, json, subprocess, yaml
from prefect import flow, task, get_run_logger
# TP8, etape 14 : garde-fou d'explicabilite, ajoute au flux entre l'evaluation et la notification
RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RACINE, 'TP08', 'src'))
from flow_xai import expliquer, controler

@task(retries=2, retry_delay_seconds=10)           # 2 reessais en cas d'echec
def rejouer_pipeline():
    # sys.executable -m dvc : le DVC du .venv, meme quand c'est le worker qui lance le flux
    r = subprocess.run([sys.executable, '-m', 'dvc', 'repro'], capture_output=True, text=True)
    get_run_logger().info(r.stdout[-800:])
    if r.returncode != 0:
        raise RuntimeError(r.stderr[-500:])
    return 'pipeline rejoue'

@task
def lire_metriques():
    with open('reports/metrics.json') as f:
        return json.load(f)

@task
def valider(mets):
    with open('params.yaml') as f:
        seuil = yaml.safe_load(f)['validation']['seuil_f1']
    if mets['f1'] < seuil:                         # regle de qualite
        raise ValueError(f"F1 {mets['f1']} < seuil {seuil} : modele refuse")
    get_run_logger().info(f"F1 {mets['f1']} >= {seuil} : modele accepte")
    return True

@task
def notifier(mets):
    get_run_logger().info(f"NOTIFICATION equipe : nouveau modele F1={mets['f1']}")

@flow(name='reentrainement-fraude', log_prints=True)
def reentrainement():
    rejouer_pipeline()
    mets = lire_metriques()
    valider(mets)
    controler(expliquer('models/model.pkl', 'data/transactions.csv'))    # TP8 : explications plausibles ?
    notifier(mets)

if __name__ == '__main__':
    reentrainement()
