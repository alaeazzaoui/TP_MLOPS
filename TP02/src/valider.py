# TP2 - Defi 3 : etape 0, refuse les mauvaises donnees avant toute preparation
import sys, pandas as pd
fichier = sys.argv[1] if len(sys.argv) > 1 else 'data/transactions.csv'
df = pd.read_csv(fichier)
erreurs = []
attendues = ['montant', 'anciennete', 'freq_24h', 'nuit', 'fraude']
manquantes = [c for c in attendues if c not in df.columns]
if manquantes:                                       # sans les colonnes, inutile d'aller plus loin
    print('VALIDATION ECHOUEE'); print(' - colonnes manquantes :', manquantes); sys.exit(1)
nb_na = int(df[attendues].isna().sum().sum())
if nb_na:
    erreurs.append(f'valeurs manquantes : {nb_na}')
if (df['montant'] <= 0).any():
    erreurs.append(f"montants <= 0 : {int((df['montant'] <= 0).sum())} lignes")
if not df['nuit'].dropna().isin([0, 1]).all():
    erreurs.append('nuit doit valoir 0 ou 1')
if (df['freq_24h'].dropna() < 1).any():
    erreurs.append('freq_24h doit etre >= 1')
if (df['anciennete'].dropna() < 0).any():
    erreurs.append('anciennete doit etre >= 0')
if not df['fraude'].dropna().isin([0, 1]).all():
    erreurs.append('fraude doit valoir 0 ou 1')
taux = df['fraude'].mean()
if not 0.01 <= taux <= 0.50:
    erreurs.append(f'taux de fraude hors de [1 %, 50 %] : {taux:.1%}')
if erreurs:
    print('VALIDATION ECHOUEE'); [print(' -', e) for e in erreurs]; sys.exit(1)
print(f'validation OK : {len(df)} lignes, taux de fraude {taux:.1%}')
