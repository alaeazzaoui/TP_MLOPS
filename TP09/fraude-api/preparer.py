"""TP9 - Etapes 2 et 4 : copie le modele et ecrit requirements.txt avec les versions EXACTES
de votre .venv (celles qui ont entraine models/model.pkl). Lance depuis tp-mlops : python TP09/fraude-api/preparer.py"""
import os, shutil
from importlib.metadata import version
ICI = os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(ICI, 'models'), exist_ok=True)
shutil.copy('models/model.pkl', os.path.join(ICI, 'models', 'model.pkl'))
paquets = ['fastapi', 'uvicorn', 'scikit-learn', 'pandas', 'numpy', 'joblib']
lignes = [f'{p}=={version(p)}' for p in paquets]
with open(os.path.join(ICI, 'requirements.txt'), 'w') as f:
    f.write('\n'.join(lignes) + '\n')
print('modele copie dans fraude-api/models/ ; requirements.txt :')
print('\n'.join('  ' + l for l in lignes))
