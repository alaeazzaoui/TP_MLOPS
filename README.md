# tp-mlops - projet du module MLOps (11 TP)

Toutes les commandes se lancent dans **Windows PowerShell**, ouvert dans ce dossier.
Si un script .ps1 est refuse : `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned`

Installation une seule fois : `.\installer.ps1` (Python 3.11 ou plus). Sur GitHub, les enonces ne sont pas publies.

## Organisation

Un sous-dossier par TP : ses scripts `.ps1`, son code Python (`src\`) et ses guides.

| Dossier | Contenu |
|---------|---------|
| `TP01\` ... `TP11\` | tout ce qui appartient a un seul TP |
| `TPxx\captures\` | captures d'ecran et sorties des commandes du TP |
| `data\`, `models\`, `reports\` | donnees, modeles et resultats **partages** d'un TP a l'autre |
| `params.yaml`, `dvc.yaml` | reglages et pipeline DVC, communs aux TP 2, 4, 7 et 8 |
| `enonces\` | les 11 sujets (sur le poste seulement, non publies sur GitHub) |

Les chemins `data/`, `models/`, `reports/` sont relatifs a la racine, comme dans les enonces :
- les scripts `.ps1` se placent seuls a la racine, on peut les lancer de n'importe ou ;
- les commandes `python TPxx/src/...` se lancent depuis la racine `tp-mlops`.

## Apercu en images

Toutes les captures sont dans `TPxx\captures\`.

| | |
|---|---|
| **TP2** pipeline accepte et refuse ![](TP02/captures/pipeline-parent-enfants.png) | **TP3** registre et alias ![](TP03/captures/registre-staging-production.png) |
| **TP6** classement H2O AutoML ![](TP06/captures/h2o-flow-leaderboard.png) | **TP7** Node-RED detecte la panne ![](TP07/captures/nodered-flux2-panne.png) |
| **TP8** explication SHAP ![](TP08/captures/mlflow-explications.png) | **TP9** API dans Docker ![](TP09/captures/docker-construire-lancer-tester.png) |
| **TP10** espion HTTP / HTTPS ![](TP10/captures/espion-http-https.png) | **TP11** site Django ![](TP11/captures/django-benali.png) |

## Ordre et serveurs a garder ouverts

| TP | Script(s) | Fenetres a laisser ouvertes |
|----|-----------|-----------------------------|
| 1  | `TP01\run_tp1.ps1`, `TP01\dvc_tp1.ps1` | `TP01\serveur_mlflow.ps1` |
| 2  | `TP02\run_tp2.ps1`, `TP02\defis_tp2.ps1` | MLflow |
| 3  | `TP03\run_tp3.ps1`, `TP03\servir_tp3.ps1`, `python TP03/src/tp3_client.py` | MLflow |
| 4  | `TP04\run_tp4.ps1` (pauses pour les captures) | - |
| 5  | `TP05\run_tp5.ps1`, `TP05\orange.ps1` + `TP05\guide_orange_knime.md` | MLflow |
| 6  | `TP06\run_tp6.ps1`, `TP06\servir_tp6.ps1 h2o\|flaml`, `python TP06/src/client.py 8100\|8101` | MLflow, `TP06\h2o_serveur.ps1` |
| 7  | `TP07\run_tp7.ps1`, `TP07\worker_tp7.ps1`, `TP07\nodered_tp7.ps1` | MLflow, `TP07\prefect_serveur.ps1`, `TP06\servir_tp6.ps1 flaml` |
| 8  | `TP08\run_tp8.ps1`, `TP08\guide_orange.md`, `python TP08/src/h2o_xai.py` | MLflow (+ H2O pour l'etape 13) |
| 9  | `TP09\run_tp9_docker.ps1` puis `TP09\run_tp9_k8s.ps1` | Docker Desktop |
| 10 | `TP10\run_tp10.ps1` (ouvre lui-meme les serveurs) | Docker Desktop |
| 11 | `TP11\run_tp11.ps1 A`, puis `B`, `C`, `D` | Docker Desktop |

## TP1 - Boite a outils MLOps

1. Installation (une seule fois) : `.\installer.ps1`
2. Terminal 1 : `.\TP01\serveur_mlflow.ps1` puis ouvrir http://127.0.0.1:5000 (laisser ouvert)
3. Terminal 2 : `.\TP01\run_tp1.ps1` (donnees, 5 entrainements, registre + alias, prediction)
4. Terminal 2 : `.\TP01\dvc_tp1.ps1` (git init, dvc add, premier commit)

`serveur_mlflow.ps1` ajoute `--workers 1` a la commande de l'enonce : sous Windows, avec les 4 processus
par defaut, le serveur se fige par moments (12 blocages sur 504 requetes, 0 sur 4 536 avec 1 processus).

Resultats attendus : 568 fraudes ; F1 = 0.6634 / 0.8549 / 0.8636 / 0.8669 / 0.863x ;
meilleure execution rf-500-16 ; `prediction : [1]`.

Captures a faire pour le rendu : comparaison des 5 executions (cocher + Compare),
onglet Models avec `fraude-tp1` et l'alias `@production`.

Correction par rapport a l'enonce : a l'etape 6, `'montant': 8500` doit etre ecrit
`8500.0`, sinon MLflow refuse l'entree (le schema attend un decimal).
Fichier `TP01/src/enregistrer.py` : choisit seul la meilleure execution ; on peut aussi
lui passer un Run ID : `python TP01/src/enregistrer.py <RUN_ID>`.

## TP2 - Pipeline MLOps simple

Terminal 1 : `.\TP01\serveur_mlflow.ps1` (si pas deja lance). Terminal 2 :
- `.\TP02\run_tp2.ps1` : pipeline accepte (F1 0.8636), pipeline refuse (F1 0.2013, code 1), `mlflow run TP02`
- `.\TP02\defis_tp2.ps1` : defis bonus 1, 2, 3

Fichiers : `params.yaml`, `TP02/src/preparer.py`, `TP02/src/entrainer.py`, `TP02/src/evaluer.py`,
`TP02/pipeline.py`, `TP02/MLproject` ; defis : `TP02/src/valider.py`, `TP02/src/corrompre.py`, `TP02/src/mesurer.py`,
`TP02/pipeline_defi.py`, `TP02/src/seuil_cout.py`.

Captures : execution parente `pipeline` avec ses enfants ; execution refusee (tag statut=refuse).

Ce qui differe de l'enonce (version Linux) :
- commandes `sed`/`export` traduites en PowerShell ; `TP02/pipeline.py` lance les etapes avec
  `sys.executable` (le Python du .venv) au lieu de `python`
- `TP02/pipeline.py` commence par l'etape `valider` (defi 3)
- `params.yaml` contient `algo: rf` (valeur par defaut = TP2 normal) et la section `defi`
- `TP02/pipeline_defi.py` : l'adresse du serveur du prof se passe en 2e argument ; indentation corrigee

Resultats obtenus :
- Defi 1 : foret 11.4 Mo / ~40 ms ; logistique sur log10(montant) avec seuil choisi par
  validation croisee : **F1 0.8623, < 0.01 Mo, ~3 ms** -> contraintes OK. En validation croisee
  sur le train, la logistique fait 0.84 contre 0.79 pour la foret : elle devrait mieux tenir
  sur le jeu cache (la regle du TP1 est lineaire en log10(montant)).
- Defi 2 (foret) : seuil 0.06 -> 7 600 MAD au lieu de 20 800 (-63 %), mais 112 fausses
  alertes au lieu de 16 (+96 dossiers a traiter pour l'equipe).
- Defi 3 : 25 valeurs manquantes, 40 montants <= 0, nuit hors {0,1} -> code de sortie 1.

## TP3 - Modeles et artefacts dans MLflow

- Terminal 2 : `.\TP03\run_tp3.ps1` (etapes 1 a 5 ; a lancer une seule fois)
- Terminal 3 : `.\TP03\servir_tp3.ps1` (modele @production sur le port 8000, laisser ouvert)
- Terminal 2 : `python TP03/src/tp3_client.py` (etape 6 : 200 `{"predictions": [1]}` ;
  etape 7 : 400 "Model is missing inputs ['anciennete', 'freq_24h', 'nuit']")

Resultats obtenus : F1 0.8549 / 0.8636 / 0.8669 ; versions 1 (0.8669), 2 (0.8636), 3 (0.8549) ;
staging -> 2, production -> 1 ; servi [1] puis [1].

Captures : onglet Artifacts (confusion.png, importances.json, model) ; onglet Models
(3 versions, alias staging et production) ; sortie de `tp3_client.py`.

Ce qui differe de l'enonce :
- les blocs `python - << EOF` sont devenus des fichiers `TP03/src/tp3_*.py`
- `curl` (qui n'existe pas tel quel dans PowerShell 5.1) est remplace par `TP03/src/tp3_client.py`
- `skops_trusted_types` ajoute a `log_model` (obligatoire depuis MLflow 3.16, comme au TP2)
- etape 2 : avec MLflow 3 le modele n'est plus dans `mlartifacts/*/*/artifacts/model/` mais
  dans `mlartifacts/<exp>/models/m-.../artifacts/` et s'appelle `model.skops` (plus `model.pkl`) ;
  `TP03/src/tp3_inspecter.py` le retrouve tout seul
- `8500` -> `8500.0` (la signature attend un decimal pour montant)

## TP4 - Versioning des donnees avec DVC

`.\TP04\run_tp4.ps1` : tout le TP, avec une pause apres chaque etape pour faire les captures
(sorties des deux `dvc repro`, tableau `dvc exp show`, empreintes MD5 du clone).
Pas besoin du serveur MLflow pour ce TP. Stockage distant : `C:\dvcstore`.

Resultats obtenus : pointeur md5 cf9f6f86... 85 902 octets sous Windows (6203c871... 80 901 octets
dans l'enonce : memes donnees, seules les fins de ligne changent) ; apres max_depth 6 seuls
`entrainer` et `evaluer` se relancent, F1 0.8306 ; experimentations : profondeur 8 -> 0.8594,
16 -> 0.8626, 600 arbres/20 -> 0.8593 ; MD5 identique apres `dvc pull` dans le clone.

Ce qui differe de l'enonce :
- l'enonce affiche `339.34` puis `441.14` a l'etape 4 : avec ce jeu de donnees (meme md5
  6203c871...) la 1re ligne est en realite `493.42` puis `641.45` (= x 1.3), c'est normal
- `dvc init` et `dvc add` sont deja faits au TP1 : le script ne refait que ce qui manque
- `data/prepare` est retire de Git (il avait pu etre commite au TP2) car DVC le gere
- avant l'etape 1, tout est commite : `git reset --hard` ne peut donc rien vous faire perdre
- a l'etape 4, `dvc checkout data/transactions.csv.dvc` au lieu de `dvc checkout` : `dvc.yaml` existe deja
  et le modele du TP2 n'est pas encore dans DVC, la commande complete echouerait sans restaurer le CSV
- **etape 9 ajoutee** : le TP laisse les donnees v2 et la foret 600 arbres / profondeur 20,
  or les TP suivants attendent les donnees v1 et 300 / 12 (Mme Benali = 0,8899 ; avec les
  donnees v2 on obtient 0,6738). Le script remet donc tout en etat (tag `tp4-fin`).

## TP5 - AutoML et low-code

- `.\TP05\run_tp5.ps1` : reference (F1 0.7407), FLAML sur 10 / 60 / 120 s, historique `reports/flaml.log`
- Orange et KNIME (a la souris) : `TP05\guide_orange_knime.md` ; Orange se lance avec `.\TP05\orange.ps1`
- Tableau a completer : `reports\comparatif.md` (deja pre-rempli et commente)

Ecart avec l'enonce : FLAML 2.8 plante avec scikit-learn 1.10 sur sa regression logistique
(`lrl1` : "unexpected keyword argument 'n_jobs'"). Les scripts FLAML excluent donc `lrl1`
(avec scikit-learn 1.9.1, la version de l'enonce, `lrl1` fonctionne).

## TP6 - AutoML H2O et deploiement

Terminal 1 : `.\TP06\h2o_serveur.ps1` (Java 17 obligatoire). Terminal 2 : `.\TP06\run_tp6.ps1`.
Terminal 3 : `.\TP06\servir_tp6.ps1 h2o` ; terminal 4 : `.\TP06\servir_tp6.ps1 flaml`.
Terminal 2 : `python TP06/src/client.py 8100` puis `python TP06/src/client.py 8101`.
Etape 7 (panne) : redemarrer H2O puis relancer `python TP06/src/client.py 8100` : le client affiche la cause.

Resultats obtenus sur ce poste : H2O F1 **0.8613** (enonce : 0.8464, avec XGBoost, absent sous Windows),
latence 268 ms au demarrage puis 64 a 68 ms ; FLAML F1 0.8441 (lgbm), latence 15 a 16 ms. Tableau : `reports\tp6_comparaison.md`.

**Important : `h2o==3.46.0.12`**. La version actuelle de PyPI (3.48) refuse de demarrer sans
licence payante ("H2O LICENSE ERROR"). `.\TP06\run_tp6.ps1` installe la bonne version.

## TP7 - Prefect et Node-RED

Terminal 1 : `.\TP07\prefect_serveur.ps1` (http://127.0.0.1:4200). Terminal 2 : `.\TP07\run_tp7.ps1`
(flux accepte, flux refuse avec max_depth 2, retour au vert via le cache DVC, deploiement lundi 6 h).
Terminal 3 : `.\TP07\worker_tp7.ps1`. Terminal 5 : `.\TP06\servir_tp6.ps1 flaml`. Terminal 4 : `.\TP07\nodered_tp7.ps1`.

Les deux flux Node-RED sont **deja construits** : `TP07/src/nodered_flows.py` genere `TP07/nodered/flows.json`
avec votre id de deploiement Prefect et le chemin de `reports/alertes.log`, et Node-RED est lance
avec `-u TP07\nodered`, donc chaque Deploy enregistre dans ce fichier (livrable versionne). Si vous
recreez le deploiement, relancez `python TP07/src/nodered_flows.py`.
Test : bouton du flux 1 -> execution Prefect "Completed" ; arret du terminal 5 -> une ligne
`ALERTE service du modele indisponible : RequestError: connect ECONNREFUSED` toutes les 10 s.
Le flux contient aussi le controle d'explicabilite demande au TP8 (etape 14), entre `valider` et `notifier`.
Synthese : `reports\tp7_synthese.md`.

## TP8 - Explicabilite (XAI)

`.\TP08\run_tp8.ps1` : etapes 1 a 11 et 14. Tous les chiffres retrouvent ceux de l'enonce (Mme Benali
0.8899 ; SHAP nuit +0.3677, montant +0.3555 ; LIME ; contrefactuels 0.098 / 530 MAD / 92 mois ;
fuite F1 0.9323 ; EBM 0.8538 ; equite A 1.08 % / B 2.13 %).
Etape 12 (Orange) : `TP08\guide_orange.md` (`data\benali.csv` deja cree).
Etape 13 : `.\TP06\h2o_serveur.ps1` puis `python TP08/src/h2o_xai.py` (log-cotes 3.023 / 0.456 / -0.723 / 3.384).
Ces chiffres sont ceux du modele XGBoost. Si H2O affiche `XGBoost is not available` (cas sous Windows), le script
explique le meilleur GBM a la place : 4.407 / 1.327 / -0.128 / 3.648, P = 0.968 (`nuit` et `montant` restent en tete).
Fiche modele : `TP08/MODEL_CARD.md` (rubrique "Limites connues" remplie). Synthese : `reports\tp8_synthese.md`.

## TP9 - Docker et Kubernetes

`.\TP09\run_tp9_docker.ps1` (partie A) puis `.\TP09\run_tp9_k8s.ps1` (partie B : `winget install Kubernetes.kubectl Kubernetes.kind`).
Le service est dans `TP09\fraude-api\`. `TP09\fraude-api\preparer.py` copie le modele et ecrit `requirements.txt`
avec les versions **exactes** de votre .venv (sinon 0.8899 n'est pas garanti dans le conteneur).
Les appels `curl` sont remplaces par `python api/tester.py <port>` ; aux etapes 18-19 le client
s'ouvre dans une seconde fenetre pendant la mise a jour.

## TP10 - API REST securisee

`.\TP10\run_tp10.ps1` fait tout le TP (Flask/FastAPI, 6 etapes, tests, mesures, 8 attaques) en ouvrant
les serveurs dans des fenetres nommees. Dossier `TP10\tp10-api\`. A completer : vos mesures dans
`TP10\tp10-api\bilan-tp10.md` (le tableau de securite est deja rempli avec les resultats obtenus).
Differences : Flask sur **5050** (5000 = MLflow) ; attente de 61 s avant l'etape 14 sinon la version
securisee repond 429 (limite de debit de l'etape 13) au lieu de 422 ; les scripts de mesure et d'attaque
remplacent `localhost` par `127.0.0.1` (sous Windows `localhost` ajoute environ 2 s par requete).

## TP11 - Applications web et mobile

`.\TP11\run_tp11.ps1 A` (API + CORS), `B` (Flask v1/v2 et Django), `C` (React Native), `D` (conteneur,
trace, plan de tests). Dossier `TP11\tp11-projet\` : API, Flask (`app_v1.py` et `app.py`), projet Django
complet, fichiers React Native dans `app_mobile_src\` (copies dans le projet Expo par la partie C).
Parcours mobile choisi : **React Native** (Node suffit). Flask sur 5050.
Teste ici : Benali 0,8899 partout, Flask v1 -5 -> 0.0011 / v2 -> refuse, Django (formulaire,
historique, API arretee), les 5 situations de la couche service, CORS 8081/8082 autorises, 9999 refuse.
