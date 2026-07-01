class CreditModel {
  final String id;
  final String agriculteurId;
  final double montant;
  final int dureeMois;
  final String motif;
  final String statut;
  final DateTime dateDemande;
  final String? decisionAgent;
  final String? motifRejet;
  final int scoreAuMoment;
  final double tauxInteret;

  static const List<String> motifs = [
    'Achat d\'intrants',
    'Achat d\'équipement',
    'Extension de culture',
    'Fonds de roulement',
    'Irrigation',
    'Autre',
  ];

  CreditModel({
    required this.id,
    required this.agriculteurId,
    required this.montant,
    this.dureeMois = 12,
    this.motif = 'Autre',
    required this.statut,
    required this.dateDemande,
    this.decisionAgent,
    this.motifRejet,
    required this.scoreAuMoment,
    this.tauxInteret = 5.0,
  });

  bool get estAccepte => statut == 'approuve';
  bool get estRejete => statut == 'rejete';
  bool get enAttente => statut == 'en_attente';
  String get montantFormate => '${montant.toStringAsFixed(0)} FCFA';

  factory CreditModel.fromJson(Map<String, dynamic> json) => CreditModel(
        id: json['id'],
        agriculteurId: json['agriculteur_id'],
        montant: (json['montant'] as num).toDouble(),
        dureeMois: json['duree_mois'] ?? 12,
        motif: json['motif'] ?? 'Autre',
        statut: json['statut'],
        dateDemande: DateTime.parse(json['date_demande']),
        decisionAgent: json['decision_agent'],
        motifRejet: json['motif_rejet'],
        scoreAuMoment: json['score_au_moment'],
        tauxInteret: (json['taux_interet'] as num?)?.toDouble() ?? 5.0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'agriculteur_id': agriculteurId,
        'montant': montant,
        'duree_mois': dureeMois,
        'motif': motif,
        'statut': statut,
        'date_demande': dateDemande.toIso8601String(),
        'decision_agent': decisionAgent,
        'motif_rejet': motifRejet,
        'score_au_moment': scoreAuMoment,
        'taux_interet': tauxInteret,
      };

  CreditModel copyWith({
    String? id,
    String? agriculteurId,
    double? montant,
    int? dureeMois,
    String? motif,
    String? statut,
    DateTime? dateDemande,
    String? decisionAgent,
    String? motifRejet,
    int? scoreAuMoment,
    double? tauxInteret,
  }) =>
      CreditModel(
        id: id ?? this.id,
        agriculteurId: agriculteurId ?? this.agriculteurId,
        montant: montant ?? this.montant,
        dureeMois: dureeMois ?? this.dureeMois,
        motif: motif ?? this.motif,
        statut: statut ?? this.statut,
        dateDemande: dateDemande ?? this.dateDemande,
        decisionAgent: decisionAgent ?? this.decisionAgent,
        motifRejet: motifRejet ?? this.motifRejet,
        scoreAuMoment: scoreAuMoment ?? this.scoreAuMoment,
        tauxInteret: tauxInteret ?? this.tauxInteret,
      );
}
