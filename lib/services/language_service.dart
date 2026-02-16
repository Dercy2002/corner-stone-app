import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String _languageKey = 'selected_language';
  static const String _phoneKey = 'contact_phone';
  
  // Supported languages
  static const List<String> supportedLanguages = ['fr', 'rn', 'en'];
  static const Map<String, String> languageNames = {
    'fr': 'Français 🇫🇷',
    'rn': 'Kirundi 🇧🇮', 
    'en': 'English 🇺🇸',
  };
  
  // Default phone number
  static const String defaultPhone = '+250 788 123 456';

  /// Save selected language
  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  /// Get selected language (default to 'fr')
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'fr';
  }

  /// Save phone number
  static Future<void> savePhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_phoneKey, phone);
  }

  /// Get saved phone number
  static Future<String> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey) ?? defaultPhone;
  }
}
