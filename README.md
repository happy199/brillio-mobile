# Brillio Mobile - Application Flutter

Application mobile d'orientation pour jeunes africains.

## Prérequis

- Flutter SDK >= 3.16.0
- Dart >= 3.2.0
- Android Studio / Xcode
- Un émulateur ou appareil physique

## Installation

### 1. Vérifier l'installation Flutter

```bash
flutter doctor
```

### 2. Installer les dépendances

```bash
cd brillio-mobile
flutter pub get
```

### 3. Configurer l'URL de l'API

Éditer `lib/core/constants/api_constants.dart` :

```dart
// Pour Android Emulator
static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

// Pour iOS Simulator
static const String baseUrl = 'http://localhost:8000/api/v1';

// Pour appareil physique (remplacer par l'IP de votre machine)
static const String baseUrl = 'http://192.168.1.X:8000/api/v1';

// Pour production
static const String baseUrl = 'https://api.brillio.com/api/v1';
```

### 4. Lancer l'application

```bash
# Mode debug
flutter run

# Mode release (Android)
flutter run --release
```

## Structure du projet

```
brillio-mobile/
├── lib/
│   ├── core/
│   │   ├── constants/           # Constantes (API, app)
│   │   ├── theme/               # Thème et styles
│   │   └── utils/               # Utilitaires
│   ├── data/
│   │   ├── models/              # Modèles de données
│   │   ├── repositories/        # Repositories (accès données)
│   │   └── services/            # Services (API, storage)
│   ├── domain/
│   │   └── entities/            # Entités métier
│   ├── presentation/
│   │   ├── pages/               # Pages/Écrans
│   │   │   ├── auth/            # Connexion, inscription
│   │   │   ├── chat/            # Chatbot IA
│   │   │   ├── mentors/         # Liste et détail mentors
│   │   │   ├── personality/     # Test de personnalité
│   │   │   ├── profile/         # Profil utilisateur
│   │   │   └── documents/       # Documents académiques
│   │   ├── providers/           # State management (Provider)
│   │   └── widgets/             # Widgets réutilisables
│   └── main.dart                # Point d'entrée
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
├── android/
├── ios/
└── pubspec.yaml
```

## Architecture

L'application suit une architecture **Clean Architecture** simplifiée :

- **Presentation** : UI (pages, widgets) et state management (Provider)
- **Data** : Modèles, repositories, services API
- **Domain** : Entités métier (optionnel pour MVP)

### State Management

Utilisation de **Provider** pour la gestion d'état :

- `AuthProvider` : Authentification et utilisateur courant
- `ChatProvider` : Conversations et messages du chatbot
- (Autres providers pour personnalité, mentors, etc.)

## Fonctionnalités

### 1. Authentification
- Inscription (jeune ou mentor)
- Connexion
- Gestion du profil
- Upload photo de profil

### 2. Test de personnalité
- 20 questions MBTI
- Calcul automatique du type (INTJ, ENFP, etc.)
- Affichage détaillé des résultats

### 3. Chatbot IA
- Interface de chat intuitive
- Historique des conversations
- Réponses personnalisées selon le profil

### 4. Bibliothèque de mentors
- Liste avec filtres (spécialisation, pays)
- Détail du parcours (timeline)
- Lien vers LinkedIn

### 5. Documents académiques (Jeunes)
- Upload de bulletins, diplômes
- Visualisation des documents

### 6. Profil mentor (Mentors)
- Création du profil professionnel
- Ajout des étapes de parcours
- Publication du profil

## Build

### Android APK

```bash
# APK debug
flutter build apk --debug

# APK release
flutter build apk --release

# App Bundle (pour Play Store)
flutter build appbundle --release
```

L'APK se trouve dans `build/app/outputs/flutter-apk/`

### iOS

```bash
# Ouvrir dans Xcode
open ios/Runner.xcworkspace

# Build
flutter build ios --release
```

## Packages utilisés

| Package | Usage |
|---------|-------|
| `provider` | State management |
| `http` / `dio` | Requêtes API |
| `flutter_secure_storage` | Stockage sécurisé (token) |
| `shared_preferences` | Stockage local |
| `image_picker` | Sélection photo |
| `file_picker` | Sélection documents |
| `cached_network_image` | Cache images |
| `timeline_tile` | Affichage roadmap |

## Configuration Android

Le fichier `android/app/src/main/AndroidManifest.xml` doit contenir :

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

## Configuration iOS

Le fichier `ios/Runner/Info.plist` doit contenir :

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Pour choisir une photo de profil</string>
<key>NSCameraUsageDescription</key>
<string>Pour prendre une photo de profil</string>
```

## Tests

```bash
# Tests unitaires
flutter test

# Tests avec couverture
flutter test --coverage
```

## Troubleshooting

### Erreur de connexion à l'API

1. Vérifier que le backend Laravel est lancé
2. Vérifier l'URL dans `api_constants.dart`
3. Pour Android, utiliser `10.0.2.2` (localhost de l'émulateur)

### Erreur de build

```bash
flutter clean
flutter pub get
flutter run
```

### Problèmes de cache

```bash
flutter pub cache repair
```

## License

Propriétaire - Tous droits réservés.
