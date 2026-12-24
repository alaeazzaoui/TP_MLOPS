# TP11 - Applications web et mobile. Usage : .\TP11\run_tp11.ps1 A   (puis B, C, D)
#   A : API avec CORS (etapes 1-3)          B : sites Flask et Django (etapes 4-9)
#   C : application React Native (10-14)    D : API en conteneur, trace, plan de tests (15-17)
# Les serveurs s'ouvrent dans de nouvelles fenetres. Pause entre les etapes (Entree).
param([ValidateSet('A', 'B', 'C', 'D')][string]$partie = 'A')
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
$racine = (Get-Location).Path
function Pause-Etape($t) { Read-Host "`n--- $t. Entree pour continuer" | Out-Null }
function Titre($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }
function Fenetre($titre, $dossier, $commande) {
    Start-Process powershell -PassThru -ArgumentList '-ExecutionPolicy', 'Bypass', '-NoExit', '-Command',
      "`$host.UI.RawUI.WindowTitle='$titre'; Set-Location '$dossier'; & '$racine\.venv\Scripts\Activate.ps1'; $commande"
}
function Arreter {                                   # ferme la fenetre ET le serveur qu'elle a lance (sinon le port reste pris)
    foreach ($p in $args) { taskkill /T /F /PID $p.Id 2>$null | Out-Null }
    Start-Sleep 1
}
$P = "$racine\TP11\tp11-projet"
$API = 'uvicorn api.main:app --host 0.0.0.0 --port 8000 --env-file .env'

if ($partie -eq 'A') {
    Titre 'Etape 1 : dossier du projet'
    pip install fastapi uvicorn python-dotenv requests -q
    python TP10/tp10-api/preparer.py
    New-Item -ItemType Directory -Force "$P\api\models" | Out-Null
    Copy-Item TP10/tp10-api/requirements.txt "$P\api" -Force
    Copy-Item TP10/tp10-api/models/model.pkl "$P\api\models" -Force
    Set-Location "$P\api"
    Get-ChildItem -Force -Name
    Select-String CMD Dockerfile
    Titre 'Etape 2 : .env, API avec CORS (fenetre "Terminal 1 - API")'
    python creer_env.py
    Fenetre 'Terminal 1 - API 8000' "$P\api" $API | Out-Null
    Start-Sleep 6
    python appel.py GET http://localhost:8000/health
    python appel.py POST http://localhost:8000/v1/predict --cle cle-app-mobile-tp11
    python verifier_cors.py                        # 8081 et 8082 autorisees, 9999 refusee
    Titre 'Etape 3 : contrat et adresse'
    Write-Host "Contrat : http://localhost:8000/docs (deja resume dans bilan-tp11.md)"
    $ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like '192.168.*' } | Select-Object -First 1).IPAddress
    if ($ip) { Write-Host "Adresse du poste : $ip"; python appel.py GET "http://${ip}:8000/health" }
    else { ipconfig }
    Set-Location $racine
    Write-Host "`nLaissez la fenetre API ouverte. Suite : .\TP11\run_tp11.ps1 B"
}

if ($partie -eq 'B') {
    pip install flask django python-dotenv -q
    Titre 'Etape 4 : Flask version 1 (http://localhost:5050) - testez Benali, -5, abc'
    $f = Fenetre 'Terminal 3 - Flask v1' $P 'flask --app web_flask/app_v1 run --port 5050'
    Start-Sleep 4; Start-Process 'http://localhost:5050'
    Pause-Etape 'Captures Flask v1 faites'
    Arreter $f
    Titre 'Etape 5 : Flask version 2 (bornes) - refaites le test -5'
    $f = Fenetre 'Terminal 3 - Flask v2' $P 'flask --app web_flask/app run --port 5050'
    Start-Sleep 4; Start-Process 'http://localhost:5050'
    Pause-Etape 'Captures Flask v2 faites'
    Arreter $f
    Titre 'Etapes 6 a 8 : Django (projet deja ecrit), base, compte admin'
    Set-Location "$P\web_django"
    python manage.py check
    python manage.py makemigrations fraude
    python manage.py migrate
    Write-Host "Creation du compte d'administration (mot de passe non affiche) :"
    python manage.py createsuperuser
    Titre 'Etape 9 : site Django (http://localhost:8080) - l API doit tourner (partie A)'
    Fenetre 'Terminal 3 - Django 8080' "$P\web_django" 'python manage.py runserver 8080' | Out-Null
    Start-Sleep 5; Start-Process 'http://localhost:8080'
    Write-Host "Tests : Benali (cochez nuit) ; -5 (F12 > Console : document.forms[0].noValidate = true) ;"
    Write-Host "        250/84/1/jour ; 12000/2/15/nuit ; API arretee ; historique : http://localhost:8080/admin/"
    Set-Location $racine
}

