import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:path/path.dart' as path;

class IconGenerator {
  static Future<void> generateCircularIcons() async {
    print('🎨 Génération des icônes circulaires professionnelles...');
    
    // Lire l'image source
    final File sourceFile = File('new_logo.png');
    if (!await sourceFile.exists()) {
      print('❌ Fichier source new_logo.png non trouvé');
      return;
    }
    
    final Uint8List imageBytes = await sourceFile.readAsBytes();
    
    // Générer les icônes circulaires pour Android
    await _generateAndroidCircularIcons(imageBytes);
    
    // Générer les icônes circulaires pour iOS
    await _generateiOSCircularIcons(imageBytes);
    
    print('✅ Icônes circulaires générées avec succès !');
  }
  
  static Future<void> _generateAndroidCircularIcons(Uint8List imageBytes) async {
    print('🤖 Génération des icônes Android circulaires...');
    
    final androidIcons = {
      'mipmap-hdpi/ic_launcher.png': 72,
      'mipmap-mdpi/ic_launcher.png': 48,
      'mipmap-xhdpi/ic_launcher.png': 96,
      'mipmap-xxhdpi/ic_launcher.png': 144,
      'mipmap-xxxhdpi/ic_launcher.png': 192,
    };
    
    for (String iconPath in androidIcons.keys) {
      int size = androidIcons[iconPath]!;
      String fullPath = 'android/app/src/main/res/$iconPath';
      
      // Créer une image circulaire
      ui.PictureRecorder recorder = ui.PictureRecorder();
      Canvas canvas = Canvas(recorder);
      
      // Dessiner le cercle de fond
      Paint backgroundPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(size / 2, size / 2),
        size / 2,
        backgroundPaint,
      );
      
      // Dessiner l'image dans le cercle
      ui.Image? originalImage;
      try {
        originalImage = await _decodeImageFromBytes(imageBytes);
      } catch (e) {
        print('⚠️ Erreur de décodage de l\'image pour $iconPath: $e');
        continue;
      }
      
      if (originalImage != null) {
        // Calculer la taille pour que l'image s'adapte au cercle
        double imageSize = size * 0.8; // 80% de la taille du cercle
        double imageX = (size - imageSize) / 2;
        double imageY = (size - imageSize) / 2;
        
        // Dessiner l'image avec un clipping circulaire
        canvas.save();
        canvas.clipRRect(RRect.fromRectXY(
          Rect.fromLTWH(imageX, imageY, imageSize, imageSize),
          imageSize / 2,
          imageSize / 2,
        ));
        
        canvas.drawImageRect(
          originalImage,
          Rect.fromLTWH(0, 0, originalImage.width.toDouble(), originalImage.height.toDouble()),
          Rect.fromLTWH(imageX, imageY, imageSize, imageSize),
          Paint(),
        );
        
        canvas.restore();
        
        // Ajouter une bordure subtile
        Paint borderPaint = Paint()
          ..color = Colors.grey.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        
        canvas.drawCircle(
          Offset(size / 2, size / 2),
          (size / 2) - 1,
          borderPaint,
        );
      }
      
      // Convertir en image
      ui.Picture picture = recorder.endRecording();
      ui.Image circularImage = await picture.toImage(size, size);
      ByteData? byteData = await circularImage.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData != null) {
        File iconFile = File(fullPath);
        await iconFile.parent.create(recursive: true);
        await iconFile.writeAsBytes(byteData.buffer.asUint8List());
        print('✅ Icône Android générée: $fullPath (${size}x$size)');
      }
    }
  }
  
  static Future<void> _generateiOSCircularIcons(Uint8List imageBytes) async {
    print('🍎 Génération des icônes iOS circulaires...');
    
    final iOSIcons = {
      'AppIcon.appiconset/Icon-App-20x20@1x.png': 20,
      'AppIcon.appiconset/Icon-App-20x20@2x.png': 40,
      'AppIcon.appiconset/Icon-App-20x20@3x.png': 60,
      'AppIcon.appiconset/Icon-App-29x29@1x.png': 29,
      'AppIcon.appiconset/Icon-App-29x29@2x.png': 58,
      'AppIcon.appiconset/Icon-App-29x29@3x.png': 87,
      'AppIcon.appiconset/Icon-App-40x40@1x.png': 40,
      'AppIcon.appiconset/Icon-App-40x40@2x.png': 80,
      'AppIcon.appiconset/Icon-App-40x40@3x.png': 120,
      'AppIcon.appiconset/Icon-App-60x60@2x.png': 120,
      'AppIcon.appiconset/Icon-App-60x60@3x.png': 180,
      'AppIcon.appiconset/Icon-App-76x76@1x.png': 76,
      'AppIcon.appiconset/Icon-App-76x76@2x.png': 152,
      'AppIcon.appiconset/Icon-App-83.5x83.5@2x.png': 167,
      'AppIcon.appiconset/Icon-App-1024x1024@1x.png': 1024,
    };
    
    for (String iconPath in iOSIcons.keys) {
      int size = iOSIcons[iconPath]!;
      String fullPath = 'ios/Runner/Assets.xcassets/$iconPath';
      
      // Utiliser la même logique que Android mais pour iOS
      ui.PictureRecorder recorder = ui.PictureRecorder();
      Canvas canvas = Canvas(recorder);
      
      // Dessiner le cercle de fond
      Paint backgroundPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(size / 2, size / 2),
        size / 2,
        backgroundPaint,
      );
      
      // Dessiner l'image dans le cercle
      ui.Image? originalImage;
      try {
        originalImage = await _decodeImageFromBytes(imageBytes);
      } catch (e) {
        print('⚠️ Erreur de décodage de l\'image pour $iconPath: $e');
        continue;
      }
      
      if (originalImage != null) {
        double imageSize = size * 0.8;
        double imageX = (size - imageSize) / 2;
        double imageY = (size - imageSize) / 2;
        
        canvas.save();
        canvas.clipRRect(RRect.fromRectXY(
          Rect.fromLTWH(imageX, imageY, imageSize, imageSize),
          imageSize / 2,
          imageSize / 2,
        ));
        
        canvas.drawImageRect(
          originalImage,
          Rect.fromLTWH(0, 0, originalImage.width.toDouble(), originalImage.height.toDouble()),
          Rect.fromLTWH(imageX, imageY, imageSize, imageSize),
          Paint(),
        );
        
        canvas.restore();
        
        // Bordure subtile pour iOS
        Paint borderPaint = Paint()
          ..color = Colors.grey.withOpacity(0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        
        canvas.drawCircle(
          Offset(size / 2, size / 2),
          (size / 2) - 0.5,
          borderPaint,
        );
      }
      
      ui.Picture picture = recorder.endRecording();
      ui.Image circularImage = await picture.toImage(size, size);
      ByteData? byteData = await circularImage.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData != null) {
        File iconFile = File(fullPath);
        await iconFile.parent.create(recursive: true);
        await iconFile.writeAsBytes(byteData.buffer.asUint8List());
        print('✅ Icône iOS générée: $fullPath (${size}x$size)');
      }
    }
  }
  
  static Future<ui.Image> _decodeImageFromBytes(Uint8List bytes) async {
    ui.Codec codec = await ui.instantiateImageCodec(bytes);
    ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }
}

void main() async {
  await IconGenerator.generateCircularIcons();
}
