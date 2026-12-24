# TP4 - Etape 1 : fabrique un gros fichier (~2 millions de lignes) pour voir ce qu'il devient dans Git
import pandas as pd
df = pd.read_csv('data/transactions.csv')
gros = pd.concat([df] * 400, ignore_index=True)
gros.to_csv('data/gros.csv', index=False)
print('data/gros.csv ecrit :', len(gros), 'lignes')
