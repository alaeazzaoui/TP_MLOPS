# TP2 - Defi 2 : seuil de decision qui minimise le cout pour la banque
import joblib, numpy as np, pandas as pd
from sklearn.metrics import confusion_matrix
COUT_FN, COUT_FP = 1000, 50          # fraude manquee / fausse alerte, en MAD
te = pd.read_csv('data/prepare/test.csv')
m = joblib.load('models/model.pkl')
proba = m.predict_proba(te.drop(columns='fraude'))[:, 1]    # probabilite de fraude
def cout(seuil):
    tn, fp, fn, tp = confusion_matrix(te['fraude'], (proba >= seuil).astype(int)).ravel()
    return int(COUT_FN * fn + COUT_FP * fp), int(fn), int(fp)
base = cout(0.50)
print('seuil 0.50 :', base)
seuils = np.round(np.arange(0.05, 0.951, 0.01), 2)
resultats = [(s, *cout(s)) for s in seuils]
s, c, fn, fp = min(resultats, key=lambda r: r[1])           # cout minimal
print(f'meilleur seuil : {s:.2f} | cout {c} MAD | {fn} fraudes manquees | {fp} fausses alertes')
print(f'economie : {base[0] - c} MAD ({(base[0] - c) / base[0]:.0%}) | '
      f'fausses alertes : {base[2]} -> {fp} ({fp - base[2]:+d} dossiers a traiter)')
