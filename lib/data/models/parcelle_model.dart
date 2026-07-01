class ParcelleModel {
  final String id;
  final String agriculteurId;
  final String typeCulture;
  final double superficie;
  final double latitude;
  final double longitude;
  final String? photoUrl;
  final DateTime dateCreation;
  final String? nom;
  final bool validee;

  ParcelleModel({
    required this.id,
    required this.agriculteurId,
    required this.typeCulture,
    required this.superficie,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    required this.dateCreation,
    this.nom,
    this.validee = false,
  });

  factory ParcelleModel.fromJson(Map<String, dynamic> json) =>
      ParcelleModel(
        id: json['id'],
        agriculteurId: json['agriculteur_id'],
        typeCulture: json['type_culture'],
        superficie: (json['superficie'] as num).toDouble(),
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        photoUrl: json['photo_url'],
        dateCreation: DateTime.parse(json['date_creation']),
        nom: json['nom'],
        validee: json['validee'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'agriculteur_id': agriculteurId,
    'type_culture': typeCulture,
    'superficie': superficie,
    'latitude': latitude,
    'longitude': longitude,
    'photo_url': photoUrl,
    'date_creation': dateCreation.toIso8601String(),
    'nom': nom,
    'validee': validee,
  };

  ParcelleModel copyWith({
    String? id,
    String? agriculteurId,
    String? typeCulture,
    double? superficie,
    double? latitude,
    double? longitude,
    String? photoUrl,
    DateTime? dateCreation,
    String? nom,
    bool? validee,
  }) =>
      ParcelleModel(
        id: id ?? this.id,
        agriculteurId: agriculteurId ?? this.agriculteurId,
        typeCulture: typeCulture ?? this.typeCulture,
        superficie: superficie ?? this.superficie,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        photoUrl: photoUrl ?? this.photoUrl,
        dateCreation: dateCreation ?? this.dateCreation,
        nom: nom ?? this.nom,
        validee: validee ?? this.validee,
      );

  String get superficieLabel {
    if (superficie >= 1) return '${superficie.toStringAsFixed(1)} ha';
    return '${(superficie * 100).toInt()} ares';
  }
}
