// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get titre => 'Liste des Contacts';

  @override
  String get contacts => 'Contacts';

  @override
  String get ajouter => 'Ajouter un contact';

  @override
  String get modifierContact => 'Modifier le contact';

  @override
  String nb(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n contacts',
      one: '1 contact',
      zero: 'Aucun contact',
    );
    return '$_temp0';
  }

  @override
  String get aucunContact => 'Aucun contact trouvé';

  @override
  String get connexion => 'Connexion';

  @override
  String get inscription => 'Inscription';

  @override
  String get email => 'Email';

  @override
  String get motDePasse => 'Mot de passe';

  @override
  String get confirmerMotDePasse => 'Confirmer le mot de passe';

  @override
  String get seConnecter => 'Se connecter';

  @override
  String get creerCompte => 'Créer un compte';

  @override
  String get dejaCompte => 'Déjà un compte ? Se connecter';

  @override
  String get ou => 'Ou';

  @override
  String get rechercher => 'Rechercher un contact...';

  @override
  String get prenom => 'Prénom';

  @override
  String get nom => 'Nom';

  @override
  String get telephone => 'Téléphone';

  @override
  String get obligatoire => 'Obligatoire';

  @override
  String get numeroInvalide => 'Numéro invalide';

  @override
  String get enregistrer => 'Enregistrer';

  @override
  String get confirmation => 'Confirmation';

  @override
  String get supprimerQuestion => 'Voulez-vous supprimer ce contact ?';

  @override
  String get annuler => 'Annuler';

  @override
  String get supprimer => 'Supprimer';

  @override
  String get contactSupprime => 'Contact supprimé';

  @override
  String get detail => 'Détail';

  @override
  String get appeler => 'Appeler';

  @override
  String get deconnexion => 'Déconnexion';

  @override
  String get themeSombre => 'Thème sombre';

  @override
  String get langue => 'AR / FR';

  @override
  String get erreur => 'Erreur';
}
