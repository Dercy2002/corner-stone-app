import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:flutter/services.dart';

class LogoProvider extends ChangeNotifier {
  String? _customLogoPath;
  String? _customAppIconPath;

  String? get customLogoPath => _customLogoPath;
  String? get customAppIconPath => _customAppIconPath;

  LogoProvider() {
    _loadLogo();
    _loadAppIcon();
  }

  Future<void> _loadLogo() async {
    final prefs = await SharedPreferences.getInstance();
    _customLogoPath = prefs.getString('app_logo');
    notifyListeners();
  }

  Future<void> _loadAppIcon() async {
    final prefs = await SharedPreferences.getInstance();
    _customAppIconPath = prefs.getString('app_icon');
    notifyListeners();
  }

  Future<void> updateLogo(String? logoPath) async {
    final prefs = await SharedPreferences.getInstance();
    if (logoPath != null) {
      await prefs.setString('app_logo', logoPath);
      _customLogoPath = logoPath;
    } else {
      await prefs.remove('app_logo');
      _customLogoPath = null;
    }
    notifyListeners();
  }

  Future<void> resetLogo() async {
    await updateLogo(null);
  }

  Future<void> updateAppIcon(String? iconPath) async {
    final prefs = await SharedPreferences.getInstance();
    if (iconPath != null) {
      await prefs.setString('app_icon', iconPath);
      _customAppIconPath = iconPath;
      await _updateAppIconFiles(iconPath);
    } else {
      await prefs.remove('app_icon');
      _customAppIconPath = null;
    }
    notifyListeners();
  }

  Future<void> _updateAppIconFiles(String iconPath) async {
    try {
      final File iconFile = File(iconPath);
      if (!await iconFile.exists()) return;

      // Read the image bytes
      final Uint8List imageBytes = await iconFile.readAsBytes();

      // Update Android icons
      await _updateAndroidIcons(imageBytes);
      
      // Update iOS icons
      await _updateiOSIcons(imageBytes);
      
    } catch (e) {
      print('Error updating app icon: $e');
    }
  }

  Future<void> _updateAndroidIcons(Uint8List imageBytes) async {
    try {
      // This is a simplified approach - in a real app, you would need to:
      // 1. Generate multiple sizes for different Android densities
      // 2. Save to appropriate mipmap directories
      // 3. Update the AndroidManifest.xml if needed
      
      // For now, we'll save to a temporary location
      final tempDir = Directory.systemTemp;
      final iconFile = File(path.join(tempDir.path, 'app_icon.png'));
      await iconFile.writeAsBytes(imageBytes);
      
      print('Android icon saved to: ${iconFile.path}');
      print('Note: Manual build required to apply Android icon changes');
    } catch (e) {
      print('Error updating Android icons: $e');
    }
  }

  Future<void> _updateiOSIcons(Uint8List imageBytes) async {
    try {
      // This is a simplified approach - in a real app, you would need to:
      // 1. Generate multiple sizes for different iOS devices
      // 2. Save to the iOS Assets.xcassets directory
      // 3. Update the Contents.json file
      
      // For now, we'll save to a temporary location
      final tempDir = Directory.systemTemp;
      final iconFile = File(path.join(tempDir.path, 'ios_app_icon.png'));
      await iconFile.writeAsBytes(imageBytes);
      
      print('iOS icon saved to: ${iconFile.path}');
      print('Note: Manual build required to apply iOS icon changes');
    } catch (e) {
      print('Error updating iOS icons: $e');
    }
  }

  Future<void> resetAppIcon() async {
    await updateAppIcon(null);
  }

  Widget buildLogo({double width = 180, double height = 180, Widget? fallback}) {
    if (_customLogoPath != null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(width / 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width / 2),
          child: Image.file(
            File(_customLogoPath!),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => fallback ?? _buildDefaultLogo(width, height),
          ),
        ),
      );
    } else {
      return fallback ?? _buildDefaultLogo(width, height);
    }
  }

  Widget _buildDefaultLogo(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(width / 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width / 2),
        child: Image.asset(
          'assets/images/app_logo.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.music_note,
            size: 90,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }
}
