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
import 'services/contact_repository.dart';
import 'services/database_helper.dart';
import 'services/rest_repository.dart';
import 'services/sqlite_repository.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Database? db;
  try {
    db = await openDb().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('SQLite init fallback: $e');
  }

  final themeModel = ThemeModel();
  await themeModel.chargerPreferences();

  final ContactRepository localRepo =
      db != null ? SqliteRepository(db) : InMemoryRepository();
  final ContactRepository primaryRepo = RestRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider<ContactRepository>(create: (_) => primaryRepo),
        ChangeNotifierProvider<ThemeModel>.value(value: themeModel),
        ChangeNotifierProvider<ContactsModel>(
          create: (c) => ContactsModel(
            c.read<ContactRepository>(),
            localFallback: localRepo,
          )..charger(),
        ),
      ],
      child: const ContactsApp(),
    ),
  );
}

class ContactsApp extends StatelessWidget {
  const ContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeModel>();

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Contacts App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeModel.mode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: themeModel.locale,
      initialRoute: '/login',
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
