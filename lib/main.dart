import 'package:flutter/material.dart';

// Import des écrans depuis le dossier screens
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';

// Liste JSON pour stocker les utilisateurs enregistrés
List<Map<String, dynamic>> usersList = [];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Supprime le bandeau DEBUG
      title: 'Mon App d\'Authentification',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // Routes de l'application
      routes: {
        '/': (context) => const LoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
      },

      initialRoute: '/',
    );
  }
}
