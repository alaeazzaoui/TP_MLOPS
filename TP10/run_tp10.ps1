# TP10 - API REST : construire, mesurer, attaquer, securiser.
# Les serveurs s'ouvrent dans de NOUVELLES fenetres (leurs journaux servent a l'etape 16).
# Pause apres chaque etape pour les captures (Entree pour continuer).
# Le serveur MLflow n'est pas utile ici ; Flask tourne sur 5050 (5000 est pris par MLflow).
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
pip install fastapi uvicorn flask requests pytest httpx trustme python-dotenv -q
function Pause-Etape($t) { Read-Host "`n--- $t terminee. Entree pour continuer" | Out-Null }
function Titre($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }
$racine = (Get-Location).Path
function Arreter {                                   # ferme la fenetre ET le serveur qu'elle a lance (sinon le port reste pris)
    foreach ($p in $args) { taskkill /T /F /PID $p.Id 2>$null | Out-Null }
    Start-Sleep 1
}
function Serveur($titre, $commande) {               # lance un serveur dans une nouvelle fenetre
    Start-Process powershell -PassThru -ArgumentList '-ExecutionPolicy', 'Bypass', '-NoExit', '-Command',
      "`$host.UI.RawUI.WindowTitle='$titre'; Set-Location '$racine\TP10\tp10-api'; & '$racine\.venv\Scripts\Activate.ps1'; $commande"
}
python TP10/tp10-api/preparer.py
Set-Location TP10/tp10-api

Titre 'Etape 2 : Flask contre FastAPI (montant=abc)'
$f = Serveur 'Flask 5050' 'flask --app flask_app run --port 5050'
$a = Serveur 'FastAPI 8000' 'uvicorn fastapi_app:app --port 8000'
Start-Sleep 6
python appel.py POST http://localhost:5050/predict
python appel.py POST http://localhost:5050/predict montant=abc
python appel.py POST http://localhost:8000/predict
python appel.py POST http://localhost:8000/predict montant=abc
Arreter $f $a
Pause-Etape 'Etape 2'

Titre 'Etape 4 : API en six etapes, codes HTTP'
$t1 = Serveur 'Terminal 1 - API 8000' 'uvicorn api.main:app --port 8000'
Start-Sleep 5
curl.exe -sv http://localhost:8000/health              # requete (>) et reponse (<) completes
python appel.py GET http://localhost:8000/health
python appel.py GET http://localhost:8000/v1/model-info
python appel.py POST http://localhost:8000/v1/predict
python appel.py POST http://localhost:8000/v1/predict montant=-5
python appel.py POST http://localhost:8000/v1/predict pays=MA
python appel.py GET http://localhost:8000/v1/predict
python appel.py POST http://localhost:8000/predict
Write-Host "-> ouvrez http://localhost:8000/docs (POST /v1/predict avec un montant de 0 : 422)"
Pause-Etape 'Etape 4'

Titre 'Etape 5 : tests automatiques'
python -m pytest -q
Pause-Etape 'Etape 5'

Titre 'Etape 6 : modele charge une fois / recharge a chaque appel'
$t3 = Serveur 'Terminal 3 - API lente 8001' 'uvicorn api.main_lent:app --port 8001'
Start-Sleep 5
python tests/charge.py http://localhost:8000/v1/predict 200 1
python tests/charge.py http://localhost:8001/v1/predict 200 1
Arreter $t3
Pause-Etape 'Etape 6'

Titre 'Etape 7 : 1 processus puis 2 processus (20 clients)'
python tests/charge.py http://localhost:8000/v1/predict 400 20
Arreter $t1
$t1 = Serveur 'Terminal 1 - API 8000 (2 workers)' 'uvicorn api.main:app --port 8000 --workers 2'
Start-Sleep 7
python tests/charge.py http://localhost:8000/v1/predict 400 20
Arreter $t1
Pause-Etape 'Etape 7'

Titre 'Etape 8 : cle forte, certificat, brouillon (HTTP) et version securisee (HTTPS)'
python creer_secrets.py
$CLE = (Get-Content .env).Split('=', 2)[1]
$b = Serveur 'Terminal 1 - BROUILLON 8001' 'uvicorn api.brouillon:app --port 8001'
$s = Serveur 'Terminal 2 - SECURISEE 8443' 'uvicorn api.main_securisee:app --port 8443 --env-file .env --ssl-certfile certs/server.pem --ssl-keyfile certs/server.key'
Start-Sleep 6
python appel.py GET https://localhost:8443/health
python appel.py POST https://localhost:8443/v1/predict --cle $CLE
python appel.py POST http://localhost:8001/v1/predict --cle admin
Pause-Etape 'Etape 8'

