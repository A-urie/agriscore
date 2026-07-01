import '../models/credit_model.dart';
import '../models/parcelle_model.dart';
import '../models/recolte_model.dart';
import '../models/score_model.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

class MockData {
  static final UserModel agriculteur = UserModel(
    id: 'u001',
    nom: 'Kouamé',
    prenom: 'Koffi',
    telephone: '+2250707000001',
    role: 'agriculteur',
  );

  static final UserModel agentCredit = UserModel(
    id: 'u002',
    nom: 'Traoré',
    prenom: 'Aminata',
    telephone: '+2250707000002',
    role: 'agent_credit',
  );

  static final UserModel agentTerrain = UserModel(
    id: 'u003',
    nom: 'Koné',
    prenom: 'Moussa',
    telephone: '+2250707000003',
    role: 'agent_terrain',
  );

  static final UserModel cooperative = UserModel(
    id: 'u007',
    nom: 'Coopérative Espoir Cacao',
    prenom: '',
    telephone: '+2250707000007',
    role: 'cooperative',
  );

  static final List<UserModel> agriculteurs = [
    UserModel(
      id: 'u004',
      nom: 'Soro',
      prenom: 'Bakary',
      telephone: '+2250707000004',
      role: 'agriculteur',
    ),
    UserModel(
      id: 'u005',
      nom: 'N\'Guessan',
      prenom: 'Aya',
      telephone: '+2250707000005',
      role: 'agriculteur',
    ),
    UserModel(
      id: 'u006',
      nom: 'Touré',
      prenom: 'Mamadou',
      telephone: '+2250707000006',
      role: 'agriculteur',
    ),
  ];

  static List<UserModel> get tousLesUtilisateurs {
    final mockUsers = [
      agriculteur,
      agentCredit,
      agentTerrain,
      cooperative,
      ...agriculteurs,
    ];
    final stored = LocalStorageService.getUsers();
    if (stored == null) return mockUsers;
    final registered = stored.map((j) => UserModel.fromJson(j)).toList();
    return [...mockUsers, ...registered];
  }

  static final List<ParcelleModel> parcelles = [
    ParcelleModel(
      id: 'p001',
      agriculteurId: 'u001',
      typeCulture: 'Cacao',
      superficie: 2.5,
      latitude: 6.8948,
      longitude: -6.0748,
      dateCreation: DateTime(2024, 1, 15),
      validee: true,
    ),
    ParcelleModel(
      id: 'p002',
      agriculteurId: 'u001',
      typeCulture: 'Manioc',
      superficie: 1.2,
      latitude: 6.8950,
      longitude: -6.0750,
      dateCreation: DateTime(2024, 3, 10),
    ),
    ParcelleModel(
      id: 'p003',
      agriculteurId: 'u004',
      typeCulture: 'Café',
      superficie: 3.0,
      latitude: 6.8920,
      longitude: -6.0800,
      dateCreation: DateTime(2025, 5, 10),
    ),
  ];

  static final List<RecolteModel> recoltes = [
    RecolteModel(
      id: 'r001',
      parcelleId: 'p001',
      agriculteurId: 'u001',
      quantiteKg: 850.0,
      prixVente: 1200.0,
      dateRecolte: DateTime(2024, 10, 5),
      statut: RecolteStatut.validee,
      valideePar: 'agent_001',
      dateValidation: DateTime(2024, 10, 8),
      syncStatus: SyncStatus.synced,
    ),
    RecolteModel(
      id: 'r002',
      parcelleId: 'p002',
      agriculteurId: 'u001',
      quantiteKg: 400.0,
      prixVente: 300.0,
      dateRecolte: DateTime(2024, 11, 12),
      statut: RecolteStatut.validee,
      valideePar: 'agent_001',
      dateValidation: DateTime(2024, 11, 15),
      syncStatus: SyncStatus.synced,
    ),
    RecolteModel(
      id: 'r003',
      parcelleId: 'p001',
      agriculteurId: 'u001',
      quantiteKg: 320.0,
      prixVente: 1100.0,
      dateRecolte: DateTime(2025, 2, 20),
      statut: RecolteStatut.enAttente,
      syncStatus: SyncStatus.pending,
    ),
  ];

  static final ScoreModel score = ScoreModel(
    id: 's001',
    agriculteurId: 'u001',
    valeur: 720,
    niveauRisque: 'faible',
    dateCalcul: DateTime.now(),
    facteurs: {
      'Régularité des récoltes': 0.85,
      'Surface cultivée': 0.70,
      'Historique de paiement': 0.90,
      'Diversification cultures': 0.65,
    },
  );

  static final List<CreditModel> credits = [
    CreditModel(
      id: 'c001',
      agriculteurId: 'u001',
      montant: 500000,
      statut: 'approuve',
      dateDemande: DateTime(2024, 12, 1),
      scoreAuMoment: 720,
    ),
    CreditModel(
      id: 'c002',
      agriculteurId: 'u001',
      montant: 250000,
      statut: 'en_attente',
      dateDemande: DateTime(2025, 1, 10),
      scoreAuMoment: 720,
    ),
  ];
}
