# TP5 - installe (premiere fois) puis lance Orange dans son propre environnement
if (-not (Test-Path $HOME\orange-env)) {
    python -m venv $HOME\orange-env
    & $HOME\orange-env\Scripts\pip install orange3 PyQt5 PyQtWebEngine
}
& $HOME\orange-env\Scripts\python -m Orange.canvas