Titre 'Etape 9 : HTTPS - l espion (regardez sa fenetre)'
$e = Serveur 'Terminal 4 - ESPION 9001 -> 8001' 'python attaques/espion.py 9001 8001'
Start-Sleep 2
python appel.py POST http://localhost:9001/v1/predict --cle admin
Read-Host "Capture de la fenetre ESPION (HTTP : cle lisible), puis Entree" | Out-Null
Arreter $e
$e = Serveur 'Terminal 4 - ESPION 9443 -> 8443' 'python attaques/espion.py 9443 8443'
Start-Sleep 2
python appel.py POST https://localhost:9443/v1/predict --cle $CLE
Read-Host "Capture de la fenetre ESPION (HTTPS : octets chiffres), puis Entree" | Out-Null
Arreter $e
Pause-Etape 'Etape 9'

Titre 'Etape 10 : cle d API - attaque par dictionnaire'
python attaques/deviner_cle.py http://localhost:8001/v1/predict
python attaques/deviner_cle.py https://localhost:8443/v1/predict
Pause-Etape 'Etape 10'

Titre 'Etape 11 : secrets dans le code et dans l image Docker (Docker Desktop demarre)'
Select-String -Path api/brouillon.py, api/main_securisee.py -Pattern 'CLE_API ='
docker build -f Dockerfile.mauvais -t fraude-api:mauvais .
docker build -t fraude-api:securisee .
docker history --no-trunc fraude-api:mauvais | Select-String API_KEY
docker run --rm fraude-api:mauvais printenv API_KEY
docker history --no-trunc fraude-api:securisee | Select-String API_KEY
docker run --rm fraude-api:securisee printenv API_KEY
Write-Host "(rien pour l image securisee)"
Pause-Etape 'Etape 11'

Titre 'Etape 12 : validation - entrees piegees'
python attaques/entrees_piegees.py http://localhost:8001/v1/predict admin
python attaques/entrees_piegees.py https://localhost:8443/v1/predict $CLE
Pause-Etape 'Etape 12'

Titre 'Etape 13 : limite de debit - 100 requetes'
python attaques/inonder.py http://localhost:8001/v1/predict admin 100
python attaques/inonder.py https://localhost:8443/v1/predict $CLE 100
python appel.py POST https://localhost:8443/v1/predict --cle $CLE
Pause-Etape 'Etape 13'

Titre 'Etape 14 : erreurs discretes (attente de 61 s : la limite de debit doit se vider)'
Start-Sleep 61
python attaques/provoquer_erreur.py http://localhost:8001/v1/predict admin
python attaques/provoquer_erreur.py https://localhost:8443/v1/predict $CLE
Write-Host "-> correction de la faille 6 du brouillon (debug=False) et redemarrage"
(Get-Content api/brouillon.py) -replace 'debug=True', 'debug=False' | Set-Content -Encoding ascii api/brouillon.py
Arreter $b
$b = Serveur 'Terminal 1 - BROUILLON 8001 (debug=False)' 'uvicorn api.brouillon:app --port 8001'
Start-Sleep 5
python attaques/provoquer_erreur.py http://localhost:8001/v1/predict admin
Pause-Etape 'Etape 14'

Titre 'Etape 15 : conteneur sans privileges'
docker rm -f mauvais securisee 2>$null | Out-Null
docker run -d --name mauvais -p 8081:8000 fraude-api:mauvais
docker run -d --name securisee -p 8082:8000 --env-file .env fraude-api:securisee
Start-Sleep 5
python appel.py POST http://localhost:8082/v1/predict --cle $CLE
docker exec mauvais whoami
docker exec mauvais touch models/modele_pirate.pkl
docker exec mauvais ls -l models
docker exec securisee whoami
docker exec securisee touch models/modele_pirate.pkl
docker exec securisee ls -l models
Pause-Etape 'Etape 15'

Titre 'Etape 16 : journal - comparez les fenetres BROUILLON et SECURISEE'
Read-Host "Captures des deux fenetres de serveur, puis Entree" | Out-Null

Titre 'Etape 17 : nettoyage'
docker rm -f mauvais securisee
docker rmi fraude-api:mauvais
Arreter $b $s
(Get-Content api/brouillon.py) -replace 'debug=False', 'debug=True' | Set-Content -Encoding ascii api/brouillon.py
Set-Location $racine
git status --short TP10/tp10-api            # .env et certs ne doivent PAS apparaitre
Write-Host 'TP10 termine. Completez TP10\tp10-api\bilan-tp10.md avec vos mesures. Image fraude-api:securisee gardee pour le TP11.'
