# Configuration de Sécurité Firebase - Easy Education

## Vue d'ensemble

Ce document décrit la configuration de sécurité mise en place pour l'application Easy Education, incluant les règles Firestore et Storage, ainsi que les bonnes pratiques de sécurité.

## Architecture de Sécurité

### Rôles et Permissions

L'application utilise un système de contrôle d'accès basé sur les rôles (RBAC) avec quatre niveaux :

1. **Enseignant (teacher)** - Accès limité à ses propres données
2. **Inspecteur (inspector)** - Accès aux données des enseignants de ses communes
3. **Directeur (director)** - Accès aux données des enseignants de son établissement
4. **Administrateur (admin)** - Accès complet à toutes les données

### Principe de Moindre Privilège

Chaque utilisateur n'a accès qu'aux données strictement nécessaires à son rôle :

- **Lecture** : Limitée selon la hiérarchie et la zone géographique
- **Écriture** : Encore plus restrictive, principalement pour ses propres données
- **Suppression** : Très limitée, principalement pour les administrateurs

## Règles Firestore

### Collections Principales

#### 1. Users Collection (`/users/{userId}`)

**Lecture :**
- Utilisateurs : leurs propres données
- Inspecteurs : enseignants de leurs communes
- Directeurs : enseignants de leur établissement
- Administrateurs : tous les utilisateurs

