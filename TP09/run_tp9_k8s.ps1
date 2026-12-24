# TP9 - Partie B : Kubernetes avec kind (etapes 11 a 20)
# Prerequis : partie A faite (image fraude-api:1.0) ; kubectl et kind installes :
#   winget install Kubernetes.kubectl Kubernetes.kind     (puis rouvrir PowerShell)
function Pause-Etape($t) { Read-Host "`n--- $t terminee. Entree pour continuer" | Out-Null }
function Titre($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }
function Changer($avant, $apres) {                   # remplace du texte dans api/main.py
    (Get-Content api/main.py) -replace [regex]::Escape($avant), $apres | Set-Content -Encoding ascii api/main.py
}
function Client($secondes) {                         # client de test dans une NOUVELLE fenetre
    Start-Process powershell -ArgumentList '-ExecutionPolicy', 'Bypass', '-NoExit', '-Command',
      "kubectl delete pod client --ignore-not-found; kubectl run client --rm -i --restart=Never --image=fraude-api:1.0 -- python api/client.py $secondes"
}
kubectl version --client
kind version
Set-Location "$PSScriptRoot\fraude-api"

Titre 'Etape 11 : cluster kind et chargement de l image'
kind create cluster --name tp-mlops
kubectl get nodes
kind load docker-image fraude-api:1.0 --name tp-mlops
Pause-Etape 'Etape 11'

Titre 'Etapes 12-13 : Deployment + Service'
kubectl apply -f k8s/
kubectl rollout status deployment/fraude-api
kubectl get deployments,services,pods
$pod = (kubectl get pods -l app=fraude-api -o jsonpath='{.items[0].metadata.name}')
kubectl describe pod $pod | Select-Object -Last 12
kubectl logs $pod
Pause-Etape 'Etape 13'

Titre 'Etape 14 : appeler le service (port-forward dans une nouvelle fenetre)'
$pf = Start-Process kubectl -ArgumentList 'port-forward', 'service/fraude-api', '8080:80' -PassThru
Start-Sleep 4
python api/tester.py 8080                            # 0.8899 dans Kubernetes
Stop-Process -Id $pf.Id
Pause-Etape 'Etape 14'

Titre 'Etape 15 : repartition des requetes'
kubectl delete pod client --ignore-not-found
kubectl run client --rm -i --restart=Never --image=fraude-api:1.0 -- python api/client.py 10
Pause-Etape 'Etape 15'

Titre 'Etape 16 : passer a 4 pods'
kubectl scale deployment fraude-api --replicas=4
kubectl get pods
Start-Sleep 15
kubectl get pods
kubectl run client --rm -i --restart=Never --image=fraude-api:1.0 -- python api/client.py 6
Pause-Etape 'Etape 16'

Titre 'Etape 17 : auto-reparation'
$pod = (kubectl get pods -l app=fraude-api -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod $pod
kubectl get pods
Start-Sleep 12
kubectl get pods                                     # un pod tout neuf (colonne AGE)
kubectl scale deployment fraude-api --replicas=2
Pause-Etape 'Etape 17'

Titre 'Etape 18 : mise a jour 2.0 sans coupure (le client tourne dans une autre fenetre)'
Changer 'VERSION = "1.0"' 'VERSION = "2.0"'
docker build -t fraude-api:2.0 .
kind load docker-image fraude-api:2.0 --name tp-mlops
Client 40
Start-Sleep 8
kubectl set image deployment/fraude-api api=fraude-api:2.0
kubectl rollout status deployment/fraude-api
kubectl rollout history deployment/fraude-api
Pause-Etape 'Etape 18 (attendez la fin du client dans l autre fenetre)'

Titre 'Etape 19 : version 2.1 en panne puis retour arriere'
Changer 'VERSION = "2.0"' 'VERSION = "2.1"'
Changer 'model.pkl' 'modele.pkl'
docker build -t fraude-api:2.1 .
kind load docker-image fraude-api:2.1 --name tp-mlops
Client 50
Start-Sleep 8
kubectl set image deployment/fraude-api api=fraude-api:2.1
kubectl rollout status deployment/fraude-api --timeout=40s
kubectl get pods
$casse = kubectl get pods --no-headers | Select-String 'CrashLoopBackOff|Error|0/1' | Select-Object -First 1
if ($casse) { kubectl logs (($casse.ToString() -split '\s+')[0]) | Select-Object -Last 4 }
kubectl rollout undo deployment/fraude-api
kubectl rollout status deployment/fraude-api
kubectl get pods
kubectl rollout history deployment/fraude-api
Copy-Item api/main.py.orig api/main.py -Force        # on remet VERSION 1.0 et models/model.pkl
Pause-Etape 'Etape 19'

Titre 'Etape 20 : nettoyage'
kubectl delete -f k8s/
kind delete cluster --name tp-mlops
docker rmi fraude-api:2.0 fraude-api:2.1
Remove-Item fraude-api-1.0.tar -ErrorAction SilentlyContinue
Remove-Item api/main.py.orig
Set-Location (Split-Path $PSScriptRoot)
Write-Host 'TP9 termine. On garde l image fraude-api:1.0 et le dossier fraude-api.'
