import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/song.dart';
import '../models/about_info.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  late FirebaseFirestore _firestore;
  bool _isInitialized = false;
  final String _songsCollection = 'songs';
  final String _aboutCollection = 'about';

  bool get isInitialized {
    // Forcer la vérification à chaque appel
    if (Firebase.apps.isNotEmpty) {
      if (!_isInitialized) {
        initialize(); // Initialiser si ce n'est pas déjà fait
      }
      return true;
    }
    return false;
  }

  // Initialisation sécurisée de Firestore
  void initialize() {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
        _isInitialized = true;
        print('🔥 FirebaseService initialisé avec succès');
      } else {
        print('❌ Firebase apps non disponibles');
        _isInitialized = false;
      }
    } catch (e) {
      print('❌ Erreur initialisation FirebaseService: $e');
      _isInitialized = false;
    }
  }

  // Vérification de l'initialisation avant chaque opération
  bool _checkInitialization() {
    if (!_isInitialized) {
      initialize();
    }
    return _isInitialized;
  }

  // Add a new song
  Future<String> addSong(Song song) async {
    if (!_checkInitialization()) return '';
    final docRef = await _firestore.collection(_songsCollection).add({
      'id': song.id,
      'title': song.title,
      'lyrics': song.lyrics,
      'description': song.description,
      'audioUrl': song.audioUrl,
      'imageUrl': song.imageUrl,
      'category': song.category,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // Get all songs (real-time stream)
  Stream<List<Song>> getAllSongsStream() {
    return _firestore
        .collection(_songsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _convertDocToSong(doc))
            .toList());
  }

  // Get all songs (one-time)
  Future<List<Song>> getAllSongs() async {
    try {
      print('🔥 FirebaseService: Chargement de toutes les chansons...');
      final snapshot = await _firestore
          .collection(_songsCollection)
          .orderBy('createdAt', descending: true)
          .get();
      
      final songs = snapshot.docs.map((doc) {
        print('📄 Document Firebase ID: ${doc.id} | Song ID: ${doc.data()['id']} | Titre: ${doc.data()['title']}');
        return _convertDocToSong(doc);
      }).toList();
      
      print('📥 FirebaseService: ${songs.length} chansons chargées');
      return songs;
    } catch (e) {
      print('❌ Erreur lors du chargement des chansons Firebase: $e');
      rethrow;
    }
  }

  // Update a song
  Future<void> updateSong(String id, Song song) async {
    await _firestore.collection(_songsCollection).doc(id).update({
      'title': song.title,
      'lyrics': song.lyrics,
      'description': song.description,
      'audioUrl': song.audioUrl,
      'imageUrl': song.imageUrl,
      'category': song.category,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete a song
  Future<void> deleteSong(String id) async {
    try {
      print('🔥 FirebaseService: Tentative de suppression du document ID: $id');
      
      // D'abord essayer avec l'ID direct
      final docRef = _firestore.collection(_songsCollection).doc(id);
      final docSnapshot = await docRef.get();
      
      if (docSnapshot.exists) {
        print('📄 Document trouvé avec ID: ${docSnapshot.data()}');
        await docRef.delete();
        print('✅ Document supprimé avec succès de Firebase');
      } else {
        print('❌ Document non trouvé avec ID: $id, recherche par titre...');
        
        // Si l'ID ne fonctionne pas, chercher par titre
        final querySnapshot = await _firestore
            .collection(_songsCollection)
            .where('id', isEqualTo: id)
            .get();
        
        if (querySnapshot.docs.isNotEmpty) {
          print('📄 ${querySnapshot.docs.length} document(s) trouvé(s) par recherche');
          for (var doc in querySnapshot.docs) {
            print('📄 Suppression du document: ${doc.id} - ${doc.data()}');
            await doc.reference.delete();
          }
          print('✅ Document(s) supprimé(s) avec succès par recherche');
        } else {
          print('❌ Aucun document trouvé même par recherche');
        }
      }
    } catch (e) {
      print('❌ Erreur lors de la suppression Firebase: $e');
      rethrow;
    }
  }

  // Save about info
  Future<void> saveAboutInfo(AboutInfo aboutInfo) async {
    await _firestore.collection(_aboutCollection).doc('main').set({
      'id': aboutInfo.id,
      'title_fr': aboutInfo.title['fr'] ?? '',
      'title_rn': aboutInfo.title['rn'] ?? '',
      'title_en': aboutInfo.title['en'] ?? '',
      'content_fr': aboutInfo.content['fr'] ?? '',
      'content_rn': aboutInfo.content['rn'] ?? '',
      'content_en': aboutInfo.content['en'] ?? '',
      'updatedAt': aboutInfo.updatedAt,
    });
  }

  // Get about info
  Future<AboutInfo?> getAboutInfo() async {
    final doc = await _firestore.collection(_aboutCollection).doc('main').get();
    if (!doc.exists) return null;
    
    final data = doc.data()!;
    return AboutInfo(
      id: data['id'] ?? '',
      title: {
        'fr': data['title_fr'] ?? '',
        'rn': data['title_rn'] ?? '',
        'en': data['title_en'] ?? '',
      },
      content: {
        'fr': data['content_fr'] ?? '',
        'rn': data['content_rn'] ?? '',
        'en': data['content_en'] ?? '',
      },
      updatedAt: data['updatedAt'] ?? '',
    );
  }

  // Convert Firestore document to Song object
  Song _convertDocToSong(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    print('🔄 Conversion document - Firebase ID: ${doc.id}, Song ID: ${data['id']}');
    
    return Song(
      id: data['id'] ?? doc.id, // Utiliser l'ID du document si pas d'ID custom
      title: data['title'] ?? '',
      lyrics: data['lyrics'] ?? '',
      description: data['description'],
      audioUrl: data['audioUrl'],
      imageUrl: data['imageUrl'],
      category: data['category'] ?? 'Hymne',
    );
  }
}