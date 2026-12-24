# TP7 - Etapes 7 et 8 : genere TP07/nodered/flows.json (les deux flux Node-RED, prets a l'emploi)
# - lit l'identifiant du deploiement Prefect 'reentrainement-fraude/hebdomadaire'
# - ecrit le chemin complet de reports/alertes.log
# Usage : python TP07/src/nodered_flows.py [ID_DU_DEPLOIEMENT]
# Puis : node-red -u TP07/nodered   (Node-RED charge TP07/nodered/flows.json et y enregistre chaque Deploy)
import os, sys, json, asyncio

def id_deploiement():
    if len(sys.argv) > 1:
        return sys.argv[1]
    from prefect.client.orchestration import get_client
    async def lire():
        async with get_client() as c:
            d = await c.read_deployment_by_name('reentrainement-fraude/hebdomadaire')
            return str(d.id)
    return asyncio.run(lire())

ID = id_deploiement()
JOURNAL = os.path.abspath('reports/alertes.log').replace('\\', '/')
CORPS = '{"dataframe_records":[{"montant":8500.0,"anciennete":3,"freq_24h":9,"nuit":1}]}'

def debug(i, z, nom, x, y):
    return {"id": i, "type": "debug", "z": z, "name": nom, "active": True, "tosidebar": True,
            "console": False, "tostatus": True, "complete": "payload", "targetType": "msg",
            "statusVal": "payload", "statusType": "auto", "x": x, "y": y, "wires": []}

def change(i, z, nom, expr, typ, x, y, sortie):
    return {"id": i, "type": "change", "z": z, "name": nom,
            "rules": [{"t": "set", "p": "payload", "pt": "msg", "to": expr, "tot": typ}],
            "action": "", "property": "", "from": "", "to": "", "reg": False,
            "x": x, "y": y, "wires": [sortie]}

def http(i, z, nom, url, x, y, sortie):
    return {"id": i, "type": "http request", "z": z, "name": nom, "method": "POST", "ret": "obj",
            "paytoqs": "ignore", "url": url, "tls": "", "persist": False, "proxy": "",
            "insecureHTTPParser": False, "authType": "", "senderr": False, "headers": [],
            "x": x, "y": y, "wires": [sortie]}

def inject(i, z, nom, payload, repeat, x, y, sortie):
    return {"id": i, "type": "inject", "z": z, "name": nom, "props": [{"p": "payload"}],
            "repeat": repeat, "crontab": "", "once": False, "onceDelay": 0.1, "topic": "",
            "payload": payload, "payloadType": "json", "x": x, "y": y, "wires": [sortie]}

T1, T2 = "f1000000000000a1", "f2000000000000a2"
flux = [
    {"id": T1, "type": "tab", "label": "Réentraîner d'un clic", "disabled": False, "info": ""},
    inject("f1a", T1, "Lancer le réentraînement", "{}", "", 160, 100, ["f1b"]),
    http("f1b", T1, "Prefect : créer une exécution",
         f"http://127.0.0.1:4200/api/deployments/{ID}/create_flow_run", 400, 100, ["f1c"]),
    change("f1c", T1, "Résumé",
           "'Exécution ' & payload.name & ' créée, état : ' & payload.state.name", "jsonata",
           610, 100, ["f1d"]),
    debug("f1d", T1, "Réponse de Prefect", 800, 100),

    {"id": T2, "type": "tab", "label": "Surveiller le modèle", "disabled": False, "info": ""},
    inject("f2a", T2, "Toutes les 10 s", CORPS, "10", 140, 100, ["f2b"]),
    http("f2b", T2, "Modèle : /invocations", "http://127.0.0.1:8101/invocations", 340, 100, ["f2c"]),
    {"id": "f2c", "type": "switch", "z": T2, "name": "Fraude prédite ?",
     "property": "payload.predictions[0]", "propertyType": "msg",
     # regle 2 = "== 0" et surtout PAS "otherwise" : sinon une panne passe pour un cas normal
     "rules": [{"t": "eq", "v": "1", "vt": "num"}, {"t": "eq", "v": "0", "vt": "num"}],
     "checkall": "true", "repair": False, "outputs": 2, "x": 550, "y": 100,
     "wires": [["f2d"], ["f2f"]]},
    change("f2d", T2, "Message d'alerte", "Transaction suspecte : 8500 MAD la nuit", "str",
           760, 80, ["f2e"]),
    debug("f2e", T2, "Alerte fraude", 960, 80),
    debug("f2f", T2, "Transaction normale", 780, 140),
    {"id": "f2g", "type": "catch", "z": T2, "name": "Erreur d'appel", "scope": ["f2b"],
     "uncaught": False, "x": 150, "y": 240, "wires": [["f2h"]]},
    change("f2h", T2, "Horodater l'incident",
           "$now() & ' ALERTE service du modele indisponible : ' & error.message", "jsonata",
           370, 240, ["f2i", "f2j"]),
    debug("f2i", T2, "Alerte service", 600, 220),
    {"id": "f2j", "type": "file", "z": T2, "name": "reports/alertes.log", "filename": JOURNAL,
     "filenameType": "str", "appendNewline": True, "createDir": True, "overwriteFile": "false",
     "encoding": "none", "x": 610, "y": 270, "wires": [[]]},
]
os.makedirs('TP07/nodered', exist_ok=True)
with open('TP07/nodered/flows.json', 'w', encoding='utf-8') as f:
    json.dump(flux, f, indent=2, ensure_ascii=False)
print('TP07/nodered/flows.json ecrit')
print('  deploiement Prefect :', ID)
print('  journal des pannes  :', JOURNAL)
