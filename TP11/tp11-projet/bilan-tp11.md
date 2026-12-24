# TP 11 - Bilan
Parcours mobile : React Native        Appareil : navigateur / emulateur / telephone

## Contrat (etape 3)
| Champ envoye | Type   | Bornes            |   | Champ renvoye  | Type   |
|--------------|--------|-------------------|---|----------------|--------|
| montant      | float  | > 0 et <= 1 000 000 |   | fraude         | bool   |
| anciennete   | int    | 0 a 600 (mois)    |   | probabilite    | float  |
| freq_24h     | int    | 0 a 500           |   | version_modele | string |
| nuit         | int    | 0 ou 1            |   | id_requete     | string |
Codes : 200 succes, 401 cle absente/invalide, 422 donnees refusees, 429 trop de requetes.

## Flask et Django (etapes 4 a 9) - valeurs obtenues lors de la preparation
| Test          | Flask v1                              | Flask v2                       | Django                                     |
|---------------|---------------------------------------|--------------------------------|--------------------------------------------|
| Mme Benali    | Fraude probable : 0.8899              | Fraude probable : 0.8899       | Fraude probable : 0,8899 - modele 1.0.0, ref |
| montant = -5  | Transaction normale : 0.0011 (absurde)| Valeur hors bornes : montant   | refuse par le formulaire (>= 0.01)         |
| API arretee   | (sans objet)                          | (sans objet)                   | Service de prediction indisponible...      |

## Plan de tests (etape 17)
| # | Test                  | Message attendu                         | Obtenu | Capture |
|---|-----------------------|-----------------------------------------|--------|---------|
| 1 | Mme Benali            | verdict, 0.8899, version, reference     | conforme, ref. f487b481 | mobile-3-resultat.png |
| 2 | montant = -5          | Donnees saisies invalides.              | conforme | mobile-4-erreur.png |
| 3 | mauvaise cle          | Application non autorisee.              |        |         |
| 4 | conteneur arrete      | Pas de connexion / Service indisponible |        |         |
| 5 | API muette            | Le service ne repond pas, reessayez.    |        |         |
| 6 | sans CORS (web)       | Pas de connexion au service.            |        |         |
| 7 | Django, montant -5    | refuse, aucune ligne dans le journal    | refuse, 0 ligne | django-montant-negatif.png |
| 8 | mode avion (tel.)     | Pas de connexion au service.            |        |         |

## Trace (etape 16)
Reference application : 42db8b6f   Reference Django : 1338d195   Lignes du journal : 2 (une par reference)
