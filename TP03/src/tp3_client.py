# TP3 - Etapes 6 et 7 : appelle le service HTTP (remplace curl, identique sous Windows)
import json, requests
URL = 'http://127.0.0.1:8000/invocations'
ok = {'dataframe_records': [{'montant': 8500.0, 'anciennete': 3, 'freq_24h': 9, 'nuit': 1}]}
r = requests.post(URL, json=ok)
print('Etape 6 - requete valide   :', r.status_code, r.text)
ko = {'dataframe_records': [{'montant': 8500.0}]}             # colonnes manquantes
r = requests.post(URL, json=ko)
print('Etape 7 - requete invalide :', r.status_code)
try:
    print(json.dumps(r.json(), indent=2, ensure_ascii=False)[:800])
except ValueError:
    print(r.text[:800])
