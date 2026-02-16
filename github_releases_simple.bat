@echo off
title GitHub Releases - Corner Stone Choir
color 0A
echo.
echo ========================================
echo    GITHUB RELEASES - DÉPLOIEMENT
echo ========================================
echo.

echo [INFO] Préparation pour GitHub Releases...
echo.

REM Vérifier si l'APK existe
if not exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo [ERREUR] APK non trouvé
    echo Build en cours...
    flutter build apk --release
    if %ERRORLEVEL% NEQ 0 (
        echo [ERREUR] Erreur lors du build
        pause
        exit /b 1
    )
)

echo [OK] APK trouvé: app-release.apk
echo.

REM Créer le dossier de release
mkdir github_release 2>nul

REM Copier l'APK avec un nom clair
copy "build\app\outputs\flutter-apk\app-release.apk" "github_release\CornerStoneChoir-v1.0.0.apk"

echo.
echo ========================================
echo    INSTRUCTIONS GITHUB RELEASES
echo ========================================
echo.
echo 1. Allez sur: https://github.com
echo 2. Connectez-vous ou créez un compte
echo 3. Cliquez sur "New repository"
echo 4. Nom: corner-stone-choir
echo 5. Description: Application chorale Corner Stone
echo 6. Public: ✓
echo 7. Cliquez sur "Create repository"
echo.
echo 8. Dans votre repository, cliquez sur "Releases"
echo 9. Cliquez sur "Create a new release"
echo 10. Remplissez:
echo     - Tag version: v1.0.0
echo     - Release title: Corner Stone Choir v1.0.0
echo     - Description: Première version officielle
echo 11. Cliquez sur "Choose a file"
echo 12. Sélectionnez: CornerStoneChoir-v1.0.0.apk
echo 13. Cliquez sur "Publish release"
echo.
echo ========================================
echo    LIENS DE TÉLÉCHARGEMENT
echo ========================================
echo.
echo Une fois publié, votre APK sera disponible à:
echo.
echo https://github.com/VOTRE-USERNAME/corner-stone-choir/releases/download/v1.0.0/CornerStoneChoir-v1.0.0.apk
echo.
echo Et vous aurez un QR Code automatique !
echo.
echo ========================================
echo    FICHIERS PRÉPARÉS
echo ========================================
echo.
echo 📂 Dossier: github_release\
echo 📱 APK: CornerStoneChoir-v1.0.0.apk
echo 📊 Taille: 
dir "github_release\CornerStoneChoir-v1.0.0.apk" | findstr "CornerStoneChoir"
echo.

REM Ouvrir le dossier
set /p choix="Voulez-vous ouvrir le dossier github_release ? (O/N): "
if /i "%choix%"=="O" (
    explorer github_release
)

REM Ouvrir GitHub
set /p choix="Voulez-vous ouvrir GitHub pour créer le repository ? (O/N): "
if /i "%choix%"=="O" (
    start https://github.com
)

echo.
echo [INFO] Préparation GitHub Releases terminée !
echo.
echo 📱 Prochaines étapes:
echo 1. Créez votre repository GitHub
echo 2. Uploadez l'APK dans une Release
echo 3. Partagez le lien de téléchargement
echo 4. Scannez le QR Code pour tester
echo.
pause
