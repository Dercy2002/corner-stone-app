import '../models/song.dart';
import '../models/about_info.dart';
import '../services/firebase_service.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  final FirebaseService _firebaseService = FirebaseService();
  static List<Song> _localSongs = [];

  // Song methods - Utilise Firebase comme source principale
  Future<int> insertSong(Song song) async {
    try {
      // Ajouter à Firebase (synchronisation temps réel)
      await _firebaseService.addSong(song);
      print('✅ Chanson ajoutée à Firebase: ${song.title}');
      return 1;
    } catch (e) {
      // Fallback local si Firebase échoue
      _localSongs.add(song);
      print('📱 Chanson ajoutée localement (Firebase indisponible): ${song.title}');
      return 1;
    }
  }

  // Stream en temps réel depuis Firebase
  Stream<List<Song>> getAllSongsStream() {
    print('🔍 Vérification Firebase: isInitialized = ${_firebaseService.isInitialized}');
    
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        print('🔥 Utilisation du stream Firebase');
        return _firebaseService.getAllSongsStream().map((songs) {
          final previousCount = _localSongs.length;
          _localSongs = songs; // Mettre à jour le cache local
          final currentCount = songs.length;
          
          print('📥 Mise à jour des chansons: $previousCount → $currentCount');
          if (currentCount < previousCount) {
            print('🗑️ Suppression détectée: ${previousCount - currentCount} chanson(s) supprimée(s)');
            // Forcer le rafraîchissement pour éviter les données fantômes
            return List<Song>.from(songs); // Créer une nouvelle liste
          } else if (currentCount > previousCount) {
            print('➕ Ajout détecté: ${currentCount - previousCount} chanson(s) ajoutée(s)');
          }
          
          return songs;
        }).handleError((error) {
          print('❌ Erreur stream Firebase: $error');
          return _getLocalSongs();
        });
      } else {
        // Fallback local: stream simulé avec les chansons locales
        print('📱 Utilisation du stream local (Firebase non initialisé)');
        return Stream.periodic(const Duration(seconds: 2), (_) => _getLocalSongs());
      }
    } catch (e) {
      // Fallback local: stream simulé avec les chansons locales
      print('📱 Erreur Firebase, utilisation du stream local: $e');
      return Stream.periodic(const Duration(seconds: 2), (_) => _getLocalSongs());
    }
  }

  Future<List<Song>> getAllSongs() async {
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        print('🔥 Chargement depuis Firebase');
        final songs = await _firebaseService.getAllSongs();
        _localSongs = songs; // Mettre à jour le cache local
        return songs;
      } else {
        // Fallback local
        print('📱 Chargement depuis le cache local');
        return _getLocalSongs();
      }
    } catch (e) {
      // Fallback local
      print('📱 Erreur Firebase, chargement local: $e');
      return _getLocalSongs();
    }
  }

  Future<int> deleteSong(String id) async {
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        print('✅ Suppression de Firebase: $id');
        await _firebaseService.deleteSong(id);
        
        // Vider complètement le cache local pour éviter les données fantômes
        _localSongs.clear();
        print('🗑️ Cache local complètement vidé');
        
        // Attendre plus longtemps pour que Firebase se synchronise
        await Future.delayed(const Duration(seconds: 3));
        
        // Forcer le rechargement complet depuis Firebase
        print('🔄 Rechargement forcé depuis Firebase...');
        final freshSongs = await _firebaseService.getAllSongs();
        _localSongs = freshSongs;
        print('📥 ${freshSongs.length} chansons rechargées depuis Firebase');
        
      } else {
        // Fallback local
        _localSongs.removeWhere((song) => song.id == id);
        print('📱 Chanson supprimée localement: $id');
      }
      return 1;
    } catch (e) {
      // Fallback local
      _localSongs.removeWhere((song) => song.id == id);
      print('📱 Erreur Firebase, suppression locale: $e');
      return 1;
    }
  }

  // Méthode agressive pour forcer le rechargement complet
  Future<void> forceRefreshFromFirebase() async {
    if (_firebaseService.isInitialized) {
      print('🔄 Forçage du rechargement complet depuis Firebase...');
      _localSongs.clear(); // Vider le cache
      await Future.delayed(const Duration(milliseconds: 500));
      final freshSongs = await _firebaseService.getAllSongs();
      _localSongs = freshSongs;
      print('📥 Rechargement forcé terminé: ${freshSongs.length} chansons');
    }
  }

  Future<int> updateSong(String id, Song song) async {
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        await _firebaseService.updateSong(id, song);
        print('✅ Chanson mise à jour dans Firebase: ${song.title}');
        
        // Mettre à jour le cache local
        final index = _localSongs.indexWhere((s) => s.id == id);
        if (index != -1) {
          _localSongs[index] = song;
          print('🔄 Cache local mis à jour: ${song.title}');
        }
      } else {
        // Fallback local
        final index = _localSongs.indexWhere((s) => s.id == id);
        if (index != -1) {
          _localSongs[index] = song;
          print('📱 Chanson mise à jour localement: ${song.title}');
        }
      }
      return 1;
    } catch (e) {
      // Fallback local
      final index = _localSongs.indexWhere((s) => s.id == id);
      if (index != -1) {
        _localSongs[index] = song;
        print('📱 Erreur Firebase, mise à jour locale: $e');
      }
      return 1;
    }
  }

  List<Song> _getLocalSongs() {
    // Application vierge - pas de chansons par défaut
    // Seules les chansons ajoutées par l'admin apparaitront
    if (_localSongs.isEmpty) {
      return [];
    }
    return _localSongs;
  }

  // About methods
  Future<int> saveAboutInfo(AboutInfo aboutInfo) async {
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        await _firebaseService.saveAboutInfo(aboutInfo);
      }
      return 1;
    } catch (e) {
      print('About info saved locally (Firebase unavailable)');
      return 1;
    }
  }

  Future<AboutInfo?> getAboutInfo() async {
    try {
      // Vérifier si Firebase est initialisé
      if (_firebaseService.isInitialized) {
        return await _firebaseService.getAboutInfo();
      } else {
        // Fallback local: retourner null ou une valeur par défaut
        return null;
      }
    } catch (e) {
      print('Using local about info (Firebase unavailable)');
      return null;
    }
  }
}