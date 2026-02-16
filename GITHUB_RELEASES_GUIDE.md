# Guide GitHub Releases pour Corner Stone Choir

## 📱 Étape 1 : Création du Repository

1. Allez sur https://github.com
2. Cliquez sur "New repository"
3. Nom : `corner-stone-choir`
4. Description : `Application chorale Corner Stone avec paroles, audio et photos`
5. Public : ✅
6. Cliquez sur "Create repository"

## 📱 Étape 2 : Upload du code

1. Clonez le repository :
   ```bash
   git clone https://github.com/votre-username/corner-stone-choir.git
   cd corner-stone-choir
   ```

2. Copiez votre code dans ce dossier

3. Commit et push :
   ```bash
   git add .
   git commit -m "Initial commit - Corner Stone Choir App"
   git push origin main
   ```

## 📱 Étape 3 : Création de la Release

1. Allez sur votre repository
2. Cliquez sur "Releases" (à droite)
3. Cliquez sur "Create a new release"
4. Remplissez :
   - Tag version : `v1.0.0`
   - Release title : `Corner Stone Choir v1.0.0`
   - Description : `Première version officielle de l'application Corner Stone Choir`
5. Cliquez sur "Choose a file" et sélectionnez votre APK
6. Cliquez sur "Publish release"

## 📱 Étape 4 : Partage

Votre APK sera disponible à :
```
https://github.com/votre-username/corner-stone-choir/releases/download/v1.0.0/app-release.apk
```

## 📱 QR Code Automatique

GitHub génère automatiquement un QR Code pour chaque release !

## 📱 Avantages GitHub Releases

✅ **Gratuit et illimité**
✅ **Lien direct permanent**
✅ **Statistiques de téléchargement**
✅ **Gestion des versions**
✅ **QR Code automatique**
✅ **Interface professionnelle**
✅ **Notifications de mises à jour**
✅ **Compatible tous appareils**

## 📱 Script Automatique

Utilisez `deploy_github.bat` pour automatiser tout !

```bash
deploy_github.bat
```

Le script va :
1. Build l'APK
2. Commit sur GitHub
3. Créer le dossier de release
4. Vous donner les instructions finales
