# Contacts App (Flutter + FastAPI + SQLite)

Application de gestion de contacts réalisée selon l'architecture complète du cours **Flutter, de la première interface à l'API REST**.

## Architecture du projet

```
mon_repertoire/
├── backend/
│   ├── main.py              # API REST FastAPI (/login, /register, /personnes) + JWT
│   ├── models.py            # Modèles SQLAlchemy (Person, User) et schémas Pydantic
│   ├── database.py          # Connexion SQLite contacts.db via SQLAlchemy
│   ├── security.py          # Hachage bcrypt et génération/vérification JWT
│   └── requirements.txt
├── lib/
│   ├── main.dart            # MultiProvider, ContactsApp, thème, l10n, routes nommées
│   ├── l10n/                # Traductions FR / AR (app_fr.arb, app_ar.arb)
│   ├── theme/app_theme.dart # ThemeData clair / sombre (ColorScheme.fromSeed)
│   ├── models/contact.dart  # Modèle Contact (fromJson, toJson, copyWith, chercher)
│   ├── providers/contacts_model.dart # ContactsModel & ThemeModel (ChangeNotifier)
│   ├── services/
│   │   ├── contact_repository.dart # Contrat abstrait + InMemoryRepository
│   │   ├── database_helper.dart    # openDb() SQLite
│   │   ├── sqlite_repository.dart  # Implémentation SQLite (sqflite)
│   │   ├── rest_repository.dart    # Implémentation API REST FastAPI (http + JWT)
│   │   └── auth_service.dart       # Authentification JWT + flutter_secure_storage
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── home_screen.dart
│   │   ├── add_contact_screen.dart
│   │   └── detail_screen.dart
│   └── widgets/contact_card.dart
└── test/app_test.dart       # Tests unitaires et de widgets
```

## Lancement

### 1. Backend FastAPI
```bash
cd backend
pip install -r requirements.txt
python main.py
```
Documentation interactive Swagger : `http://localhost:8000/docs`

### 2. Application Flutter
```bash
flutter pub get
flutter gen-l10n
flutter run -d chrome
```

### Compte par défaut
- **Email** : `admin@email.com`
- **Mot de passe** : `password123`

### Tests
```bash
flutter analyze
flutter test
```
