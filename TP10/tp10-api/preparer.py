"""TP10 - Etapes 1 et 11 : copie le modele, ecrit requirements.txt aux versions EXACTES de votre .venv.
Lance depuis tp-mlops : python TP10/tp10-api/preparer.py"""
import os, shutil
from importlib.metadata import version
ICI = os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(ICI, 'models'), exist_ok=True)
shutil.copy('models/model.pkl', os.path.join(ICI, 'models', 'model.pkl'))
paquets = ['fastapi', 'uvicorn', 'scikit-learn', 'pandas', 'numpy', 'joblib']
lignes = [f'{p}=={version(p)}' for p in paquets]
with open(os.path.join(ICI, 'requirements.txt'), 'w') as f:
    f.write('\n'.join(lignes) + '\n')
print('modele copie dans tp10-api/models/ ; requirements.txt :', ', '.join(lignes))
