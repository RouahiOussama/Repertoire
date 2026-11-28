// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get titre => 'قائمة جهات الاتصال';

  @override
  String get contacts => 'جهات الاتصال';

  @override
  String get ajouter => 'إضافة جهة اتصال';

  @override
  String get modifierContact => 'تعديل جهة الاتصال';

  @override
  String nb(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n جهات اتصال',
      one: 'جهة اتصال واحدة',
      zero: 'لا توجد جهات اتصال',
    );
    return '$_temp0';
  }

  @override
  String get aucunContact => 'لم يتم العثور على جهات اتصال';

  @override
  String get connexion => 'تسجيل الدخول';

  @override
  String get inscription => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get motDePasse => 'كلمة المرور';

  @override
  String get confirmerMotDePasse => 'تأكيد كلمة المرور';

  @override
  String get seConnecter => 'دخول';

  @override
  String get creerCompte => 'إنشاء حساب جديد';

  @override
  String get dejaCompte => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get ou => 'أو';

  @override
  String get rechercher => 'البحث عن جهة اتصال...';

  @override
  String get prenom => 'الاسم';

  @override
  String get nom => 'اللقب';

  @override
  String get telephone => 'الهاتف';

  @override
  String get obligatoire => 'إلزامي';

  @override
  String get numeroInvalide => 'رقم غير صالح';

  @override
  String get enregistrer => 'حفظ';

  @override
  String get confirmation => 'تأكيد';

  @override
  String get supprimerQuestion => 'هل تريد حذف جهة الاتصال هذه؟';

  @override
  String get annuler => 'إلغاء';

  @override
  String get supprimer => 'حذف';

  @override
  String get contactSupprime => 'تم حذف جهة الاتصال';

  @override
  String get detail => 'التفاصيل';

  @override
  String get appeler => 'اتصال';

  @override
  String get deconnexion => 'تسجيل الخروج';

  @override
  String get themeSombre => 'الوضع الداكن';

  @override
  String get langue => 'FR / عربي';

  @override
  String get erreur => 'خطأ';
}
