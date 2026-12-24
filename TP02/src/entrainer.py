# TP2 - Etape 3 : entrainement. Ne lit que les fichiers de l'etape de preparation.
import os, yaml, numpy as np, pandas as pd, joblib
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import FunctionTransformer, StandardScaler
from sklearn.model_selection import TunedThresholdClassifierCV
p = yaml.safe_load(open('params.yaml'))['entrainement']
tr = pd.read_csv('data/prepare/train.csv')                 # entree : sortie de l'etape 1
X, y = tr.drop(columns='fraude'), tr['fraude']
if p.get('algo', 'rf') == 'logreg':
    # Defi 1 : la regle qui a genere les donnees (TP1) est LINEAIRE en log10(montant),
    # anciennete, freq_24h et nuit -> log du montant + regression logistique.
    # Le seuil de decision est choisi par validation croisee sur le TRAIN (jamais le test)
    # pour maximiser le F1. Modele de quelques Ko, prediction ~10x plus rapide.
    prep = ColumnTransformer([('log', FunctionTransformer(np.log10), ['montant'])],
                             remainder='passthrough')
    base = make_pipeline(prep, StandardScaler(), LogisticRegression(max_iter=1000))
    m = TunedThresholdClassifierCV(base, scoring='f1', cv=5, random_state=0)
else:
    m = RandomForestClassifier(n_estimators=p['n_estimators'],
                               max_depth=p['max_depth'], random_state=42)
m.fit(X, y)
os.makedirs('models', exist_ok=True)
joblib.dump(m, 'models/model.pkl')                         # sortie : l'artefact modele
print('entrainement : modele ecrit dans models/model.pkl')
