import 'package:flutter/foundation.dart' show kIsWeb;

class WebConfig {
  static bool get isWeb => kIsWeb;
  
  // Pour le web, nous désactivons temporairement certaines fonctionnalités
  static bool get supportsFirebaseStorage => !kIsWeb;
  static bool get supportsFirebaseFirestore => true;
  
  // Configuration alternative pour le web
  static String get webStorageMessage => 
      "Le stockage de fichiers n'est pas encore disponible sur la version web. "
      "Utilisez l'application mobile pour cette fonctionnalité.";
}
