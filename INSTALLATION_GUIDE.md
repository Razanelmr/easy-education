# Guide d'Installation - Easy Education

## 🚀 Installation Rapide

### Étape 1 : Prérequis

Assurez-vous d'avoir installé :
- **Flutter SDK 3.0+** : [Installation Flutter](https://docs.flutter.dev/get-started/install)
- **Android Studio** ou **VS Code** avec extensions Flutter/Dart
- **Git** pour le contrôle de version
- **Node.js** pour Firebase CLI

### Étape 2 : Cloner le Projet

```bash
git clone <repository-url>
cd easy_education
```

### Étape 3 : Configuration Firebase

#### 3.1 Créer un Projet Firebase

1. Aller sur [Firebase Console](https://console.firebase.google.com/)
2. Cliquer sur "Ajouter un projet"
3. Nommer le projet "easy-education"
4. Activer Google Analytics (optionnel)

#### 3.2 Configurer Authentication

1. Dans Firebase Console → Authentication
2. Onglet "Sign-in method"
3. Activer "Email/Password"
4. Configurer les domaines autorisés

#### 3.3 Configurer Firestore

1. Dans Firebase Console → Firestore Database
2. Cliquer "Créer une base de données"
3. Choisir "Commencer en mode test"
4. Sélectionner une région proche

#### 3.4 Configurer Storage

1. Dans Firebase Console → Storage
2. Cliquer "Commencer"
3. Choisir "Commencer en mode test"
4. Sélectionner la même région que Firestore

#### 3.5 Ajouter les Applications

**Pour Android :**
1. Cliquer "Ajouter une app" → Android
2. Package name : `com.education.easy_education`
3. Télécharger `google-services.json`
4. Placer dans `android/app/`

**Pour iOS :**
1. Cliquer "Ajouter une app" → iOS
2. Bundle ID : `com.education.easyEducation`
3. Télécharger `GoogleService-Info.plist`
4. Placer dans `ios/Runner/`

### Étape 4 : Installation des Dépendances

```bash
# Installer les dépendances Flutter
flutter pub get

# Vérifier la configuration
flutter doctor
```

### Étape 5 : Configuration des Règles de Sécurité

#### 5.1 Règles Firestore

```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter
firebase login

# Initialiser dans le projet
firebase init firestore

# Déployer les règles
firebase deploy --only firestore:rules
```

#### 5.2 Règles Storage

```bash
# Déployer les règles Storage
firebase deploy --only storage
```

### Étape 6 : Données de Test

```bash
# Générer les données de test
dart run scripts/generate_test_data.dart

# Les fichiers JSON seront créés dans test_data/
# Importer manuellement via Firebase Console
```

### Étape 7 : Lancement de l'Application

```bash
# Vérifier les appareils connectés
flutter devices

# Lancer en mode debug
flutter run

# Ou spécifier un appareil
flutter run -d <device-id>
```

## 🔧 Configuration Avancée

### Variables d'Environnement

Créer `.env` à la racine :
```env
FIREBASE_PROJECT_ID=easy-education-xxxxx
FIREBASE_API_KEY=your-api-key
FIREBASE_AUTH_DOMAIN=easy-education-xxxxx.firebaseapp.com
FIREBASE_STORAGE_BUCKET=easy-education-xxxxx.appspot.com
FIREBASE_MESSAGING_SENDER_ID=123456789
FIREBASE_APP_ID=1:123456789:android:xxxxx
```

### Configuration Android

Dans `android/app/build.gradle` :
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.education.easy_education"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
}
```

### Configuration iOS

Dans `ios/Runner/Info.plist` :
```xml
<key>CFBundleDisplayName</key>
<string>Easy Education</string>
<key>CFBundleIdentifier</key>
<string>com.education.easyEducation</string>
```

## 🧪 Tests et Validation

### Tests Unitaires

```bash
# Lancer tous les tests
flutter test

# Tests avec couverture
flutter test --coverage
```

### Tests d'Intégration

```bash
# Lancer les tests d'intégration
flutter drive --target=test_driver/app.dart
```

### Validation Firebase

```bash
# Tester les règles Firestore
firebase emulators:start --only firestore
npm run test:firestore

# Tester les règles Storage
firebase emulators:start --only storage
npm run test:storage
```

## 📱 Build de Production

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommandé pour Play Store)
flutter build appbundle --release

# Les fichiers seront dans build/app/outputs/
```

### iOS

```bash
# Build iOS
flutter build ios --release

# Ouvrir dans Xcode pour signature et distribution
open ios/Runner.xcworkspace
```

## 🚨 Résolution de Problèmes

### Problèmes Courants

#### 1. Erreur "google-services.json not found"
```bash
# Vérifier l'emplacement du fichier
ls android/app/google-services.json

# Si absent, télécharger depuis Firebase Console
```

#### 2. Erreur de dépendances
```bash
# Nettoyer et réinstaller
flutter clean
flutter pub get
```

#### 3. Problème de build Android
```bash
# Nettoyer le build Android
cd android
./gradlew clean
cd ..
flutter build apk
```

#### 4. Erreur Firebase
```bash
# Vérifier la configuration
flutter doctor
firebase projects:list
```

### Logs de Debug

```bash
# Logs détaillés
flutter run --verbose

# Logs Firebase
firebase debug
```

## 📋 Checklist de Déploiement

### Avant le Déploiement

- [ ] Tests unitaires passent
- [ ] Tests d'intégration passent
- [ ] Règles Firebase déployées
- [ ] Données de test importées
- [ ] Configuration de production validée
- [ ] Icônes et splash screen configurés
- [ ] Permissions Android/iOS configurées

### Déploiement Android

- [ ] Keystore configuré
- [ ] Version code incrémenté
- [ ] Build bundle généré
- [ ] Test sur différents appareils
- [ ] Upload sur Play Console

### Déploiement iOS

- [ ] Certificats Apple configurés
- [ ] Version CFBundleVersion incrémentée
- [ ] Build archive créé
- [ ] Test sur différents appareils
- [ ] Upload sur App Store Connect

## 🔄 Mise à Jour

### Mise à Jour Flutter

```bash
# Mettre à jour Flutter
flutter upgrade

# Mettre à jour les dépendances
flutter pub upgrade
```

### Mise à Jour Firebase

```bash
# Mettre à jour Firebase CLI
npm update -g firebase-tools

# Mettre à jour les règles
firebase deploy
```

## 📞 Support

En cas de problème :

1. **Documentation** : Consulter ce guide et le README
2. **Issues** : Vérifier les issues GitHub existantes
3. **Community** : Flutter/Firebase communities
4. **Contact** : dev@education.dz

---

**Bonne installation ! 🎉**
