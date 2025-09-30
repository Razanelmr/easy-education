# Easy Education - Application Mobile de Gestion Pédagogique

## 📱 Vue d'ensemble

Easy Education est une application mobile Flutter complète conçue pour la gestion des documents pédagogiques et le suivi des activités éducatives. L'application utilise Firebase comme backend et supporte trois rôles principaux : enseignants, inspecteurs et directeurs d'établissement.

## 🎯 Fonctionnalités Principales

### Pour les Enseignants
- **Gestion des documents pédagogiques** : Création, modification et organisation des documents
- **Suivi des présences** : Enregistrement et gestion des présences des élèves
- **Gestion des notes** : Saisie et suivi des évaluations
- **Profil personnel** : Gestion des informations personnelles et professionnelles
- **Mode hors ligne** : Travail sans connexion internet avec synchronisation automatique

### Pour les Inspecteurs
- **Supervision des enseignants** : Accès aux données des enseignants de leur zone
- **Rapports d'inspection** : Création et gestion des rapports de visite
- **Statistiques** : Vue d'ensemble des performances par commune
- **Suivi des recommandations** : Monitoring des améliorations suggérées

### Pour les Directeurs
- **Gestion d'établissement** : Vue complète sur leur établissement
- **Supervision des enseignants** : Accès aux données de leur équipe pédagogique
- **Rapports institutionnels** : Génération de rapports d'établissement
- **Coordination** : Interface avec les inspecteurs et l'administration

## 🏗️ Architecture Technique

### Frontend
- **Framework** : Flutter 3.x
- **Gestion d'état** : Riverpod
- **Interface** : Material Design avec thème personnalisé
- **Langues** : Support RTL pour l'arabe

### Backend
- **Base de données** : Firebase Firestore
- **Authentification** : Firebase Auth
- **Stockage** : Firebase Storage
- **Notifications** : Firebase Cloud Messaging

### Fonctionnalités Avancées
- **Mode hors ligne** : SQLite local avec synchronisation
- **Sécurité** : Règles Firebase strictes basées sur les rôles
- **Performance** : Cache intelligent et optimisations
- **Accessibilité** : Support complet pour les utilisateurs malvoyants

## 📁 Structure du Projet

```
easy_education/
├── lib/
│   ├── constants/          # Constantes de l'application
│   ├── models/            # Modèles de données
│   ├── providers/         # Providers Riverpod
│   ├── screens/           # Écrans de l'application
│   │   ├── auth/         # Authentification
│   │   ├── teacher/      # Interface enseignant
│   │   ├── inspector/    # Interface inspecteur
│   │   ├── director/     # Interface directeur
│   │   └── shared/       # Écrans partagés
│   ├── services/         # Services (Firebase, offline, etc.)
│   ├── utils/            # Utilitaires
│   ├── widgets/          # Widgets réutilisables
│   └── main.dart         # Point d'entrée
├── assets/               # Ressources (images, icons, etc.)
├── test_data/           # Données de test générées
├── scripts/             # Scripts utilitaires
├── firestore.rules      # Règles de sécurité Firestore
├── storage.rules        # Règles de sécurité Storage
└── pubspec.yaml         # Dépendances Flutter
```

## 🚀 Installation et Configuration

### Prérequis
- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / VS Code
- Compte Firebase

### Configuration Firebase

1. **Créer un projet Firebase**
   ```bash
   # Installer Firebase CLI
   npm install -g firebase-tools
   
   # Se connecter à Firebase
   firebase login
   
   # Initialiser le projet
   firebase init
   ```

2. **Configurer les services**
   - Activer Authentication (Email/Password)
   - Créer une base Firestore
   - Configurer Storage
   - Ajouter les règles de sécurité

3. **Ajouter les fichiers de configuration**
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

### Installation des dépendances

```bash
# Installer les dépendances Flutter
flutter pub get

# Générer les fichiers de code
flutter packages pub run build_runner build
```

### Données de test

```bash
# Générer les données de test
dart run scripts/generate_test_data.dart

# Importer dans Firebase (manuel via console)
# Ou utiliser les scripts d'import Firebase
```

## 🔧 Configuration de Développement

### Variables d'environnement

Créer un fichier `.env` :
```env
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
FIREBASE_STORAGE_BUCKET=your-project.appspot.com
```

### Mode debug

```bash
# Lancer en mode debug
flutter run

# Avec hot reload
flutter run --hot
```

### Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter drive --target=test_driver/app.dart
```

## 📱 Utilisation de l'Application

### Premier lancement

1. **Sélection du rôle** : Choisir entre enseignant, inspecteur ou directeur
2. **Connexion** : Utiliser les identifiants fournis par l'administration
3. **Configuration du profil** : Compléter les informations personnelles

### Comptes de test

#### Enseignants
- Email : `teacher1@education.dz` - Mot de passe : `password123`
- Email : `teacher2@education.dz` - Mot de passe : `password123`

#### Inspecteurs
- Email : `inspector1@education.dz` - Mot de passe : `password123`
- Email : `inspector2@education.dz` - Mot de passe : `password123`

#### Directeurs
- Email : `director1@education.dz` - Mot de passe : `password123`
- Email : `director2@education.dz` - Mot de passe : `password123`

#### Administrateur
- Email : `admin@education.dz` - Mot de passe : `admin123`

### Fonctionnalités principales

#### Gestion des documents
1. Accéder à l'onglet "Documents"
2. Cliquer sur "+" pour créer un nouveau document
3. Remplir les informations et joindre des fichiers
4. Sauvegarder (fonctionne hors ligne)

#### Suivi des présences
1. Aller dans "Présences"
2. Sélectionner la classe et la date
3. Marquer les présences/absences
4. Ajouter des notes si nécessaire

#### Gestion des notes
1. Accéder à "Notes"
2. Créer une nouvelle évaluation
3. Saisir les notes des élèves
4. Générer des statistiques

## 🔒 Sécurité et Permissions

### Système de rôles

L'application utilise un système de contrôle d'accès basé sur les rôles (RBAC) :

- **Enseignant** : Accès à ses propres données uniquement
- **Inspecteur** : Accès aux enseignants de ses communes
- **Directeur** : Accès aux enseignants de son établissement
- **Administrateur** : Accès complet

### Règles de sécurité

Les règles Firebase garantissent :
- Authentification obligatoire
- Accès limité selon le rôle
- Validation des données
- Audit des actions sensibles

### Protection des données

- Chiffrement en transit (HTTPS/TLS)
- Hachage des mots de passe
- Validation côté serveur
- Logs d'audit complets

## 📊 Monitoring et Analytics

### Métriques suivies
- Nombre d'utilisateurs actifs
- Fréquence d'utilisation par fonctionnalité
- Temps de réponse des opérations
- Taux d'erreur et crashes

### Tableaux de bord
- Console Firebase Analytics
- Rapports d'utilisation hebdomadaires
- Alertes de performance

## 🛠️ Maintenance et Support

### Mises à jour

```bash
# Mettre à jour les dépendances
flutter pub upgrade

# Déployer une nouvelle version
flutter build apk --release
```

### Sauvegarde

- Sauvegarde automatique Firestore
- Export des données utilisateur
- Archivage des documents

### Support utilisateur

- Documentation intégrée à l'app
- FAQ dans les paramètres
- Contact support : support@education.dz

## 🚀 Déploiement

### Build de production

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

### Distribution

- **Android** : Google Play Store ou distribution interne
- **iOS** : App Store ou TestFlight
- **Web** : Déploiement Firebase Hosting

### CI/CD

Configuration GitHub Actions pour :
- Tests automatiques
- Build multi-plateforme
- Déploiement automatique

## 📈 Roadmap

### Version 1.1
- [ ] Notifications push
- [ ] Mode sombre
- [ ] Export PDF des rapports
- [ ] Synchronisation en temps réel

### Version 1.2
- [ ] Chat intégré
- [ ] Calendrier des événements
- [ ] Géolocalisation des visites
- [ ] Reconnaissance vocale

### Version 2.0
- [ ] Intelligence artificielle
- [ ] Analyse prédictive
- [ ] Intégration avec d'autres systèmes
- [ ] API publique

## 🤝 Contribution

### Guidelines

1. Fork le projet
2. Créer une branche feature
3. Commiter les changements
4. Pousser vers la branche
5. Ouvrir une Pull Request

### Standards de code

- Utiliser `dart format` pour le formatage
- Suivre les conventions Dart
- Ajouter des tests pour les nouvelles fonctionnalités
- Documenter les APIs publiques

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 📞 Contact

- **Équipe de développement** : dev@education.dz
- **Support technique** : support@education.dz
- **Documentation** : docs@education.dz

---

**Easy Education** - Simplifier la gestion pédagogique pour un meilleur enseignement 🎓
