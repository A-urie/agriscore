enum SyncStatus { pending, synced, failed }

enum RecolteStatut { enAttente, validee, rejetee }

class RecolteModel {
  final String id;
  final String parcelleId;
  final String agriculteurId;
  final double quantiteKg;
  final double prixVente;
  final DateTime dateRecolte;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final String? notes;
  final RecolteStatut statut;
  final String? valideePar;
  final DateTime? dateValidation;
  final String? motifRejet;
  final SyncStatus syncStatus;
  final DateTime dateCreation;
  final DateTime dateModification;

  RecolteModel({
    required this.id,
    required this.parcelleId,
    required this.agriculteurId,
    required this.quantiteKg,
    required this.prixVente,
    required this.dateRecolte,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.notes,
    this.statut = RecolteStatut.enAttente,
    this.valideePar,
    this.dateValidation,
    this.motifRejet,
    this.syncStatus = SyncStatus.pending,
    DateTime? dateCreation,
    DateTime? dateModification,
  })  : dateCreation = dateCreation ?? DateTime.now(),
        dateModification = dateModification ?? DateTime.now();

  double get prixTotal => quantiteKg * prixVente;

  bool get estValidee => statut == RecolteStatut.validee;

  String get statutLabel {
    switch (statut) {
      case RecolteStatut.enAttente:
        return 'En attente';
      case RecolteStatut.validee:
        return 'Validée';
      case RecolteStatut.rejetee:
        return 'Rejetée';
    }
  }

  String get syncLabel {
    switch (syncStatus) {
      case SyncStatus.pending:
        return 'En attente de synchronisation';
      case SyncStatus.synced:
        return 'Synchronisée';
      case SyncStatus.failed:
        return 'Échec de synchronisation';
    }
  }

  factory RecolteModel.fromJson(Map<String, dynamic> json) => RecolteModel(
    id: json['id'],
    parcelleId: json['parcelle_id'],
    agriculteurId: json['agriculteur_id'],
    quantiteKg: (json['quantite_kg'] as num).toDouble(),
    prixVente: (json['prix_vente'] as num).toDouble(),
    dateRecolte: DateTime.parse(json['date_recolte']),
    photoUrl: json['photo_url'],
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    notes: json['notes'],
    statut: _parseStatut(json['statut']),
    valideePar: json['validee_par'],
    dateValidation: json['date_validation'] != null
        ? DateTime.parse(json['date_validation'])
        : null,
    motifRejet: json['motif_rejet'],
    syncStatus: _parseSyncStatus(json['sync_status']),
    dateCreation: DateTime.parse(json['date_creation']),
    dateModification: DateTime.parse(json['date_modification']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'parcelle_id': parcelleId,
    'agriculteur_id': agriculteurId,
    'quantite_kg': quantiteKg,
    'prix_vente': prixVente,
    'date_recolte': dateRecolte.toIso8601String(),
    'photo_url': photoUrl,
    'latitude': latitude,
    'longitude': longitude,
    'notes': notes,
    'statut': statut.name,
    'validee_par': valideePar,
    'date_validation': dateValidation?.toIso8601String(),
    'motif_rejet': motifRejet,
    'sync_status': syncStatus.name,
    'date_creation': dateCreation.toIso8601String(),
    'date_modification': dateModification.toIso8601String(),
  };

  RecolteModel copyWith({
    String? id,
    String? parcelleId,
    String? agriculteurId,
    double? quantiteKg,
    double? prixVente,
    DateTime? dateRecolte,
    String? photoUrl,
    double? latitude,
    double? longitude,
    String? notes,
    RecolteStatut? statut,
    String? valideePar,
    DateTime? dateValidation,
    String? motifRejet,
    SyncStatus? syncStatus,
    DateTime? dateCreation,
    DateTime? dateModification,
  }) =>
      RecolteModel(
        id: id ?? this.id,
        parcelleId: parcelleId ?? this.parcelleId,
        agriculteurId: agriculteurId ?? this.agriculteurId,
        quantiteKg: quantiteKg ?? this.quantiteKg,
        prixVente: prixVente ?? this.prixVente,
        dateRecolte: dateRecolte ?? this.dateRecolte,
        photoUrl: photoUrl ?? this.photoUrl,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        notes: notes ?? this.notes,
        statut: statut ?? this.statut,
        valideePar: valideePar ?? this.valideePar,
        dateValidation: dateValidation ?? this.dateValidation,
        motifRejet: motifRejet ?? this.motifRejet,
        syncStatus: syncStatus ?? this.syncStatus,
        dateCreation: dateCreation ?? this.dateCreation,
        dateModification: dateModification ?? this.dateModification,
      );

  static RecolteStatut _parseStatut(String? value) {
    switch (value) {
      case 'validee':
        return RecolteStatut.validee;
      case 'rejetee':
        return RecolteStatut.rejetee;
      default:
        return RecolteStatut.enAttente;
    }
  }

  static SyncStatus _parseSyncStatus(String? value) {
    switch (value) {
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      default:
        return SyncStatus.pending;
    }
  }
}
