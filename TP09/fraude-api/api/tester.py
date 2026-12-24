"""Teste le service depuis Windows (remplace curl) : /health, Mme Benali, requete incomplete.
Usage : python api/tester.py [port]   (8000 = Docker, 8080 = Kubernetes via port-forward)"""
import json, sys, urllib.request, urllib.error
PORT = sys.argv[1] if len(sys.argv) > 1 else "8000"
BASE = f"http://localhost:{PORT}"


def appel(chemin, corps=None):
    data = json.dumps(corps).encode() if corps is not None else None
    req = urllib.request.Request(BASE + chemin, data, {"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return r.status, json.load(r)
    except urllib.error.HTTPError as e:
        return e.code, None


print("GET  /health              :", appel("/health")[1])
print("POST /predict Mme Benali  :", appel("/predict", {"montant": 1800, "anciennete": 30,
                                                        "freq_24h": 4, "nuit": 1})[1])
print("POST /predict sans 'nuit' : code", appel("/predict", {"montant": 1800, "anciennete": 30,
                                                             "freq_24h": 4})[0])
