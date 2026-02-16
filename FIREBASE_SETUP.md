# Configuration Firebase pour l'Application Choral

## Fichiers de configuration créés

### Android
- `android/app/google-services.json` (déjà existant)
- `android/build.gradle.kts` (modifié pour inclure Google Services)
- `android/app/build.gradle.kts` (modifié pour appliquer le plugin Google Services)

### iOS
- `ios/Runner/GoogleService-Info.plist` (créé)
- `ios/Podfile` (créé avec les dépendances Firebase)
- `ios/Flutter/Debug.xcconfig` (modifié)
- `ios/Flutter/Release.xcconfig` (modifié)
- `ios/Runner/AppDelegate.swift` (modifié pour initialiser Firebase)

## Prochaines étapes

1. **Installer les dépendances iOS**:
   ```bash
   cd ios
   pod install
   cd ..
   ```

2. **Nettoyer et reconstruire**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

## Configuration du projet Firebase

- **Project ID**: choral-app-4fb41
- **Storage Bucket**: choral-app-4fb41.firebasestorage.app
- **Project Number**: 51316506425

## Services Firebase configurés

- Firebase Core
- Cloud Firestore
- Firebase Storage

## Notes importantes

- Assurez-vous que le bundle ID iOS correspond à celui configuré dans Firebase
- Le package name Android doit correspondre à celui dans Firebase
- Les fichiers de configuration doivent être ajoutés au version control (sauf les clés privées)
