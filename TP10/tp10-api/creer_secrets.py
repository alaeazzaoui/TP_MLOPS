"""TP10 - Etape 8 : cree une cle d'API forte dans .env et un certificat HTTPS local dans certs/."""
import os, secrets, subprocess, sys
if not os.path.exists('.env'):
    with open('.env', 'w') as f:
        f.write('API_KEY=' + secrets.token_urlsafe(32))
print(open('.env').read())
os.makedirs('certs', exist_ok=True)
subprocess.run([sys.executable, '-m', 'trustme', '-d', 'certs'], check=True)
