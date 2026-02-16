import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/logo_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation Firebase avec l'app par défaut pour éviter les conflits
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDQmuvRKf2cXGRsQxixwDMDEMg83FRGQ7M",
        authDomain: "choral-app-4fb41.firebaseapp.com",
        projectId: "choral-app-4fb41",
        storageBucket: "choral-app-4fb41.firebasestorage.app",
        messagingSenderId: "51316506425",
        appId: "1:51316506425:web:091aaefa497c015452b2e8",
        measurementId: "G-3RSZW3Y9C7",
      ),
    );
    print('✅ Firebase initialisé avec succès');
  } catch (e) {
    print('⚠️ Firebase non initialisé: $e');
    print('📱 Mode local activé - Firebase sera utilisé quand disponible');
  }
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (context) => LogoProvider()),
      ],
      child: const CornerStoneApp(),
    ),
  );
}

class CornerStoneApp extends StatelessWidget {
  const CornerStoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Corner Stone Choral',
          theme: themeProvider.currentTheme,
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        );
      },
    );
  }
}