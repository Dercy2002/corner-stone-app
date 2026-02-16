# Corner Stone Choral - Script de mise à jour automatique (PowerShell)
# Version 1.0

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   CORNER STONE CHORAL UPDATER" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si Flutter est installé
try {
    $flutterVersion = flutter --version 2>$null
    Write-Host "[INFO] Flutter trouvé:" -ForegroundColor Green
    Write-Host $flutterVersion.Split([Environment]::NewLine)[0] -ForegroundColor Gray
} catch {
    Write-Host "[ERREUR] Flutter n'est pas installé ou n'est pas dans le PATH" -ForegroundColor Red
    Write-Host "Veuillez installer Flutter depuis https://flutter.dev" -ForegroundColor Yellow
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

Write-Host ""

# Vérifier si le projet existe
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "[ERREUR] Fichier pubspec.yaml non trouvé" -ForegroundColor Red
    Write-Host "Veuillez exécuter ce script depuis le dossier du projet" -ForegroundColor Yellow
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

Write-Host "[INFO] Projet Corner Stone Choral détecté" -ForegroundColor Green
Write-Host ""

# Fonction pour exécuter une commande avec vérification
function Execute-Command {
    param(
        [string]$Command,
        [string]$Description,
        [string]$Step
    )
    
    Write-Host "[$Step] $Description..." -ForegroundColor Blue
    try {
        Invoke-Expression $Command
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] Terminé" -ForegroundColor Green
        } else {
            Write-Host "[ERREUR] Erreur lors de l'exécution" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "[ERREUR] Exception: $_" -ForegroundColor Red
        return $false
    }
    Write-Host ""
    return $true
}

# Étape 1: Nettoyage
if (-not (Execute-Command "flutter clean" "Nettoyage du build précédent" "1/4")) {
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# Étape 2: Dépendances
if (-not (Execute-Command "flutter pub get" "Mise à jour des dépendances" "2/4")) {
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# Étape 3: Build Web
if (-not (Execute-Command "flutter build web --release" "Build pour le web" "3/4")) {
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# Étape 4: Build APK
if (-not (Execute-Command "flutter build apk --release" "Build de l'APK" "4/4")) {
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# Déploiement Firebase (optionnel)
Write-Host "[ÉTAPE SUPPLÉMENTAIRE] Déploiement sur Firebase..." -ForegroundColor Blue
try {
    $npxVersion = npx --version 2>$null
    if ($npxVersion) {
        Write-Host "Déploiement en cours..." -ForegroundColor Yellow
        npx firebase deploy
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] Déploiement Firebase réussi" -ForegroundColor Green
        } else {
            Write-Host "[ATTENTION] Déploiement Firebase échoué, mais l'APK est prêt" -ForegroundColor Yellow
        }
    } else {
        Write-Host "[INFO] Firebase CLI non trouvé, passage du déploiement" -ForegroundColor Gray
    }
} catch {
    Write-Host "[INFO] Firebase CLI non disponible" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "       MISE À JOUR TERMINÉE" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Afficher les informations des fichiers
Write-Host "Fichiers générés :" -ForegroundColor Yellow
Write-Host "- Web: build\web\" -ForegroundColor Gray
Write-Host "- APK: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Gray
Write-Host ""

# Afficher la taille de l'APK
if (Test-Path "build\app\outputs\flutter-apk\app-release.apk") {
    $apkSize = (Get-Item "build\app\outputs\flutter-apk\app-release.apk").Length / 1MB
    Write-Host "Taille de l'APK : $([math]::Round($apkSize, 2)) MB" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "URL de l'application web : https://choral-app-4fb41.web.app" -ForegroundColor Green
Write-Host ""

# Instructions pour l'installation
Write-Host "Pour installer sur Android :" -ForegroundColor Yellow
Write-Host "1. Transférez app-release.apk sur votre téléphone" -ForegroundColor Gray
Write-Host "2. Activez 'Sources inconnues' dans les paramètres" -ForegroundColor Gray
Write-Host "3. Installez l'APK (Android proposera la mise à jour)" -ForegroundColor Gray
Write-Host ""

# Demander si l'utilisateur veut ouvrir le dossier
$choice = Read-Host "Voulez-vous ouvrir le dossier de l'APK ? (O/N)"
if ($choice -eq "O" -or $choice -eq "o") {
    Start-Process "explorer" "build\app\outputs\flutter-apk\"
}

Write-Host ""
Write-Host "[INFO] Mise à jour automatique terminée avec succès !" -ForegroundColor Green
Read-Host "Appuyez sur Entrée pour quitter"
