import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

class LogoUpdater {
  static Future<void> updateAllLogos(String logoPath) async {
    try {
      print('🎨 Mise à jour de tous les logos avec: $logoPath');
      
      final File logoFile = File(logoPath);
      if (!await logoFile.exists()) {
        print('❌ Fichier logo non trouvé: $logoPath');
        return;
      }

      final Uint8List imageBytes = await logoFile.readAsBytes();
      
      // Mettre à jour les icônes web
      await _updateWebIcons(imageBytes);
      
      // Mettre à jour les icônes iOS
      await _updateiOSIcons(imageBytes);
      
      // Mettre à jour les icônes Android
      await _updateAndroidIcons(imageBytes);
      
      // Mettre à jour le logo par défaut dans le code
      await _updateDefaultLogo(imageBytes);
      
      print('✅ Tous les logos ont été mis à jour avec succès !');
      
    } catch (e) {
      print('❌ Erreur lors de la mise à jour des logos: $e');
    }
  }

  static Future<void> _updateWebIcons(Uint8List imageBytes) async {
    print('🌐 Mise à jour des icônes web...');
    
    // Copier vers les différents formats web
    final webIcons = [
      'web/icons/Icon-192.png',
      'web/icons/Icon-512.png',
      'web/icons/Icon-maskable-192.png',
      'web/icons/Icon-maskable-512.png',
      'web/favicon.png',
    ];

    for (String iconPath in webIcons) {
      final File iconFile = File(iconPath);
      await iconFile.parent.create(recursive: true);
      await iconFile.writeAsBytes(imageBytes);
      print('✅ Icône web mise à jour: $iconPath');
    }
  }

  static Future<void> _updateiOSIcons(Uint8List imageBytes) async {
    print('🍎 Mise à jour des icônes iOS...');
    
    final iOSIcons = [
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png',
    ];

    for (String iconPath in iOSIcons) {
      final File iconFile = File(iconPath);
      await iconFile.parent.create(recursive: true);
      await iconFile.writeAsBytes(imageBytes);
      print('✅ Icône iOS mise à jour: $iconPath');
    }
  }

  static Future<void> _updateAndroidIcons(Uint8List imageBytes) async {
    print('🤖 Mise à jour des icônes Android...');
    
    final androidIcons = [
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
    ];

    for (String iconPath in androidIcons) {
      final File iconFile = File(iconPath);
      await iconFile.parent.create(recursive: true);
      await iconFile.writeAsBytes(imageBytes);
      print('✅ Icône Android mise à jour: $iconPath');
    }
  }

  static Future<void> _updateDefaultLogo(Uint8List imageBytes) async {
    print('📱 Mise à jour du logo par défaut dans l\'app...');
    
    // Créer un dossier assets s'il n'existe pas
    final assetsDir = Directory('assets/images');
    await assetsDir.create(recursive: true);
    
    // Sauvegarder le logo par défaut
    final logoFile = File('assets/images/app_logo.png');
    await logoFile.writeAsBytes(imageBytes);
    print('✅ Logo par défaut sauvegardé: ${logoFile.path}');
  }
}
