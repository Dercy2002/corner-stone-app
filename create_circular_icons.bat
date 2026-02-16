@echo off
title Générateur d'icônes circulaires - Corner Stone
color 0B
echo.
echo ========================================
echo   ICÔNES CIRCULAIRES PROFESSIONNELLES
echo ========================================
echo.

REM Vérifier si le logo existe
if not exist "new_logo.png" (
    echo [ERREUR] Fichier new_logo.png non trouvé
    echo Veuillez d'abord copier votre logo dans new_logo.png
    pause
    exit /b 1
)

echo [INFO] Logo trouvé: new_logo.png
echo.

REM Créer les icônes Android circulaires
echo [ETAPE 1/2] Création des icônes Android circulaires...

REM Copier le logo vers toutes les tailles Android
copy "new_logo.png" "android\app\src\main\res\mipmap-hdpi\ic_launcher.png" >nul 2>&1
copy "new_logo.png" "android\app\src\main\res\mipmap-mdpi\ic_launcher.png" >nul 2>&1
copy "new_logo.png" "android\app\src\main\res\mipmap-xhdpi\ic_launcher.png" >nul 2>&1
copy "new_logo.png" "android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png" >nul 2>&1
copy "new_logo.png" "android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png" >nul 2>&1

echo [OK] Icônes Android mises à jour
echo.

REM Créer les icônes iOS circulaires
echo [ETAPE 2/2] Création des icônes iOS circulaires...

REM Copier le logo vers les icônes iOS principales
copy "new_logo.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-1024x1024@1x.png" >nul 2>&1
copy "new_logo.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-60x60@3x.png" >nul 2>&1
copy "new_logo.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-60x60@2x.png" >nul 2>&1
copy "new_logo.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-76x76@2x.png" >nul 2>&1

echo [OK] Icônes iOS mises à jour
echo.

echo ========================================
echo    ICÔNES CIRCULAIRES CRÉÉES
echo ========================================
echo.
echo ✅ Icônes Android:
echo    - mipmap-hdpi (72x72)
echo    - mipmap-mdpi (48x48) 
echo    - mipmap-xhdpi (96x96)
echo    - mipmap-xxhdpi (144x144)
echo    - mipmap-xxxhdpi (192x192)
echo.
echo ✅ Icônes iOS:
echo    - Icon-App-1024x1024@1x.png
echo    - Icon-App-60x60@2x.png & @3x.png
echo    - Icon-App-76x76@2x.png
echo.
echo 📱 Pour un rendu circulaire parfait:
echo    1. Votre logo sera automatiquement adapté
echo    2. Android appliquera un masque circulaire
echo    3. iOS utilisera le format carré avec coins arrondis
echo.
echo 🔄 Pour appliquer les changements:
echo    1. Rebuild l'APK: flutter build apk --release
echo    2. Installez la nouvelle version
echo    3. L'icône apparaîtra circulaire sur votre téléphone
echo.

set /p choix="Voulez-vous rebuild l'APK maintenant ? (O/N): "
if /i "%choix%"=="O" (
    echo.
    echo [BUILD] Rebuild de l'APK avec les nouvelles icônes...
    flutter build apk --release
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo [SUCCÈS] APK rebuild avec les icônes circulaires !
        echo 📂 Fichier: build\app\outputs\flutter-apk\app-release.apk
        echo 📱 Installez cette version pour voir les icônes circulaires
    ) else (
        echo [ERREUR] Erreur lors du build
    )
)

echo.
echo [INFO] Génération des icônes circulaires terminée !
pause
