# Guide d'Hébergement Gratuit pour Corner Stone Choral

## 🌐 Options d'Hébergement Gratuit

### 1. Firebase Hosting (Recommandé)
**Avantages :**
- ✅ Gratuit avec votre compte Firebase existant
- ✅ SSL automatique
- ✅ CDN mondial
- ✅ Intégré à votre projet
- ✅ Déploiement en 1 commande

**Étapes :**
```bash
# 1. Installer Firebase CLI
npm install -g firebase-tools

# 2. Se connecter à Firebase
firebase login

# 3. Initialiser Firebase Hosting
firebase init hosting

# 4. Construire l'app web
flutter build web

# 5. Déployer
firebase deploy
```

### 2. GitHub Pages
**Avantages :**
- ✅ Gratuit avec GitHub
- ✅ CI/CD automatique
- ✅ Personnalisation domaine

**Étapes :**
```bash
# 1. Construire l'app
flutter build web

# 2. Copier dans docs/
cp -r build/web docs

# 3. Activer GitHub Pages dans les settings du repo
```

### 3. Netlify
**Avantages :**
- ✅ Gratuit pour projets personnels
- ✅ CI/CD intégré
- ✅ Formulaires gratuits
- ✅ Edge functions

**Étapes :**
```bash
# 1. Créer compte Netlify
# 2. Connecter repo GitHub
# 3. Configuration build:
#    Build command: flutter build web
#    Publish directory: build/web
```

### 4. Vercel
**Avantages :**
- ✅ Excellent pour Flutter
- ✅ Preview deployments
- ✅ Analytics gratuit

**Étapes :**
```bash
# 1. Créer compte Vercel
# 2. Importer projet GitHub
# 3. Configuration automatique
```

## 🚀 Déploiement Rapide avec Firebase

### Installation
```bash
# Installer Node.js si pas déjà fait
# Puis :
npm install -g firebase-tools
```

### Configuration
```bash
# Dans le dossier du projet
firebase login
firebase init hosting
```

**Réponses aux questions :**
- ? Are you ready to proceed? **Yes**
- ? Which Firebase project do you want to associate? **choral-app-4fb41**
- ? What do you want to use as your public directory? **build/web**
- ? Configure as a single-page app? **Yes**
- ? Set up automatic builds? **No**

### Fichier firebase.json
```json
{
  "hosting": {
    "public": "build/web",
    "ignore": [
      "firebase.json",
      "**/.*",
      "**/node_modules/**"
    ],
    "rewrites": [
      {
        "source": "**",
        "destination": "/index.html"
      }
    ]
  }
}
```

### Déploiement
```bash
# Construire et déployer
flutter build web
firebase deploy
```

**URL obtenue :** `https://choral-app-4fb41.web.app`

## 📱 Configuration Web Spécifique

### 1. Activer le support web
```bash
flutter config --enable-web
flutter create . --platforms=web
```

### 2. Configuration CORS pour Firebase
Ajouter dans `web/index.html` :
```html
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Corner Stone Choral</title>
</head>
```

### 3. Variables d'environnement
Créer `web/index.html` avec configuration Firebase :
```html
<script src="https://www.gstatic.com/firebasejs/9.0.0/firebase-app.js"></script>
<script>
  const firebaseConfig = {
    apiKey: "AIzaSyABI8O5nOA9F1fpxxNZMShk8MdntCpAEOs",
    authDomain: "choral-app-4fb41.firebaseapp.com",
    projectId: "choral-app-4fb41",
    storageBucket: "choral-app-4fb41.firebasestorage.app",
    messagingSenderId: "51316506425",
    appId: "1:51316506425:web:2946e99c5c7c3dc052b2e8"
  };
  firebase.initializeApp(firebaseConfig);
</script>
```

## 🔧 Problèmes Communs

### 1. API Firestore non activée
**Solution :**
1. Aller sur [Console Firebase](https://console.firebase.google.com/)
2. Projet : choral-app-4fb41
3. Firestore Database → Créer une base de données
4. Mode test → Activer

### 2. CORS pour les requêtes web
**Solution :** Ajouter règles CORS dans Firebase Storage

### 3. Performance web
**Optimisations :**
```bash
# Build optimisé
flutter build web --web-renderer canvaskit --csp
```

## 📊 Monitoring

### Firebase Analytics
```dart
// Dans main.dart
import 'package:firebase_analytics/firebase_analytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Analytics
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
}
```

## 🎯 Recommandation

**Pour votre projet, utilisez Firebase Hosting car :**
- ✅ Déjà configuré avec Firebase
- ✅ Intégration parfaite
- ✅ Gratuit et illimité
- ✅ Déploiement en 1 commande
- ✅ URL personnalisée possible

## 🌍 URL Finales

- **Firebase Hosting** : `https://choral-app-4fb41.web.app`
- **GitHub Pages** : `https://votrenom.github.io/choral_app`
- **Netlify** : `https://choral-app.netlify.app`
- **Vercel** : `https://choral-app.vercel.app`
