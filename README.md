# TP2 - Application de Streaming de Séries Télévisées

Une application mobile Flutter permettant aux utilisateurs de découvrir, gérer et regarder des épisodes de séries télévisées. L'application offre une expérience utilisateur complète avec authentification, favoris, historique de lecture et lecture d'épisodes.

## Table des matières

- [Fonctionnalités](#-fonctionnalités)
- [Architecture](#-architecture)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Utilisation](#-utilisation)
- [Structure du Projet](#-structure-du-projet)
- [Dépendances](#-dépendances)
- [API Backend](#-api-backend)

## Fonctionnalités

### Authentification & Compte Utilisateur
- **Inscription** : Créer un nouveau compte utilisateur
- **Connexion** : S'authentifier avec ses identifiants
- **Persistance de session** : Maintien automatique de la session utilisateur
- **Gestion de profil** : Accès à l'interface utilisateur

### Découverte de Contenu
- **Catalogue de séries** : Consulter la liste complète des séries disponibles
- **Details détaillés** : Informations complètes sur chaque série (synopsis, studios, seasons)
- **Filtrage par studio** : Parcourir les séries par studio producteur
- **Gestion des saisons** : Exploration des saisons et épisodes de chaque série

### Gestion du Contenu Personnel
- **Favoris** : Ajouter/retirer des séries dans les favoris
- **Historique de lecture** : Suivi automatique des épisodes regardés
- **Accès rapide** : Consulter les séries favorites et l'historique depuis le menu

### Lecteur Multimédia
- **Lecture d'épisodes** : Player intégré pour regarder les épisodes
- **Gestion de la lecture** : Contrôles standard (play, pause, etc.)
- **Support audio** : Via la librairie `audioplayers`

## Architecture

### Modèle MVVM avec Provider
L'application utilise le pattern **MVVM** (Model-View-ViewModel) combiné avec **Provider** pour la gestion d'état :

```
┌─────────────────────────┐
│      Pages (UI)         │
│  - Home                 │
│  - Details              │
│  - Login/Signup         │
│  - Favorites            │
│  - History              │
└────────────┬────────────┘
             │
┌────────────▼────────────┐
│   Services (ViewModels) │
│  - AuthModel            │
│  - HistoryModel         │
│  - ApiService           │
└────────────┬────────────┘
             │
┌────────────▼────────────┐
│  Models (Data Objects)  │
│  - TvShow               │
│  - Episode              │
│  - DetailedTvShow       │
│  - Studio               │
│  - Season               │
└─────────────────────────┘
```

### Flux de Données
1. **UI (Pages)** → Affiche les données du Provider
2. **Provider (Services)** → Gère l'état et les appels API
3. **Models** → Structures de données sérialisées

## Prérequis

- **Flutter SDK** : ^3.9.2 ou supérieur
- **Dart SDK** : Inclus avec Flutter
- **Émulateur/Appareil** : Android, iOS, Windows, Linux ou Web
- **Connexion Internet** : Pour accéder à l'API backend

### Vérifier l'installation
```bash
flutter doctor
```

## Installation

### 1. Cloner le repository
```bash
git clone <repository-url>
cd tp2
```

### 2. Récupérer les dépendances
```bash
flutter pub get
```

### 3. Générer les fichiers de configuration
```bash
flutter pub get
```

## Utilisation

### Démarrer l'application

#### Sur Android
```bash
flutter run -d android
```

#### Sur iOS
```bash
flutter run -d ios
```

#### Sur Web
```bash
flutter run -d chrome
```

#### Sur Windows/Linux
```bash
flutter run -d windows
# ou
flutter run -d linux
```

#### Automatique (sélection intelligente)
```bash
flutter run
```

### Premier lancement
1. **Créer un compte** : Accédez à la page d'inscription
2. **Se connecter** : Utilisez vos identifiants
3. **Explorer** : Parcourez le catalogue de séries
4. **Ajouter aux favoris** : Cliquez sur le bouton cœur
5. **Regarder** : Sélectionnez un épisode pour le lire

## Structure du Projet

```
lib/
├── main.dart                    # Point d'entrée de l'application
├── models/                      # Modèles de données
│   ├── tvshow.dart             # Modèle TvShow
│   ├── detailed_tvshow.dart    # Détails complets d'une série
│   ├── episode.dart            # Modèle Episode
│   ├── season.dart             # Modèle Season
│   ├── season_info.dart        # Informations de saison
│   ├── studio.dart             # Modèle Studio
│   └── role.dart               # Modèle Role (acteurs)
├── pages/                       # Écrans de l'application
│   ├── home.dart               # Page d'accueil
│   ├── login.dart              # Écran de connexion
│   ├── signup.dart             # Écran d'inscription
│   ├── details.dart            # Détails d'une série
│   ├── season_page.dart        # Page des saisons
│   ├── jouer_episode.dart      # Lecteur d'épisode
│   ├── favorites.dart          # Gestion des favoris
│   ├── history.dart            # Historique de lecture
│   └── maindrawer.dart         # Menu de navigation
└── services/                    # Services et ViewModels
    ├── api_service.dart        # Service d'API
    ├── auth_model.dart         # Gestion de l'authentification
    └── history_model.dart      # Gestion de l'historique
```

## Dépendances

| Paquet | Version | Utilité |
|--------|---------|---------|
| **flutter** | - | Framework mobile |
| **http** | ^0.13.6 | Requêtes HTTP vers l'API |
| **shared_preferences** | ^2.1.1 | Stockage local (tokens, données utilisateur) |
| **audioplayers** | ^5.2.1 | Lecteur audio/vidéo intégré |
| **provider** | ^6.1.2 | Gestion d'état réactive |
| **flutter_lints** | ^5.0.0 | Analyse de code (dev) |

### Installation des dépendances
```bash
flutter pub get
```

## API Backend

L'application communique avec l'API backend hébergée sur :
```
https://tvshowdbapi.herokuapp.com
```

### Endpoints Principaux

#### Séries
- `GET /tvshows` - Liste de toutes les séries
- `GET /tvshow?tvshowId={id}` - Détails complets d'une série

#### Studios
- `GET /studios` - Liste de tous les studios

#### Authentification
- `POST /login` - Connexion utilisateur
- `POST /signup` - Inscription nouveau utilisateur

### Authentification
Les requêtes authentifiées utilisent le header :
```
Authorization: Bearer {authToken}
```

## Gestion de la Session

### AuthModel
- Stocke le token d'authentification dans `shared_preferences`
- Restaure automatiquement la session au lancement
- Gère les états de connexion/déconnexion

### HistoryModel
- Enregistre les épisodes regardés
- Persiste les données en local
- Permet de consulter l'historique personnel

## Thème & Design

L'application utilise **Material Design 3** avec :
- Couleur primaire : Deep Purple
- Responsivité adaptée à tous les appareils
- Interfaces intuitives et modernes

## Développement

### Ajouter une nouvelle fonctionnalité

1. **Créer un modèle** : `lib/models/mon_modele.dart`
2. **Ajouter un endpoint API** : Mettre à jour `lib/services/api_service.dart`
3. **Créer un ViewModel** : `lib/services/mon_model.dart` (si nécessaire)
4. **Créer une page UI** : `lib/pages/ma_page.dart`
5. **Connecter le Provider** : Ajouter dans `main.dart`

### Format de code
```bash
flutter format lib/
```

### Analyse de code
```bash
flutter analyze
```

## Compatibilité

- Android 5.0+
- iOS 11.0+
- Windows 10+
- Linux (Ubuntu 20.04+)
- Web (Chrome, Firefox, Safari)

## Notes

- Assurez-vous que la connexion Internet est disponible
- Les données de session sont persistées en local
- L'historique est stocké sur l'appareil
- Les favoris sont synchronisés avec le serveur lors de la connexion

## Auteur

Projet développé comme travail pratique Flutter.

## Licence

Ce projet est fourni à titre éducatif.
