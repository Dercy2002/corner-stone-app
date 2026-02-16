import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';
import '../models/about_info.dart';
import '../database/database_helper.dart';
import '../services/language_service.dart';
import 'logo_settings_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _lyricsController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _imagePath;
  final _dbHelper = DatabaseHelper();
  List<Song> _songs = [];
  Song? _editingSong; // Chanson en cours d'édition
  
  // About section controllers
  final _aboutTitleControllerFr = TextEditingController();
  final _aboutTitleControllerRn = TextEditingController();
  final _aboutTitleControllerEn = TextEditingController();
  final _aboutContentControllerFr = TextEditingController();
  final _aboutContentControllerRn = TextEditingController();
  final _aboutContentControllerEn = TextEditingController();
  AboutInfo? _aboutInfo;
  
  // Phone management
  final _phoneController = TextEditingController();
  String _currentPhone = LanguageService.defaultPhone;


  @override
  void initState() {
    super.initState();
    _loadSongs();
    _loadAboutInfo();
    _loadPhone();
  }

  void _loadPhone() async {
    final phone = await LanguageService.getPhone();
    setState(() {
      _currentPhone = phone;
      _phoneController.text = phone;
    });
  }

  void _loadAboutInfo() async {
    try {
      final aboutInfo = await _dbHelper.getAboutInfo();
      setState(() {
        _aboutInfo = aboutInfo;
        if (aboutInfo != null) {
          _aboutTitleControllerFr.text = aboutInfo.title['fr'] ?? '';
          _aboutTitleControllerRn.text = aboutInfo.title['rn'] ?? '';
          _aboutTitleControllerEn.text = aboutInfo.title['en'] ?? '';
          _aboutContentControllerFr.text = aboutInfo.content['fr'] ?? '';
          _aboutContentControllerRn.text = aboutInfo.content['rn'] ?? '';
          _aboutContentControllerEn.text = aboutInfo.content['en'] ?? '';
        }
      });
    } catch (e) {
      print('Error loading about info: $e');
    }
  }

  void _loadSongs() async {
    try {
      print('🔄 Rechargement des chansons depuis Firebase...');
      final songs = await _dbHelper.getAllSongs();
      
      // Forcer la mise à jour avec setState
      setState(() {
        _songs = songs;
        print('📥 ${songs.length} chansons chargées dans l\'admin');
      });
    } catch (e) {
      print('❌ Erreur lors du chargement des chansons dans l\'admin: $e');
      setState(() {
        _songs = [];
      });
    }
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  void _editSong(Song song) {
    setState(() {
      _editingSong = song;
      _titleController.text = song.title;
      _lyricsController.text = song.lyrics;
      _descriptionController.text = song.description ?? '';
      _imagePath = song.imageUrl;
    });
  }

  void _addSong() async {
    if (_formKey.currentState!.validate()) {
      try {
        final song = Song(
          id: _editingSong?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          lyrics: _lyricsController.text,
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          audioUrl: null,
          imageUrl: _imagePath,
          category: 'Hymne', // Default category
        );

        bool success;
        if (_editingSong != null) {
          // Modification d'une chanson existante
          await _dbHelper.updateSong(_editingSong!.id, song);
          success = true;
        } else {
          // Ajout d'une nouvelle chanson
          final result = await _dbHelper.insertSong(song);
          success = result > 0;
        }

        if (success) {
          _clearForm();
          _loadSongs();
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_editingSong != null 
                ? 'Chanson modifiée avec succès!' 
                : 'Chanson ajoutée avec succès!'),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur lors de l\'opération')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  void _clearForm() {
    _titleController.clear();
    _lyricsController.clear();
    _descriptionController.clear();
    setState(() {
      _imagePath = null;
      _editingSong = null;
    });
  }

  void _saveAboutInfo() async {
    if (_aboutTitleControllerFr.text.isEmpty || 
        _aboutContentControllerFr.text.isEmpty ||
        _aboutTitleControllerRn.text.isEmpty || 
        _aboutContentControllerRn.text.isEmpty ||
        _aboutTitleControllerEn.text.isEmpty || 
        _aboutContentControllerEn.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs dans les trois langues')),
      );
      return;
    }

    try {
      final aboutInfo = AboutInfo(
        id: 'main_about',
        title: {
          'fr': _aboutTitleControllerFr.text,
          'rn': _aboutTitleControllerRn.text,
          'en': _aboutTitleControllerEn.text,
        },
        content: {
          'fr': _aboutContentControllerFr.text,
          'rn': _aboutContentControllerRn.text,
          'en': _aboutContentControllerEn.text,
        },
        updatedAt: DateTime.now().toIso8601String(),
      );

      await _dbHelper.saveAboutInfo(aboutInfo);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informations multilingues enregistrées avec succès!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _savePhone() async {
    if (_phoneController.text.isNotEmpty) {
      try {
        await LanguageService.savePhone(_phoneController.text);
        setState(() {
          _currentPhone = _phoneController.text;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Numéro de téléphone mis à jour avec succès!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAdminLoggedIn', false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.image),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LogoSettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingSong != null ? 'Modifier une chanson' : 'Ajouter une nouvelle chanson',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Titre de la chanson',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un titre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description (optionnel)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          // La description est optionnelle
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _lyricsController,
                        decoration: const InputDecoration(
                          labelText: 'Paroles',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                        ),
                        maxLines: 8,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer les paroles';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.image),
                          label: Text(_imagePath != null ? 'Image sélectionnée' : 'Choisir une image'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _addSong,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(_editingSong != null ? 'Modifier la chanson' : 'Ajouter la chanson'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: _clearForm,
                            child: const Text('Effacer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chansons existantes (${_songs.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    ..._songs.map((song) => ListTile(
                      title: Text(song.title),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (song.imageUrl != null)
                            const Icon(Icons.image, color: Colors.blue, size: 16),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _editSong(song),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              try {
                                print('🗑️ Suppression de la chanson: ${song.title}');
                                
                                // Supprimer immédiatement de la liste locale
                                setState(() {
                                  _songs.removeWhere((s) => s.id == song.id);
                                });
                                
                                // Supprimer de Firebase
                                await _dbHelper.deleteSong(song.id);
                                
                                // Attendre et recharger complètement
                                await Future.delayed(const Duration(seconds: 3));
                                _loadSongs();
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Chanson supprimée avec succès!')),
                                );
                              } catch (e) {
                                // En cas d'erreur, recharger la liste
                                _loadSongs();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erreur lors de la suppression: $e')),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Phone Management Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gestion du téléphone',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Numéro de téléphone',
                        hintText: '+250 788 123 456',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.blue[600]!),
                        ),
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'Actuel: ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          _currentPhone,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _savePhone,
                        icon: const Icon(Icons.save),
                        label: const Text('Mettre à jour le téléphone'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'À propos du choral (Multilingue)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    DefaultTabController(
                      length: 3,
                      child: Column(
                        children: [
                          const TabBar(
                            tabs: [
                              Tab(text: 'Français 🇫🇷'),
                              Tab(text: 'Kirundi 🇧🇮'),
                              Tab(text: 'English 🇺🇸'),
                            ],
                          ),
                          SizedBox(
                            height: 400,
                            child: TabBarView(
                              children: [
                                // French tab
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _aboutTitleControllerFr,
                                        decoration: const InputDecoration(
                                          labelText: 'Titre en français',
                                          border: OutlineInputBorder(),
                                          hintText: 'Ex: Qui sommes-nous?',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Veuillez entrer un titre';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _aboutContentControllerFr,
                                        decoration: const InputDecoration(
                                          labelText: 'Contenu en français',
                                          border: OutlineInputBorder(),
                                          hintText: 'Décrivez votre choral, son histoire, sa mission...',
                                        ),
                                        maxLines: 8,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Veuillez entrer le contenu';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                // Kirundi tab
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _aboutTitleControllerRn,
                                        decoration: const InputDecoration(
                                          labelText: 'Umutwe mu kirundi',
                                          border: OutlineInputBorder(),
                                          hintText: 'Ex: Ni bo turi?',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Wuzuza umutwe';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _aboutContentControllerRn,
                                        decoration: const InputDecoration(
                                          labelText: 'Ibiganiro mu kirundi',
                                          border: OutlineInputBorder(),
                                          hintText: 'Vugurira kuri iyi koral, amateka, intego zayo...',
                                        ),
                                        maxLines: 8,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Wuzuza ibiganiro';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                // English tab
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _aboutTitleControllerEn,
                                        decoration: const InputDecoration(
                                          labelText: 'Title in English',
                                          border: OutlineInputBorder(),
                                          hintText: 'Ex: About Us',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter a title';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _aboutContentControllerEn,
                                        decoration: const InputDecoration(
                                          labelText: 'Content in English',
                                          border: OutlineInputBorder(),
                                          hintText: 'Describe your choir, its history, mission...',
                                        ),
                                        maxLines: 8,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter the content';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveAboutInfo,
                        icon: const Icon(Icons.save),
                        label: const Text('Enregistrer les informations multilingues'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}