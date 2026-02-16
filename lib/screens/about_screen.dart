import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_constants.dart';
import '../services/language_service.dart';
import '../models/about_info.dart';
import '../database/database_helper.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _selectedLanguage = 'fr';
  String _phoneNumber = LanguageService.defaultPhone;
  AboutInfo? _aboutInfo;
  final _dbHelper = DatabaseHelper();
  bool _isAdmin = false;
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final language = await LanguageService.getLanguage();
    final phone = await LanguageService.getPhone();
    final aboutInfo = await _dbHelper.getAboutInfo();
    
    setState(() {
      _selectedLanguage = language;
      _phoneNumber = phone;
      _aboutInfo = aboutInfo;
      _phoneController.text = phone;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          _aboutInfo?.getTitle(_selectedLanguage) ?? 'À propos',
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor ?? 
                   (isDark ? Colors.white : Colors.black),
          ),
        ),
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        iconTheme: IconThemeData(
          color: theme.appBarTheme.foregroundColor ?? 
                 (isDark ? Colors.white : Colors.black),
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              icon: Icon(
                Icons.edit,
                color: theme.appBarTheme.foregroundColor ?? 
                       (isDark ? Colors.white : Colors.black),
              ),
              onPressed: _showEditPhoneDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App Name (sans logo)
            const SizedBox(height: 24),
            
            // App Name
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.headlineSmall?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            
            // App Version
            Text(
              'Version ${AppConstants.appVersion}',
              style: TextStyle(
                fontSize: 16,
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 32),
            
            // Description Card
            Card(
              elevation: isDark ? 4 : 2,
              color: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isDark ? Colors.grey[700]! : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _aboutInfo?.getTitle(_selectedLanguage) ?? 'À propos de l\'application',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.blue[300] : Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _aboutInfo?.getContent(_selectedLanguage) ?? AppConstants.appDescription,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Language Selection Card
            Card(
              elevation: isDark ? 4 : 2,
              color: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isDark ? Colors.grey[700]! : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Langue / Language / Ururimi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.blue[300] : Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...LanguageService.supportedLanguages.map((lang) {
                      return RadioListTile<String>(
                        title: Text(
                          LanguageService.languageNames[lang]!,
                          style: TextStyle(
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        value: lang,
                        groupValue: _selectedLanguage,
                        activeColor: isDark ? Colors.blue[300] : Colors.blue[600],
                        onChanged: (value) async {
                          if (value != null) {
                            await LanguageService.saveLanguage(value);
                            setState(() {
                              _selectedLanguage = value;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Contact Section
            Card(
              elevation: isDark ? 4 : 2,
              color: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isDark ? Colors.grey[700]! : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.blue[300] : Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: Icon(
                        Icons.phone, 
                        color: isDark ? Colors.blue[300] : Colors.blue[600],
                      ),
                      title: Text(
                        'Téléphone',
                        style: TextStyle(
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                      subtitle: Text(
                        _phoneNumber,
                        style: TextStyle(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                      onTap: () => _launchPhone(_phoneNumber),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Copyright
            Text(
              AppConstants.copyright,
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phone,
    );
    
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _showEditPhoneDialog() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.dialogBackgroundColor,
        title: Text(
          'Modifier le numéro de téléphone',
          style: TextStyle(
            color: theme.textTheme.headlineSmall?.color,
          ),
        ),
        content: TextField(
          controller: _phoneController,
          style: TextStyle(
            color: theme.textTheme.bodyMedium?.color,
          ),
          decoration: InputDecoration(
            labelText: 'Numéro de téléphone',
            hintText: '+250 788 123 456',
            labelStyle: TextStyle(
              color: theme.textTheme.bodyMedium?.color,
            ),
            hintStyle: TextStyle(
              color: theme.textTheme.bodySmall?.color,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark ? Colors.blue[400]! : Colors.blue[600]!,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: isDark ? Colors.blue[300] : Colors.blue[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_phoneController.text.isNotEmpty) {
                await LanguageService.savePhone(_phoneController.text);
                setState(() {
                  _phoneNumber = _phoneController.text;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Numéro de téléphone mis à jour!'),
                    backgroundColor: isDark ? Colors.grey[800] : Colors.blue[600],
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.blue[700] : Colors.blue[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
