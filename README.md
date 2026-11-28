# Répertoire de Contacts (Flutter + FastAPI)

Application mobile de gestion de contacts connectée à une API REST FastAPI, avec authentification JWT, mode hors ligne SQLite et interface multilingue (FR / AR).

---

## Arborescence du projet

```text
mon_repertoire/
├── backend/
│   ├── main.py                  # API REST FastAPI (/login, /register, /personnes) + JWT
│   ├── models.py                # Modèles SQLAlchemy (User, Person) et schémas Pydantic
│   ├── database.py              # Connexions SQLite séparées (users.db & contacts.db)
│   ├── security.py              # Hachage bcrypt et génération/vérification JWT
│   └── requirements.txt         # Dépendances Python
├── mobile/
│   ├── lib/
│   │   ├── main.dart            # Point d'entrée, MultiProvider, thème, routes, l10n
│   │   ├── l10n/                # Traductions Français / Arabe (app_fr.arb, app_ar.arb)
│   │   ├── theme/app_theme.dart # Thème bleu clair et sombre
│   │   ├── models/contact.dart  # Modèle Contact (fromJson, toJson, copyWith, chercher)
│   │   ├── providers/contacts_model.dart # Gestion d'état (ContactsModel & ThemeModel)
│   │   ├── services/
│   │   │   ├── contact_repository.dart # Contrat abstrait + InMemoryRepository
│   │   │   ├── rest_repository.dart    # Appels HTTP vers FastAPI avec JWT
│   │   │   ├── sqlite_repository.dart  # Stockage local SQLite filtré par utilisateur
│   │   │   ├── database_helper.dart    # Initialisation users.db et contacts.db
│   │   │   └── auth_service.dart       # Connexion, inscription, déconnexion sécurisée
│   │   ├── screens/
│   │   │   ├── login_screen.dart       # Écran de connexion
│   │   │   ├── signup_screen.dart      # Écran d'inscription
│   │   │   ├── home_screen.dart        # Liste des contacts, recherche, suppression
│   │   │   ├── add_contact_screen.dart # Formulaire d'ajout et de modification
│   │   │   └── detail_screen.dart      # Fiche détaillée du contact
│   │   └── widgets/contact_card.dart   # Carte contact réutilisable
│   ├── test/app_test.dart       # Tests unitaires et tests de widgets
│   └── pubspec.yaml             # Dépendances Flutter
└── README.md
```

---

## Installation et exécution

### Backend (FastAPI)

```bash
# Backend
cd backend
pip install -r requirements.txt
python main.py   # voir /docs
```

La documentation interactive Swagger est accessible sur : `http://localhost:8000/docs`

### Mobile (Flutter)

```bash
# Mobile
cd mobile
flutter pub get
flutter run
```

*(Pour lancer sur navigateur Web : `flutter run -d chrome`)*

### Compte de test par défaut

- **Email** : `admin@email.com`
- **Mot de passe** : `password123`

### Tests et analyse statique

```bash
cd mobile
flutter analyze
flutter test
```

---

## Captures d'écran

> Placez vos captures d'écran dans un dossier `screenshots/` à la racine et liez-les ci-dessous avant votre soutenance :

| Écran | Aperçu |
| --- | --- |
| Connexion & Inscription | *(Ajouter `screenshots/login.png`)* |
| Liste des contacts (thème clair / sombre) | *(Ajouter `screenshots/home.png`)* |
| Ajout / Modification d'un contact | *(Ajouter `screenshots/add_contact.png`)* |
| Détail d'un contact & Swagger `/docs` | *(Ajouter `screenshots/detail_swagger.png`)* |

---

## Choix techniques

- **Frontend — Flutter & Provider** : Interface multiplateforme (Android / Web / Desktop) avec séparation claire entre écrans (`screens/`), logique d'état (`providers/`) et accès aux données (`services/`).
- **Backend — FastAPI & SQLAlchemy** : API REST rapide avec validation automatique des données via **Pydantic** et documentation OpenAPI générée sur `/docs`.
- **Séparation des bases de données (`users.db` & `contacts.db`)** : Les comptes utilisateurs et les contacts sont isolés dans deux bases SQLite distinctes, et chaque contact est rattaché à son propriétaire (`owner_username`).
- **Sécurité — JWT & bcrypt** : Les mots de passe sont hachés avec **bcrypt** (jamais stockés en clair) et chaque requête `/personnes` est protégée par un jeton **JWT** stocké côté mobile via `flutter_secure_storage`.
- **Mode hors ligne (Offline-first fallback)** : En cas d'indisponibilité du serveur FastAPI, l'application bascule automatiquement sur la base **SQLite** locale (`sqflite`) tout en conservant l'isolation par utilisateur.
- **Thème & Internationalisation** : Thème clair/sombre persistant (`SharedPreferences`) et support bilingue Français / Arabe (`flutter_localizations`).
