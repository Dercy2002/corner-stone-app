@echo off
title Corner Stone Choral - Mise à jour automatique
color 0A
echo.
echo ========================================
echo    CORNER STONE CHORAL UPDATER
echo ========================================
echo.

REM Vérifier si Flutter est installé
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Flutter n'est pas installé ou n'est pas dans le PATH
    echo Veuillez installer Flutter depuis https://flutter.dev
    pause
    exit /b 1
)

echo [INFO] Flutter trouvé: 
flutter --version | findstr "Flutter"
echo.

REM Vérifier si le projet existe
if not exist "pubspec.yaml" (
    echo [ERREUR] Fichier pubspec.yaml non trouvé
    echo Veuillez exécuter ce script depuis le dossier du projet
    pause
    exit /b 1
)
echo [INFO] Projet Corner Stone Choral détecté
echo.

REM Nettoyer le build précédent
echo [ETAPE 1/4] Nettoyage du build précédent...
flutter clean
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Erreur lors du nettoyage
    pause
    exit /b 1
)
echo [OK] Nettoyage terminé
echo.

REM Obtenir les dépendances
echo [ETAPE 2/4] Mise à jour des dépendances...
flutter pub get
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Erreur lors de l'installation des dépendances
    pause
    exit /b 1
)
echo [OK] Dépendances mises à jour
echo.

REM Build pour web
echo [ETAPE 3/4] Build pour le web...
flutter build web --release
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Erreur lors du build web
    pause
    exit /b 1
)
echo [OK] Build web terminé
echo.

REM Build APK
echo [ETAPE 4/4] Build de l'APK...
flutter build apk --release
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Erreur lors du build APK
    pause
    exit /b 1
)
echo [OK] Build APK terminé
echo.

REM Déploiement Firebase
echo [ETAPE SUPPLÉMENTAIRE] Déploiement sur Firebase...
where npx >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    npx firebase deploy
    if %ERRORLEVEL% EQU 0 (
        echo [OK] Déploiement Firebase réussi
    ) else (
        echo [ATTENTION] Déploiement Firebase échoué, mais l'APK est prêt
    )
) else (
    echo [INFO] Firebase CLI non trouvé, passage du déploiement
)

echo.
echo ========================================
echo         MISE À JOUR TERMINÉE
echo ========================================
echo.
echo Fichiers générés :
echo - Web: build\web\
echo - APK: build\app\outputs\flutter-apk\app-release.apk
echo.
echo Taille de l'APK :
dir "build\app\outputs\flutter-apk\app-release.apk" | findstr "app-release.apk"
echo.
echo URL de l'application web : https://choral-app-4fb41.web.app
echo.
echo Pour installer sur Android :
echo 1. Transférez app-release.apk sur votre téléphone
echo 2. Activez "Sources inconnues" dans les paramètres
echo 3. Installez l'APK (Android proposera la mise à jour)
echo.

REM Demander si l'utilisateur veut ouvrir le dossier
set /p choix="Voulez-vous ouvrir le dossier de l'APK ? (O/N): "
if /i "%choix%"=="O" (
    explorer "build\app\outputs\flutter-apk\"
)

echo.
echo [INFO] Mise à jour automatique terminée avec succès !
pause
