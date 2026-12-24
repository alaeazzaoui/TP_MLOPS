# TP6 - Etape 1 : plateforme H2O (terminal 1, laisser ouvert). Exige Java 17 (ou 11).
Set-Location (Split-Path $PSScriptRoot)      # racine du projet : data, models, reports sont partages
.venv\Scripts\Activate.ps1
java -version
$JAR = python -c "import h2o, os; print(os.path.join(os.path.dirname(h2o.__file__), 'backend', 'bin', 'h2o.jar'))"
java -jar $JAR -port 54321
# Si Java 21 : installez Java 17 (winget install EclipseAdoptium.Temurin.17.JDK)
# En depannage seulement : java -jar $JAR -port 54321 -allow_unsupported_java
