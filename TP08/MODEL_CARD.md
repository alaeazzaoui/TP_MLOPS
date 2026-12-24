# Fiche modele - detection-fraude (foret du TP 3)
## Usage prevu
Signaler une transaction pour verification humaine. Le client recoit une raison et un contrefactuel.
## Usages exclus
Blocage definitif sans revue humaine (loi 09-08, art. 11). Octroi de credit.
## Donnees
transactions.csv, 5 000 lignes, 11,4 % de fraudes, version DVC du TP 4 (tag v1, md5 cf9f6f86... sous Windows).
## Performances (test, 1 250 transactions)
F1 0.8636 - precision 0.8769 - rappel 0.8507.
## Explicabilite
SHAP (TreeExplainer) par decision ; graphiques globaux journalises dans MLflow.
Variables les plus influentes : montant, puis anciennete, nuit, freq_24h.
## Equite (groupe A/B fictif du TP)
Fausses alertes : A 1,08 % ; B 2,13 %. Variable proxy identifiee : anciennete.
## Alternatives interpretables mesurees
Logistique + log(montant) : F1 0.8593. EBM : F1 0.8538.
## Limites connues
- Donnees synthetiques (5 000 lignes generees au TP 1) : performances a revalider sur des donnees reelles.
- Seulement 4 variables : pas de lieu, de commercant, ni d'historique du client.
- Le modele n'est pas monotone : sans contrainte, le risque peut remonter avec l'anciennete (voir monotonie.png).
- Les clients recents (anciennete faible) recoivent plus de fausses alertes : l'anciennete agit comme proxy
  d'un groupe (B a deux fois plus de fausses alertes que A).
- Seuil de decision fixe a 0,5, non optimise pour le cout metier (defi 2 du TP 2 : seuil 0,06).
- Sensible a la derive : un changement d'echelle des montants (donnees v2 du TP 4) fait passer
  Mme Benali de 0,89 a 0,67 si le modele est reentraine sans controle.
- Les explications LIME sont instables sur anciennete et freq_24h : ne communiquer que SHAP ou les
  contributions stables (montant, nuit).
## Revue
Auteurs : ... - revue prevue dans 6 mois.
