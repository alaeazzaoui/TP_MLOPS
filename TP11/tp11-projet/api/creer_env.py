"""TP11 - Etape 2 : cree api/.env (jamais commite) : cle de l'application et pages web autorisees."""
open('.env', 'w', newline='\n').write('API_KEY=cle-app-mobile-tp11\n'
                                      'ORIGINES_WEB=http://localhost:8081,http://localhost:8082\n')
print(open('.env').read())
