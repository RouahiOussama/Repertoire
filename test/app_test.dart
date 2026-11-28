import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mon_repertoire/l10n/app_localizations.dart';
import 'package:mon_repertoire/models/contact.dart';
import 'package:mon_repertoire/providers/contacts_model.dart';
import 'package:mon_repertoire/screens/add_contact_screen.dart';
import 'package:mon_repertoire/screens/home_screen.dart';
import 'package:mon_repertoire/services/contact_repository.dart';
import 'package:mon_repertoire/widgets/contact_card.dart';

class FauxDepot implements ContactRepository {
  final bool echec;
  FauxDepot({this.echec = false});

  @override
  Future<List<Contact>> lister() async {
    if (echec) throw Exception('Serveur injoignable');
    return [
      const Contact(id: 1, nom: 'Ali', prenom: 'S', telephone: '98'),
    ];
  }

  @override
  Future<Contact> ajouter(Contact c) async {
    if (echec) throw Exception('Serveur injoignable');
    return c.copyWith(id: 2);
  }

  @override
  Future<Contact> modifier(Contact c) async => c;

  @override
  Future<void> supprimer(int id) async {}
}

void main() {
  test('téléphone valide', () {
    expect(telephone('98123456'), isNull);
  });

  test('téléphone invalide', () {
    expect(telephone('98a'), 'Numéro invalide');
    expect(telephone('981'), 'Numéro invalide');
  });

  test('chercher trouve par nom et ignore la casse', () {
    const liste = [
      Contact(nom: 'Trabelsi', prenom: 'Sami', telephone: '98123456'),
    ];
    expect(chercher(liste, 'tra'), hasLength(1));
    expect(chercher(liste, 'SAMI'), isNotEmpty);
  });

  testWidgets('ContactCard affiche nomComplet et téléphone', (tester) async {
    const c = Contact(nom: 'Ali', prenom: 'Sami', telephone: '98123456');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ContactCard(contact: c))),
    );
    expect(find.text('Sami Ali'), findsOneWidget);
    expect(find.text('98123456'), findsOneWidget);
  });

  testWidgets('HomeScreen affiche les contacts depuis InMemoryRepository', (tester) async {
    final repo = InMemoryRepository();
    await repo.ajouter(
      const Contact(nom: 'Ali', prenom: 'Sami', telephone: '98123456'),
    );

    final model = ContactsModel(repo);
    await model.charger();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeModel>(create: (_) => ThemeModel()),
          ChangeNotifierProvider<ContactsModel>.value(value: model),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            '/': (_) => const HomeScreen(),
            '/add': (_) => const AddContactScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sami Ali'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter un contact'), findsOneWidget);
  });

  testWidgets('FauxDepot en échec affiche le message erreur', (tester) async {
    final model = ContactsModel(FauxDepot(echec: true));
    await model.charger();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeModel>(create: (_) => ThemeModel()),
          ChangeNotifierProvider<ContactsModel>.value(value: model),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Serveur injoignable'), findsOneWidget);
  });
}
