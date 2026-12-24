# TP7 - Synthese : Prefect, Node-RED et integration continue

| Critere                   | Prefect (orchestrateur)                      | Node-RED (automatisation low-code)            | CI (GitHub Actions / GitLab CI)          |
|---------------------------|----------------------------------------------|-----------------------------------------------|------------------------------------------|
| Ce qui declenche          | planification (cron lundi 6 h), API, bouton  | evenement : clic, minuterie, erreur, webhook   | un push / une merge request sur le depot |
| Qui peut le modifier      | developpeur Python (flow_mlops.py)           | tout utilisateur de l'editeur web (risque)     | qui a les droits sur le depot (revue)    |
| En cas d'echec            | reessais (2 sur le pipeline), etat Failed en rouge, tache fautive identifiee | noeud catch : alerte + journal horodate (reports/alertes.log) | build rouge, merge bloque, mail aux auteurs |
| Versionnement             | fichier Python dans Git                      | export JSON (nodered/flows.json) dans Git      | fichier YAML dans le depot               |
| Adapte a                  | TRAITEMENTS recurrents et longs (reentrainer)| BRANCHER des traitements sur des evenements, surveiller | VALIDER le CODE a chaque modification |

Conclusion : les trois sont complementaires. Prefect execute et surveille le reentrainement,
Node-RED le relie a un bouton et surveille le modele en service, la CI garantit que le code
qui part en production a passe les tests.
