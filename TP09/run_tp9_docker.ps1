# TP9 - Partie A : Docker (etapes 1 a 10). Prerequis : Docker Desktop demarre.
# Le script s'arrete apres chaque etape pour vos captures (Entree pour continuer).
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install fastapi uvicorn -q
function Pause-Etape($t) { Read-Host "`n--- $t terminee. Entree pour continuer" | Out-Null }
function Titre($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }

Titre 'Etape 1 : premiers conteneurs'
docker --version
python --version
docker run --rm python:3.12-slim python --version
docker run --rm python:3.12-slim python -c "print('Bonjour depuis un conteneur')"
docker run --name essai python:3.12-slim python --version
docker ps
docker ps -a
docker rm essai
docker images
Pause-Etape 'Etape 1'

Titre 'Etapes 2 et 4 : modele + requirements.txt aux versions exactes de votre .venv'
python -c "import sklearn; print('scikit-learn', sklearn.__version__)"
python TP09/fraude-api/preparer.py
Set-Location TP09/fraude-api
Copy-Item api/main.py api/main.py.orig -Force       # copie de securite (etapes 9, 18, 19)
Pause-Etape 'Etapes 2 a 5'

Titre 'Etape 6 : construire l image'
docker build -t fraude-api:1.0 .
docker images fraude-api
Pause-Etape 'Etape 6'

Titre 'Etape 7 : lancer et tester le conteneur'
docker rm -f fraude 2>$null | Out-Null
docker run -d --name fraude -p 8000:8000 fraude-api:1.0
Start-Sleep 4
docker ps
python api/tester.py 8000                            # 0.8899 puis code 422
Write-Host "-> ouvrez http://localhost:8000/docs (POST /predict > Try it out > Execute)"
Pause-Etape 'Etape 7'

Titre 'Etape 8 : observer, arreter, nettoyer'
docker logs fraude
docker exec fraude python -c "import sklearn; print(sklearn.__version__)"
docker exec fraude ls /app /app/models
docker stats --no-stream fraude
docker stop fraude
docker ps -a
docker rm fraude
docker ps -a
Pause-Etape 'Etape 8'

Titre 'Etape 9 : ordre des instructions et cache (notez les durees "Building")'
Add-Content api/main.py '# modification'
docker build -t fraude-api:1.1 .                     # bon ordre : pip install CACHED
@'
FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install --no-cache-dir -r requirements.txt
CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000"]
'@ | Set-Content -Encoding ascii Dockerfile.mauvais
docker build -f Dockerfile.mauvais -t fraude-api:mauvais .   # premiere fois
Add-Content api/main.py '# modification 2'
docker build -f Dockerfile.mauvais -t fraude-api:mauvais .   # apres modification : tout est reinstalle
Copy-Item api/main.py.orig api/main.py -Force        # on retire les lignes "# modification"
Remove-Item Dockerfile.mauvais
docker rmi fraude-api:1.1 fraude-api:mauvais
Pause-Etape 'Etape 9'

Titre 'Etape 10 : transporter l image sans registre'
docker images fraude-api:1.0
docker save -o fraude-api-1.0.tar fraude-api:1.0
'{0:N0} Mo' -f ((Get-Item fraude-api-1.0.tar).Length / 1MB)
docker rmi fraude-api:1.0
docker load -i fraude-api-1.0.tar
docker images fraude-api:1.0                         # meme ID qu'avant
Set-Location (Split-Path $PSScriptRoot)
Write-Host "`nPartie A terminee. Partie B : .\TP09\run_tp9_k8s.ps1"
