import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/logo_provider.dart';
import 'dart:io';

class LogoSettingsScreen extends StatefulWidget {
  const LogoSettingsScreen({super.key});

  @override
  State<LogoSettingsScreen> createState() => _LogoSettingsScreenState();
}

class _LogoSettingsScreenState extends State<LogoSettingsScreen> {
  String? _logoPath;
  String? _appIconPath;

  @override
  void initState() {
    super.initState();
    _loadCurrentLogo();
    _loadCurrentAppIcon();
  }

  void _loadCurrentLogo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _logoPath = prefs.getString('app_logo');
    });
  }

  void _loadCurrentAppIcon() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _appIconPath = prefs.getString('app_icon');
    });
  }

  void _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      final logoProvider = Provider.of<LogoProvider>(context, listen: false);
      await logoProvider.updateLogo(pickedFile.path);
      
      setState(() {
        _logoPath = pickedFile.path;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logo mis à jour avec succès!')),
        );
      }
    }
  }

  void _pickAppIcon() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      final logoProvider = Provider.of<LogoProvider>(context, listen: false);
      await logoProvider.updateAppIcon(pickedFile.path);
      
      setState(() {
        _appIconPath = pickedFile.path;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Icône de l\'application mise à jour! Redémarrez l\'app pour voir les changements.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _resetAppIcon() async {
    final logoProvider = Provider.of<LogoProvider>(context, listen: false);
    await logoProvider.resetAppIcon();
    
    setState(() {
      _appIconPath = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Icône par défaut restaurée! Redémarrez l\'app pour voir les changements.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildCurrentLogo() {
    return Consumer<LogoProvider>(
      builder: (context, logoProvider, child) {
        return logoProvider.buildLogo(
          width: 120,
          height: 120,
          fallback: _buildDefaultLogo(),
        );
      },
    );
  }

  Widget _buildDefaultLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(60),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Icon(
        Icons.music_note,
        size: 60,
        color: Colors.blue,
      ),
    );
  }

  void _resetLogo() async {
    final logoProvider = Provider.of<LogoProvider>(context, listen: false);
    await logoProvider.resetLogo();
    
    setState(() {
      _logoPath = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logo par défaut restauré!')),
      );
    }
  }

  Widget _buildCurrentAppIcon() {
    if (_appIconPath != null) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            File(_appIconPath!),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildDefaultAppIcon(),
          ),
        ),
      );
    } else {
      return _buildDefaultAppIcon();
    }
  }

  Widget _buildDefaultAppIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.red[800],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.music_note,
        size: 40,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logo de l\'application'),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Logo de l'application dans l'UI
            const SizedBox(height: 20),
            const Text(
              'Logo de l\'interface',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildCurrentLogo(),
            const SizedBox(height: 24),
            const Text(
              'Changer le logo affiché dans l\'application',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickLogo,
                icon: const Icon(Icons.image),
                label: const Text('Choisir un nouveau logo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetLogo,
                icon: const Icon(Icons.restore),
                label: const Text('Restaurer le logo par défaut'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            
            const Divider(height: 40),
            
            // Icône de l'application sur le téléphone
            const Text(
              'Icône de l\'application',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildCurrentAppIcon(),
            const SizedBox(height: 24),
            const Text(
              'Changer l\'icône de l\'application sur votre téléphone',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickAppIcon,
                icon: const Icon(Icons.apps),
                label: const Text('Choisir une nouvelle icône'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetAppIcon,
                icon: const Icon(Icons.restore),
                label: const Text('Restaurer l\'icône par défaut'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(height: 8),
                    Text(
                      'Le logo s\'affiche dans l\'application. L\'icône s\'affiche sur l\'écran d\'accueil de votre téléphone. Redémarrez l\'application pour voir les changements d\'icône.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14),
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