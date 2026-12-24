# TP6 - Etape 5 : appelle un point de terminaison MLflow et mesure la latence (50 appels)
# Usage : python TP06/src/client.py 8100   (H2O)   |   python TP06/src/client.py 8101   (FLAML)
import sys, time, statistics, requests
PORT = sys.argv[1] if len(sys.argv) > 1 else '8100'   # 8100 : H2O, 8101 : FLAML
URL = f'http://127.0.0.1:{PORT}/invocations'
CORPS = {'dataframe_records': [{'montant': 8500.0, 'anciennete': 3,
                                'freq_24h': 9, 'nuit': 1}]}
r = requests.post(URL, json=CORPS, timeout=10)
if r.status_code != 200:                      # etape 7 : on affiche la vraie cause de l'erreur
    err = r.json()
    print('reponse :', r.status_code, err.get('error_code'), '-', err.get('message'))
    trace = [l for l in err.get('stack_trace', '').splitlines() if l.strip()]
    print('cause   :', '\n          '.join(trace[-3:]))
    sys.exit(1)
print('reponse :', r.status_code, r.json())
lat = []
for _ in range(50):                            # 50 appels pour mesurer
    t = time.perf_counter()
    requests.post(URL, json=CORPS, timeout=10)
    lat.append((time.perf_counter() - t) * 1000)
lat.sort()
print('mediane', round(statistics.median(lat), 1), 'ms')
print('p95    ', round(lat[int(0.95 * len(lat))], 1), 'ms')
