// =============================================================================
// main.dart : Point d'entrée de l'application Flutter
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'l10n/app_localizations.dart';
import 'providers/contacts_model.dart';
import 'screens/add_contact_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'services/auth_service.dart';
import 'services/contact_repository.dart';
import 'services/database_helper.dart';
import 'services/rest_repository.dart';
import 'services/sqlite_repository.dart';
import 'theme/app_theme.dart';

// Clé globale pour contrôler la navigation.
// Exemple : navigatorKey.currentState?.pushNamed('/login')
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // Initialise le moteur Flutter avant tout appel async (ex: openDb(), SharedPreferences).
  WidgetsFlutterBinding.ensureInitialized();

  // Ouvre contacts.db en local (timeout 3s pour ne pas bloquer le démarrage en cas de souci).
  // Exemple : si SQLite réussit -> db != null ; sinon -> db == null et on utilise InMemoryRepository.
  Database? db;
  try {
    db = await openDb().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('SQLite init fallback: $e');
  }

  // Relit les préférences utilisateur enregistrées.
  // Exemple : si l'utilisateur avait choisi le mode sombre et l'arabe hier, l'app démarre ainsi.
  final themeModel = ThemeModel();
  await themeModel.chargerPreferences();

  // Vérifie si une session est déjà sauvegardée (jusqu'à ce que l'utilisateur clique sur Déconnexion).
  // Exemple : si token != null et user != null -> ouvre directement '/home', sinon '/login'.
  String? savedToken;
  String? savedUser;
  try {
    savedToken = await AuthService.token().timeout(const Duration(seconds: 2));
    savedUser =
        await AuthService.currentUser().timeout(const Duration(seconds: 2));
  } catch (e) {
    debugPrint('Session init fallback: $e');
  }
  final bool estConnecte = savedToken != null &&
      savedToken.isNotEmpty &&
      savedUser != null &&
      savedUser.isNotEmpty;

  // Choix du dépôt local (SQLite si dispo, sinon liste en mémoire) et du dépôt principal (API FastAPI).
  final ContactRepository localRepo =
      db != null ? SqliteRepository(db) : InMemoryRepository();
  final ContactRepository primaryRepo = RestRepository();

  // MultiProvider partage les objets ci-dessous à tous les écrans enfants.
  // Exemple : n'importe quel écran peut faire context.read<ContactsModel>() ou context.watch<ThemeModel>().
  runApp(
    MultiProvider(
      providers: [
        Provider<ContactRepository>(create: (_) => primaryRepo),
        ChangeNotifierProvider<ThemeModel>.value(value: themeModel),
        // Si déjà connecté au démarrage, appelle charger() aussitôt pour afficher les contacts.
        ChangeNotifierProvider<ContactsModel>(
          create: (c) {
            final model = ContactsModel(
              c.read<ContactRepository>(),
              localFallback: localRepo,
            );
            if (estConnecte) {
              model.charger();
            }
            return model;
          },
        ),
      ],
      child: ContactsApp(initialRoute: estConnecte ? '/home' : '/login'),
    ),
  );
}

// Widget racine de l'application.
class ContactsApp extends StatelessWidget {
  final String initialRoute;

  const ContactsApp({super.key, this.initialRoute = '/login'});

  @override
  Widget build(BuildContext context) {
    // context.watch écoute ThemeModel : dès qu'on change le thème ou la langue, MaterialApp se met à jour.
    final themeModel = context.watch<ThemeModel>();

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Contacts App',
      // Exemple : si themeModel.mode == ThemeMode.dark, Flutter applique automatiquement AppTheme.dark.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeModel.mode,
      // Exemple : si themeModel.locale == Locale('ar'), les textes passent en arabe (et sens droite -> gauche).
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: themeModel.locale,
      // Premier écran ouvert au lancement : '/home' si déjà connecté, sinon '/login'.
      initialRoute: initialRoute,
      // Dictionnaire des routes nommées.
      // Exemple : Navigator.pushNamed(context, '/add') ouvre AddContactScreen().
      routes: {
        '/': (_) => const LoginScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/home': (_) => const HomeScreen(),
        '/add': (_) => const AddContactScreen(),
        '/detail': (_) => const DetailScreen(),
      },
    );
  }
}
