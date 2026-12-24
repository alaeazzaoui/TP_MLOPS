# TP5 - Parties a la souris : Orange (etapes 4-6) et KNIME (etapes 7-10)

Ces parties ne peuvent pas etre scriptees : suivez cette check-list, l'enonce PDF a les captures.

## Installer Orange (une fois)
```powershell
python -m venv $HOME\orange-env
& $HOME\orange-env\Scripts\pip install orange3 PyQt5 PyQtWebEngine
& $HOME\orange-env\Scripts\python -m Orange.canvas
```
(ou l'installateur Windows de orangedatamining.com). Raccourci : `.\TP05\orange.ps1`.

## Orange - check-list
1. New -> widget **File** -> `tp-mlops\data\transactions.csv` -> ligne `fraude` : Role = **target**,
   Type = **categorical** -> Apply.  (Oubli = regression : MSE/RMSE au lieu de F1.)
2. **Data Sampler** : 75 %, Replicable, Stratify -> Sample Data (3750 | 1250).
3. **Test and Score** : lien Data Sample -> Data, 2e lien Remaining Data -> **Test Data**.
4. Modeles : Logistic Regression, kNN, Tree, Random Forest (**Replicable training** coche), Gradient Boosting
   -> tous relies a Test and Score.
5. Test and Score : **Test on test data**, target = **1**. Capture n°1. (F1 attendus : 0.781 / 0.478 / 0.756 / 0.813 / 0.837)
6. **Preprocess** (Normalize Features, standardize) -> entree Preprocessor du kNN ; Random Forest 10 -> **100** arbres.
   Capture n°2 (kNN 0.780, RF 0.833).
7. **Confusion Matrix** (Gradient Boosting) : capture n°3 (attendu 1093 / 15 / 29 / 113). ROC Analysis, target 1.
8. Data Sampler -> Gradient Boosting (Data Sample) -> **Save Model** -> `tp-mlops\models\fraude-gb.pkcls`.
9. File > Save As -> `tp-mlops\workflows\fraude-tp5.ows` (dossier deja cree).

## KNIME - check-list (KNIME 5.x, Modern UI)
| Noeud | Reglage |
|---|---|
| 1 CSV Reader | `tp-mlops\data\transactions.csv` |
| 2 Number to String | seulement `fraude` (cible nominale obligatoire) |
| 3 Table Partitioner | relatif 75 %, Stratified sur fraude, seed 42 (3750 / 1250) |
| 4-5 Logistic Regression Learner / Predictor | target fraude ; predictor : modele (carre) + sortie basse (triangle) |
| 7-8 Random Forest Learner / Predictor | 100 modeles, static random seed ; Append individual class confidences |
| 10-11 Gradient Boosted Trees Learner / Predictor | defaut |
| 6, 9, 12 Scorer | First = fraude, Second = Prediction (fraude) ; F1 = F-measure de la **classe 1** |
| 13 AutoML (KNIME Hub, Examples > 00_Components > Automation) | cible fraude, classe 1, F-measure ; decocher Keras et H2O AutoML |
| 14 Workflow Writer | `tp-mlops\models\knime-automl` |

Shift+F7 = tout executer. Export : Space Explorer -> clic droit tp5-fraude -> Export -> `tp-mlops\workflows\tp5-fraude.knwf`.
Captures : les trois Scorers + la vue du composant AutoML.

Points de controle : matrice totale 1250, 142 fraudes reelles, F1 entre 0.75 et 0.85.
Puis completer `reports\comparatif.md`.
