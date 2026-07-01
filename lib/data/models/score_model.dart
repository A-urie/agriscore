class ScoreModel {
  final String id;
  final String agriculteurId;
  final int valeur;
  final String niveauRisque;
  final DateTime dateCalcul;
  final Map<String, double> facteurs;
  final Map<String, String>? details;

  ScoreModel({
    required this.id,
    required this.agriculteurId,
    required this.valeur,
    required this.niveauRisque,
    required this.dateCalcul,
    required this.facteurs,
    this.details,
  });

  String get niveauLabel {
    if (valeur >= 700) return 'Faible';
    if (valeur >= 400) return 'Moyen';
    return 'Élevé';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'agriculteur_id': agriculteurId,
    'valeur': valeur,
    'niveau_risque': niveauRisque,
    'date_calcul': dateCalcul.toIso8601String(),
    'facteurs': facteurs.map((k, v) => MapEntry(k, v)),
    'details': details,
  };

  factory ScoreModel.fromJson(Map<String, dynamic> json) {
    final facteursRaw = json['facteurs'] as Map<String, dynamic>?;
    final detailsRaw = json['details'] as Map<String, dynamic>?;
    return ScoreModel(
      id: json['id'],
      agriculteurId: json['agriculteur_id'],
      valeur: json['valeur'],
      niveauRisque: json['niveau_risque'] ?? '',
      dateCalcul: DateTime.parse(json['date_calcul']),
      facteurs:
          facteursRaw?.map((k, v) => MapEntry(k, (v as num).toDouble())) ??
              {},
      details: detailsRaw?.map((k, v) => MapEntry(k, v.toString())),
    );
  }
}
