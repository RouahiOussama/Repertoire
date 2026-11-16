import 'package:flutter_test/flutter_test.dart';

import 'package:mon_repertoire/main.dart';

void main() {
  testWidgets('Test de chargement de l\'écran de connexion', (WidgetTester tester) async {
    // Construire et afficher l'application
    await tester.pumpWidget(const MyApp());

    // Vérifier la présence des éléments de l'écran de connexion
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
  });
}
