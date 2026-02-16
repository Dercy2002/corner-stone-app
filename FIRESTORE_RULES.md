# Règles Firestore pour l'application Choral

## Configuration des règles de sécurité

Dans Firebase Console > Firestore Database > Règles, ajoutez :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Les chansons sont lisibles par tout le monde
    match /songs/{songId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Seuls les utilisateurs authentifiés peuvent écrire
    match /{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Mode test (pour développement)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

## Mode production (recommandé)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Lecture publique des chansons
    match /songs/{songId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Accès admin seulement pour autres collections
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Instructions

1. Allez dans Firebase Console
2. Firestore Database > Règles
3. Remplacez le contenu par une des configurations ci-dessus
4. Publiez les modifications
