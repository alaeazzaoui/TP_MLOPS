# TP 10 - Bilan

## Mesures (etapes 6 et 7) - faites sur ce poste
| Mesure                          | req/s | mediane | p95 |
|---------------------------------|-------|---------|-----|
| Modele charge une seule fois    | 29    | 33.5 ms | 45.6 ms |
| Modele recharge a chaque appel  | 9     | 102.1 ms | 151.9 ms |
| 1 processus, 20 clients         | 38    | 510.2 ms | 655.1 ms |
| 2 processus, 20 clients         | 53    | 370.1 ms | 694.7 ms |

## Securite (etapes 9 a 16)
| Pratique            | Attaque            | Brouillon                                  | Version securisee                              |
|---------------------|--------------------|--------------------------------------------|------------------------------------------------|
| 1 HTTPS             | espion             | cle `admin` et dossier lus en clair        | octets chiffres, rien de lisible               |
| 2 Cle d'API         | dictionnaire       | cle trouvee en 11 essais                   | 14 essais, 14 x 401                            |
| 3 Secrets           | docker history     | `ENV API_KEY=...` visible, printenv la donne | aucune cle dans l'image (fournie par --env-file) |
| 4 Validation        | entrees piegees    | 3 x 200 absurdes (montant negatif, nuit=7, role) + 3 x 500 | 6 x 422 avant d'appeler le modele |
| 5 Limite de debit   | 100 requetes       | 100 x 200                                  | 60 x 200 puis 40 x 429                         |
| 6 Erreurs discretes | montant = abc      | 500 + trace complete (chemins, code, libs) | 422 en JSON (et 500 muet une fois debug=False) |
| 7 Sans privileges   | touch dans models/ | root : faux modele depose                  | utilisateur app : Permission denied            |
| 8 Journal           | lecture des logs   | cle et donnees du client dans le journal   | id, version, proba, duree ; 401/422/429 visibles |
