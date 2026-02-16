@echo off
title Génération QR Code - Corner Stone Choir
color 0B
echo.
echo ========================================
echo   GÉNÉRATION QR CODE GRATUIT
echo ========================================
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

REM Créer un dossier pour le QR Code
mkdir qr_code 2>nul

REM Copier l'APK avec un nom clair
copy "build\app\outputs\flutter-apk\app-release.apk" "qr_code\CornerStoneChoir.apk"

echo.
echo [INFO] Génération du lien de téléchargement...
echo.

REM Demander l'hébergeur
echo Choisissez votre hébergeur:
echo 1. Firebase Hosting (déjà configuré)
echo 2. Dropbox
echo 3. Google Drive
echo 4. GitHub Releases
echo.
set /p choix="Votre choix (1-4): "

if "%choix%"=="1" (
    echo.
    echo 🔗 Lien Firebase (déjà actif):
    echo    https://choral-app-4fb41.web.app
    echo.
    echo 📱 QR Code: https://api.qrserver.com/v1/create-qr-code/?size=300x300^&data=https://choral-app-4fb41.web.app
    start https://api.qrserver.com/v1/create-qr-code/?size=300x300^&data=https://choral-app-4fb41.web.app
)

if "%choix%"=="2" (
    echo.
    echo [INFO] Instructions Dropbox:
    echo 1. Uploadez CornerStoneChoir.apk sur Dropbox
    echo 2. Créez un lien de partage
    echo 3. Générez le QR Code depuis le lien
    echo.
    start https://www.dropbox.com/
    start https://qr-code-generator.com/
)

if "%choix%"=="3" (
    echo.
    echo [INFO] Instructions Google Drive:
    echo 1. Uploadez CornerStoneChoir.apk sur Google Drive
    echo 2. Partagez le lien (accès public)
    echo 3. Générez le QR Code depuis le lien
    echo.
    start https://drive.google.com/
    start https://qr-code-generator.com/
)

if "%choix%"=="4" (
    echo.
    echo [INFO] Instructions GitHub:
    echo 1. Exécutez: deploy_github.bat
    echo 2. Créez une Release sur GitHub
    echo 3. Copiez le lien de téléchargement
    echo 4. Générez le QR Code depuis le lien
    echo.
    start https://github.com/
    start https://qr-code-generator.com/
)

echo.
echo ✅ Fichiers préparés dans: qr_code\
echo 📱 APK: qr_code\CornerStoneChoir.apk
echo.

set /p choix="Voulez-vous ouvrir le dossier qr_code ? (O/N): "
if /i "%choix%"=="O" (
    explorer qr_code
)

echo.
echo [INFO] Génération QR Code terminée !
pause
