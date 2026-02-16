import 'dart:io';
import 'lib/utils/logo_updater.dart';

void main() async {
  // Chemin vers le nouveau logo
  const String logoPath = 'new_logo.png';
  
  print('🎨 Début de la mise à jour des logos avec: $logoPath');
  
  if (File(logoPath).existsSync()) {
    await LogoUpdater.updateAllLogos(logoPath);
    print('✅ Mise à jour terminée !');
    print('📱 Note: Pour les changements d\'icônes iOS/Android, vous devrez rebuild l\'application.');
  } else {
    print('❌ Fichier non trouvé: $logoPath');
  }
}
