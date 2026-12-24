# TP2 - Defi 1 : pipeline du defi
# Usage : python TP02/pipeline_defi.py binome-07 [adresse du serveur]
#   ex. : python TP02/pipeline_defi.py binome-07 http://192.168.1.20:5000   (serveur du prof)
#   sans adresse : serveur local http://127.0.0.1:5000
import os, sys, subprocess, json, yaml, mlflow
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))    # racine du projet
BINOME = sys.argv[1]
SERVEUR = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5000'
P = yaml.safe_load(open('params.yaml'))
mlflow.set_tracking_uri(SERVEUR)
mlflow.set_experiment('defi-tp2')
with mlflow.start_run(run_name=BINOME):
    for etape in ['preparer', 'entrainer', 'evaluer', 'mesurer']:
        subprocess.run([sys.executable, f'TP02/src/{etape}.py'], check=True)
    mets = json.load(open('reports/metrics.json'))
    mes = json.load(open('reports/mesures.json'))
    ok = (mes['taille_mo'] <= P['defi']['taille_max_mo']
          and mes['latence_ms'] <= P['defi']['latence_max_ms'])
    mlflow.log_params(P['entrainement'])
    mlflow.log_metrics({**mets, **mes})
    mlflow.set_tags({'binome': BINOME, 'contraintes': 'ok' if ok else 'hors-contraintes'})
    print(f"{BINOME} : F1 {mets['f1']} | {mes['taille_mo']} Mo | {mes['latence_ms']} ms"
          f" | contraintes {'OK' if ok else 'NON respectees'}")
