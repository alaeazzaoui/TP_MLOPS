# TP5 - Etape 2 : recherche AutoML locale avec FLAML, tracee dans MLflow
# Usage : python TP05/src/automl.py <budget en secondes>
import sys, time, pandas as pd, mlflow
from flaml import AutoML
from sklearn.model_selection import train_test_split
# 'lrl1' (regression logistique de FLAML) est exclu : FLAML 2.8 plante avec scikit-learn >= 1.10
MODELES = ['lgbm', 'rf', 'xgboost', 'extra_tree', 'xgb_limitdepth']
from sklearn.metrics import f1_score
budget = int(sys.argv[1]) if len(sys.argv) > 1 else 60       # secondes de calcul
df = pd.read_csv('data/transactions.csv')
X, y = df.drop(columns='fraude'), df['fraude']
Xtr, Xte, ytr, yte = train_test_split(X, y, test_size=0.25, random_state=42)
t0 = time.time()
a = AutoML()
a.fit(Xtr, ytr, task='classification', metric='f1',
      estimator_list=MODELES,
      time_budget=budget, verbose=0, seed=42)                  # la recherche (graine fixee)
duree = round(time.time() - t0, 1)
f1 = f1_score(yte, a.predict(Xte))
print('budget', budget, 's | modele', a.best_estimator, '| F1', round(f1, 4))
print('config :', a.best_config)
mlflow.set_tracking_uri('http://127.0.0.1:5000')
mlflow.set_experiment('tp5-automl')
with mlflow.start_run(run_name=f'flaml-{budget}s'):          # on trace la recherche
    mlflow.log_params({'outil': 'flaml', 'budget_s': budget,
                       'modele_retenu': a.best_estimator})
    mlflow.log_metrics({'f1': f1, 'duree_s': duree})
