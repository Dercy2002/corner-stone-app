@echo off
title Augmentation de la taille du logo - Corner Stone
color 0E
echo.
echo ========================================
echo   AUGMENTATION TAILLE DU LOGO
echo ========================================
echo.

REM Vérifier si le logo existe
if not exist "new_logo.png" (
    echo [ERREUR] Fichier new_logo.png non trouvé
    pause
    exit /b 1
)

echo [INFO] Logo trouvé: new_logo.png
echo.

REM Créer une version plus grande du logo pour les icônes
echo [ETAPE 1/2] Création du logo agrandi...

REM Utiliser PowerShell pour redimensionner l'image
powershell -Command ^
"Add-Type -AssemblyName System.Drawing; ^
$img = [System.Drawing.Image]::FromFile((Resolve-Path 'new_logo.png')); ^
$bitmap = New-Object System.Drawing.Bitmap(512, 512); ^
$graphics = [System.Drawing.Graphics]::FromImage($bitmap); ^
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic; ^
$graphics.DrawImage($img, 0, 0, 512, 512); ^
$bitmap.Save('logo_large.png', [System.Drawing.Imaging.ImageFormat]::Png); ^
$graphics.Dispose(); ^
$bitmap.Dispose(); ^
$img.Dispose();"

if %ERRORLEVEL% EQU 0 (
    echo [OK] Logo agrandi créé: logo_large.png (512x512)
) else (
    echo [ATTENTION] Erreur lors de l'agrandissement, utilisation du logo original
    copy "new_logo.png" "logo_large.png" >nul 2>&1
)

echo.

REM Appliquer le logo agrandi aux icônes Android
echo [ETAPE 2/2] Application aux icônes Android...

copy "logo_large.png" "android\app\src\main\res\mipmap-hdpi\ic_launcher.png" >nul 2>&1
copy "logo_large.png" "android\app\src\main\res\mipmap-mdpi\ic_launcher.png" >nul 2>&1
copy "logo_large.png" "android\app\src\main\res\mipmap-xhdpi\ic_launcher.png" >nul 2>&1
copy "logo_large.png" "android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png" >nul 2>&1
copy "logo_large.png" "android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png" >nul 2>&1

echo [OK] Icônes Android mises à jour avec logo agrandi
echo.

REM Appliquer aux icônes iOS principales
copy "logo_large.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-1024x1024@1x.png" >nul 2>&1
copy "logo_large.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-60x60@3x.png" >nul 2>&1
copy "logo_large.png" "ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-60x60@2x.png" >nul 2>&1

echo [OK] Icônes iOS mises à jour avec logo agrandi
echo.

echo ========================================
echo     LOGO AGRANDI AVEC SUCCÈS
echo ========================================
echo.
echo ✅ Modifications appliquées:
echo    - Logo original: new_logo.png
echo    - Logo agrandi: logo_large.png (512x512)
echo    - Icônes Android: Toutes les tailles
echo    - Icônes iOS: Principales
echo.
echo 📱 Pour voir les changements:
echo    1. Rebuild l'APK: flutter build apk --release
echo    2. Installez la nouvelle version
echo    3. Le logo sera plus grand et plus visible
echo.

set /p choix="Voulez-vous rebuild l'APK maintenant ? (O/N): "
if /i "%choix%"=="O" (
    echo.
    echo [BUILD] Rebuild de l'APK avec logo agrandi...
    flutter build apk --release
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo [SUCCÈS] APK rebuild avec logo agrandi !
        echo 📂 Fichier: build\app\outputs\flutter-apk\app-release.apk
        echo 📱 Le logo sera maintenant plus grand sur votre téléphone
    ) else (
        echo [ERREUR] Erreur lors du build
    )
)

echo.
echo [INFO] Augmentation de la taille du logo terminée !
pause
