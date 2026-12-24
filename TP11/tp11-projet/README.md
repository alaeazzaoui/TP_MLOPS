# TP 11 - Projet fraude : modele + API REST + applications web et mobile

## API (dossier api/, port 8000)
    cd api
    uvicorn api.main:app --host 0.0.0.0 --port 8000 --env-file .env
ou dans un conteneur :
    docker build -t fraude-api:tp11 api
    docker run -d --name fraude-tp11 -p 8000:8000 --env-file api/.env fraude-api:tp11
Le fichier api/.env (non commite, cree par `python api/creer_env.py` depuis api/) contient API_KEY
et ORIGINES_WEB : les pages web autorisees a appeler l'API, separees par des virgules
(8081 Expo, 8082 Flutter web). Apres toute modification de .env : redemarrer l'API.
Verification : python verifier_cors.py

## Applications web (depuis ce dossier)
    Flask v1 (sans bornes)      : flask --app web_flask/app_v1 run --port 5050
    Flask v2 (modele dans le site, bornes verifiees) : flask --app web_flask/app run --port 5050
    Django (appelle l'API)      : cd web_django ; python manage.py migrate
                                  python manage.py runserver 8080
    Historique Django           : http://localhost:8080/admin/ (python manage.py createsuperuser)
Port 5050 au lieu de 5000 : le port 5000 est deja pris par le serveur MLflow du module.

## Application mobile
Parcours choisi : React Native (Expo) -> app_mobile/
Les fichiers ecrits (App.js, src/config.js, src/service.js, essai.mjs) sont dans app_mobile_src/ ;
`..\run_tp11.ps1 C` cree le projet Expo app_mobile/ et les y copie.
Adresse et cle de l'API : src/config.js
    cd app_mobile ; npm run web   (port 8081, ou npx expo start + Expo Go)

## Contrat
POST /v1/predict, en-tete X-API-Key
envoi   : {montant, anciennete, freq_24h, nuit}
reponse : {fraude, probabilite, version_modele, id_requete}
Test : Mme Benali (1800, 30, 4, 1) -> probabilite 0.8899

## Ports
8000 API   5050 Flask   8080 Django   8081 Expo web   8082 Flutter web   8998 serveur muet
