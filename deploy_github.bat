@echo off
title Déploiement sur GitHub - Corner Stone Choir
color 0A
echo.
echo ========================================
echo   DÉPLOIEMENT GITHUB GRATUIT
echo ========================================
echo.

REM Vérifier si Git est installé
where git >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Git n'est pas installé
    echo Veuillez installer Git depuis https://git-scm.com
    pause
    exit /b 1
)

echo [INFO] Git trouvé
echo.

REM Vérifier si l'APK existe
if not exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo [ERREUR] APK non trouvé
    echo Veuillez d'abord build l'APK: flutter build apk --release
    pause
    exit /b 1
)

echo [INFO] APK trouvé: app-release.apk
echo.

REM Demander les informations GitHub
set /p username="Entrez votre nom d'utilisateur GitHub: "
set /p reponame="Entrez le nom du repository: "
set /p version="Entrez le numéro de version (ex: 1.0.0): "
set /p notes="Entrez les notes de version: "

echo.
echo [ETAPE 1/4] Initialisation Git...
git init
git add .
git commit -m "Version %version% - %notes%"

echo.
echo [ETAPE 2/4] Configuration du remote...
git remote add origin https://github.com/%username%/%reponame%.git
git branch -M main

echo.
echo [ETAPE 3/4] Push vers GitHub...
git push -u origin main

echo.
echo [ETAPE 4/4] Création de la Release...
REM Créer un dossier pour la release
mkdir release 2>nul
copy "build\app\outputs\flutter-apk\app-release.apk" "release\CornerStoneChoir-v%version%.apk"

echo.
echo [SUCCÈS] Déploiement terminé !
echo.
echo 🔗 Lien de votre repository:
echo    https://github.com/%username%/%reponame%
echo.
echo 📱 Pour créer une Release:
echo    1. Allez sur: https://github.com/%username%/%reponame%/releases/new
echo    2. Uploadez: release\CornerStoneChoir-v%version%.apk
echo    3. Partagez le lien de téléchargement
echo.
echo 📱 APK prêt: release\CornerStoneChoir-v%version%.apk
echo.

set /p choix="Voulez-vous ouvrir le dossier release ? (O/N): "
if /i "%choix%"=="O" (
    explorer release
)

echo.
echo [INFO] Déploiement GitHub terminé !
pause
