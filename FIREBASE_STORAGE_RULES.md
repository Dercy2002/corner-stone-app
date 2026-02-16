# Règles Firebase Storage pour l'application Choral

## security rules pour firebase-storage.rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Images des chansons
    match /song_images/{imageId} {
      allow read: if true;  // Tout le monde peut voir les images
      allow write: if request.auth != null;  // Seuls les users connectés peuvent uploader
    }
    
    // Fichiers audio des chansons  
    match /song_audio/{audioId} {
      allow read: if true;  // Tout le monde peut écouter
      allow write: if request.auth != null;  // Seuls les users connectés peuvent uploader
    }
    
    // Taille maximale des fichiers
    match /song_images/{imageId} {
      allow write: if request.resource.size < 5 * 1024 * 1024;  // 5MB max pour images
    }
    
    match /song_audio/{audioId} {
      allow write: if request.resource.size < 20 * 1024 * 1024;  // 20MB max pour audio
    }
  }
}
```

## Configuration recommandée

### Types de fichiers supportés
- **Images** : JPG, PNG, WebP (max 5MB)
- **Audio** : MP3, WAV, M4A (max 20MB)
- **Compression** : Auto-optimisée par Firebase

### Structure des dossiers
```
firebase.storage.app/
├── song_images/
│   ├── song_1640995200000.jpg
│   ├── song_1640995300000.png
│   └── ...
└── song_audio/
    ├── audio_1640995200000.mp3
    ├── audio_1640995300000.wav
    └── ...
```

### Bonnes pratiques
1. **Noms de fichiers uniques** : Utiliser timestamp
2. **Compression** : Firebase compresse automatiquement
3. **Cache** : Headers de cache optimisés
4. **CDN** : Distribution mondiale automatique