if ($partie -eq 'C') {
    Titre 'Etape 10 : projet Expo (React Native) - Node.js 22+ requis'
    node -v
    Set-Location $P
    if (-not (Test-Path app_mobile)) {
        npx create-expo-app@latest app_mobile --template blank
        Set-Location app_mobile
        npx expo install react-dom react-native-web
        Set-Location ..
    }
    Titre 'Etapes 11 et 13 : configuration, couche service, ecran (copies depuis app_mobile_src)'
    Copy-Item app_mobile_src\* app_mobile\ -Recurse -Force
    Titre 'Etape 12 : couche service testee sans ecran (5 situations)'
    Fenetre 'Terminal 4 - serveur muet 8998' $P 'python muet.py' | Out-Null
    Start-Sleep 2
    Set-Location app_mobile
    node --no-warnings essai.mjs
    Titre 'Etape 14 : application dans le navigateur (port 8081)'
    Fenetre 'Terminal 3 - Expo web 8081' "$P\app_mobile" 'npm run web' | Out-Null
    Write-Host "Testez Benali puis -5 dans le navigateur. Laissez Expo et le serveur muet ouverts."
    Set-Location $racine
}

if ($partie -eq 'D') {
    Set-Location "$P\api"
    Titre 'Etape 15 : API dans un conteneur (fermez d abord la fenetre "Terminal 1 - API")'
    Pause-Etape 'Fenetre API fermee'
    docker build -t fraude-api:tp11 .
    docker rm -f fraude-tp11 2>$null | Out-Null
    docker run -d --name fraude-tp11 -p 8000:8000 --env-file .env fraude-api:tp11
    Start-Sleep 5
    docker ps --format "{{.Names}} {{.Status}} {{.Ports}}"
    python appel.py POST http://localhost:8000/v1/predict --cle cle-app-mobile-tp11
    Write-Host "Reverifiez dans l'application mobile et dans Django : rien n'a change."
    Pause-Etape 'Verifications faites (notez les deux references)'
    Titre 'Etape 16 : suivre une prediction de bout en bout'
    docker logs fraude-tp11
    Pause-Etape 'References retrouvees dans le journal'
    Titre 'Etape 17 : plan de tests (voir bilan-tp11.md)'
    Write-Host "Tests 1-3, 5 : dans l'application (modifiez src/config.js puis remettez-le)."
    Write-Host "Test 4 : conteneur arrete"
    docker stop fraude-tp11
    Pause-Etape 'Test 4 fait dans l application ET dans Django'
    docker start fraude-tp11
    Write-Host "Test 6 : conteneur SANS origines autorisees (CORS)"
    docker rm -f fraude-tp11
    docker run -d --name sans-cors -p 8000:8000 -e API_KEY=cle-app-mobile-tp11 fraude-api:tp11
    Pause-Etape 'Test 6 fait (F12 > Console : blocked by CORS policy)'
    docker logs sans-cors
    docker rm -f sans-cors
    docker run -d --name fraude-tp11 -p 8000:8000 --env-file .env fraude-api:tp11
    Titre 'Etape 18 : livraison'
    Set-Location $P
    git add README.md .gitignore bilan-tp11.md api web_flask web_django app_mobile app_mobile_src muet.py
    git status --short | Select-String 'env|sqlite'   # ne doit RIEN afficher
    Set-Location $racine
    Write-Host "TP11 termine. Nettoyage : docker rm -f fraude-tp11 ; fermez les fenetres."
}
