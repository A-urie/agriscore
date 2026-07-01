# AgriScore

Application mobile de scoring agricole pour l'inclusion financière des petits producteurs en Côte d'Ivoire.

## Fonctionnalités

- **Authentification** : inscription/connexion par téléphone + mot de passe (rôles : agriculteur, agent terrain, coopérative, agent crédit, administrateur)
- **Dashboard agriculteur** : score global, parcelles, récoltes, crédits, évolution du score
- **Gestion des parcelles** : ajout avec localisation GPS, superficie, type de culture
- **Gestion des récoltes** : enregistrement quantité/prix, validation par agent terrain
- **Demande de crédit** : basée sur le score agricole
- **Validation crédits** : workflow approbation/rejet par agent crédit
- **Dashboard coopérative** : 3 onglets (Vue d'ensemble, Membres, Validations), scores agrégés, export de rapports
- **Dashboard agent terrain** : validation des récoltes et parcelles
- **Carte interactive** : visualisation des parcelles sur OpenStreetMap
- **Statistiques** : diagrammes (barres, circulaire, linéaire) sur les récoltes
- **Internationalisation** : français, dioula, baoulé (fallback automatique)
- **Thème clair/sombre** persistant
- **Mode hors-ligne** : détection de connexion, bannière, données locales (Hive)

## Technologies

- **Framework** : Flutter (SDK ^3.8.0)
- **État** : Provider
- **Navigation** : GoRouter
- **Stockage local** : Hive + SharedPreferences
- **Carte** : flutter_map + OpenStreetMap
- **Graphiques** : fl_chart
- **Partage** : share_plus

## Installation

```bash
git clone <repo>
cd agriscore
flutter pub get
flutter run
```

## Structure du projet

```
lib/
├── core/
│   ├── constants/        # Constantes, rôles, seuils
│   ├── router/           # Configuration GoRouter
│   └── theme/            # Thèmes clair/sombre (AppTheme)
├── data/
│   ├── mock/             # Données simulées (MockData)
│   ├── models/           # Modèles (UserModel, ParcelleModel, etc.)
│   └── services/         # Hive, sync, stockage local
├── presentation/
│   ├── screens/          # Écrans par fonctionnalité
│   │   ├── agent/        # Dashboard agent terrain
│   │   ├── auth/         # Login, Register
│   │   ├── cooperatives/ # Dashboard coop, ajout membre
│   │   ├── credits/      # Ajout crédit, validation
│   │   ├── dashboard/    # Dashboard agriculteur
│   │   ├── exploitation/ # Parcelles, détails
│   │   ├── map/          # Carte OpenStreetMap
│   │   ├── notifications/
│   │   ├── profile/      # Profil avec photo
│   │   ├── recolte/      # Récoltes, historique
│   │   ├── score/        # Score, historique
│   │   ├── settings/     # Langue, thème, à propos
│   │   └── splash/       # Animation de démarrage
│   └── widgets/          # Composants réutilisables
└── providers/            # Providers (Auth, Parcelle, Recolte, Score, Credit, etc.)
```

## Rôles utilisateur

| Rôle | Dashboard | Actions principales |
|---|---|---|
| Agriculteur | `/dashboard` | Gérer parcelles, récoltes, crédits, voir score |
| Agent terrain | `/agent-dashboard` | Valider récoltes/parcelles |
| Coopérative | `/cooperative-dashboard` | Gérer membres, scores agrégés, exporter rapports |
| Agent crédit | `/credit-validation` | Approuver/rejeter demandes de crédit |
| Administrateur | `/admin-dashboard` | (en construction) |

## Licence

Projet interne.
