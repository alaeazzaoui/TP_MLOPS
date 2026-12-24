# TP8 - Synthese : le meme dossier (Mme Benali), cinq outils

| Outil                    | P(fraude) | Deux causes principales          | Forme de l'explication | Exacte ?  | Code      |
|--------------------------|-----------|----------------------------------|------------------------|-----------|-----------|
| Foret + SHAP (Python)    | 0,890     | nuit +0,37 ; montant +0,36       | probabilite            | exacte    | Python    |
| Foret + LIME (Python)    | 0,890     | montant +0,45 ; nuit +0,21       | regles locales         | approchee | Python    |
| EBM (InterpretML)        | 0,984     | montant +5,69 ; nuit +4,37       | log-cote               | exacte    | Python    |
| Orange, Explain          | 0,91      | montant +0,38 ; nuit +0,36       | probabilite (SHAP)     | approchee | sans code |
| H2O XGBoost              | 0,975     | nuit +3,38 ; montant +3,02       | log-cote               | exacte    | Python    |

Lecture : tous les outils designent les memes deux causes (le montant et le paiement de nuit).
Les ecarts viennent des modeles (foret, EBM, XGBoost) et de l'echelle (probabilite ou log-cote).

Phrase pour Mme Benali (exemple) : "Votre paiement de 1 800 MAD a ete bloque surtout parce qu'il
a ete fait la nuit et que son montant est eleve par rapport a vos habitudes."
Contrefactuel actionnable : "Le meme paiement fait de jour aurait ete accepte (risque 10 % au lieu de 89 %)."
(Pas "ayez 92 mois d'anciennete" : la cliente ne peut pas agir dessus.)