**Écriture :**
- Utilisateurs : mise à jour de leurs données (sauf rôle et numéro d'employé)
- Administrateurs : création/modification complète

#### 2. Pedagogical Documents (`/pedagogical_documents/{documentId}`)

**Lecture :**
- Enseignants : leurs propres documents
- Inspecteurs : documents des enseignants de leurs communes
- Directeurs : documents des enseignants de leur établissement
- Administrateurs : tous les documents

**Écriture :**
- Enseignants : création/modification de leurs documents
- Administrateurs : tous les documents

#### 3. Attendance Records (`/attendance/{attendanceId}`)

**Lecture/Écriture :** Même logique que les documents pédagogiques

#### 4. Inspection Reports (`/inspection_reports/{reportId}`)

**Lecture :**
- Enseignants : rapports les concernant
- Inspecteurs : leurs rapports et ceux de leur zone
- Directeurs : rapports des enseignants de leur établissement
- Administrateurs : tous les rapports

**Écriture :**
- Inspecteurs : leurs propres rapports
- Administrateurs : tous les rapports

### Fonctions de Sécurité

```javascript
// Vérification d'authentification
function isAuthenticated() {
  return request.auth != null;
}

// Récupération du rôle utilisateur
function getUserRole() {
  return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
}

// Vérification d'accès aux données d'enseignant
function canAccessTeacherData(teacherData) {
  // Logique complexe basée sur le rôle et la zone géographique
}
```

## Règles Storage

### Structure des Fichiers

```
/profile_images/{userId}/{fileName}
/pedagogical_documents/{teacherId}/{documentId}/{fileName}
/inspection_reports/{inspectorId}/{reportId}/{fileName}
/establishments/{establishmentId}/{fileName}
/system/{fileName}
/temp_uploads/{userId}/{fileName}
/archives/{year}/{category}/{fileName}
```

### Restrictions de Fichiers

**Types autorisés :**
- Images : `image/*`
- Documents : PDF, Word, Excel, PowerPoint
- Texte : `text/plain`

**Tailles limites :**
- Images de profil : 5 MB
- Documents généraux : 50 MB

### Permissions Storage

**Images de profil :**
- Lecture : Tous les utilisateurs authentifiés
- Écriture : Propriétaire uniquement
- Suppression : Propriétaire + administrateurs

**Documents pédagogiques :**
- Lecture : Selon hiérarchie (même logique que Firestore)
- Écriture : Enseignant propriétaire + administrateurs
- Suppression : Enseignant propriétaire + administrateurs

## Mesures de Sécurité Additionnelles

### 1. Validation des Données

```dart
// Validation côté client avant envoi
bool validateDocumentData(Map<String, dynamic> data) {
  return data.containsKey('title') && 
         data['title'].toString().isNotEmpty &&
         data.containsKey('type') &&
         AppConstants.documentTypes.contains(data['type']);
}
```

### 2. Chiffrement des Données Sensibles

- Mots de passe : Hachage avec Firebase Auth
- Données personnelles : Chiffrement AES-256 pour les champs sensibles
- Communications : HTTPS/TLS obligatoire

### 3. Audit et Logging

```dart
// Enregistrement des actions sensibles
Future<void> logUserAction(String action, Map<String, dynamic> details) async {
  await FirebaseFirestore.instance.collection('audit_logs').add({
    'userId': FirebaseAuth.instance.currentUser?.uid,
    'action': action,
    'details': details,
    'timestamp': FieldValue.serverTimestamp(),
    'ipAddress': await getClientIP(),
  });
}
```

### 4. Protection contre les Attaques

**Rate Limiting :**
- Limitation des requêtes par utilisateur
- Quotas de stockage par rôle

**Injection Prevention :**
- Validation stricte des entrées
- Utilisation de requêtes paramétrées

**XSS Protection :**
- Sanitisation des données d'entrée
- Validation côté serveur

## Configuration de Déploiement

### 1. Variables d'Environnement

```bash
# Production
FIREBASE_PROJECT_ID=easy-education-prod
FIREBASE_API_KEY=your-api-key
FIREBASE_AUTH_DOMAIN=easy-education-prod.firebaseapp.com

# Development
FIREBASE_PROJECT_ID=easy-education-dev
FIREBASE_API_KEY=your-dev-api-key
FIREBASE_AUTH_DOMAIN=easy-education-dev.firebaseapp.com
```

### 2. Déploiement des Règles

```bash
# Déployer les règles Firestore
firebase deploy --only firestore:rules

# Déployer les règles Storage
firebase deploy --only storage

# Déployer tout
firebase deploy
```

### 3. Tests de Sécurité

```bash
# Tester les règles Firestore
firebase emulators:start --only firestore
npm run test:security

# Tester les règles Storage
firebase emulators:start --only storage
npm run test:storage-security
```

## Monitoring et Alertes

### 1. Métriques de Sécurité

- Tentatives d'accès non autorisé
- Échecs d'authentification répétés
- Uploads de fichiers suspects
- Modifications de données sensibles

### 2. Alertes Automatiques

```dart
// Alerte en cas d'activité suspecte
Future<void> checkSuspiciousActivity(String userId) async {
  final recentActions = await getRecentUserActions(userId);
  
  if (recentActions.length > 100) { // Trop d'actions
    await sendSecurityAlert('High activity detected for user $userId');
  }
}
```

### 3. Rapports de Sécurité

- Rapport hebdomadaire des accès
- Analyse des patterns d'utilisation
- Détection d'anomalies

## Bonnes Pratiques

### 1. Développement

- Toujours tester les règles en local
- Utiliser des environnements séparés (dev/staging/prod)
- Révision de code obligatoire pour les changements de sécurité

### 2. Maintenance

- Mise à jour régulière des dépendances
- Audit de sécurité trimestriel
- Formation continue de l'équipe

### 3. Utilisateurs

- Politique de mots de passe forts
- Formation à la sécurité
- Procédures de signalement d'incidents

## Conformité et Réglementation

### 1. Protection des Données

- Conformité RGPD pour les données personnelles
- Droit à l'oubli implémenté
- Consentement explicite pour le traitement

### 2. Archivage

- Rétention des données selon la réglementation
- Suppression automatique après expiration
- Sauvegarde sécurisée

### 3. Audit

- Traçabilité complète des actions
- Logs immutables
- Accès restreint aux logs d'audit

## Procédures d'Urgence

### 1. Incident de Sécurité

1. Isolation immédiate du système affecté
2. Évaluation de l'impact
3. Notification des autorités si nécessaire
4. Communication aux utilisateurs
5. Correction et renforcement

### 2. Récupération

- Procédures de sauvegarde testées
- Plan de continuité d'activité
- Tests de récupération réguliers

### 3. Contact d'Urgence

- Équipe de sécurité disponible 24/7
- Procédures d'escalade définies
- Communication de crise préparée

---

**Note :** Ce document doit être mis à jour régulièrement et revu par l'équipe de sécurité. Toute modification des règles de sécurité doit être documentée et approuvée.
