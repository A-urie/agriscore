import '../models/parcelle_model.dart';
import '../models/recolte_model.dart';
import '../models/score_model.dart';

class ScoringService {
  static const double _weightSurface = 0.20;
  static const double _weightDiversification = 0.15;
  static const double _weightRegularite = 0.20;
  static const double _weightValidation = 0.15;
  static const double _weightVolume = 0.15;
  static const double _weightAnciennete = 0.10;
  static const double _weightRejet = 0.05;

  static const double scoreMax = 1000;

  ScoreModel calculerScore({
    required String agriculteurId,
    required List<ParcelleModel> parcelles,
    required List<RecolteModel> recoltes,
  }) {
    final surfaceHa = parcelles.fold(0.0, (s, p) => s + p.superficie);
    final cultures = parcelles.map((p) => p.typeCulture).toSet();
    final recoltesValidees =
        recoltes.where((r) => r.statut == RecolteStatut.validee).toList();
    final recoltesRejetees =
        recoltes.where((r) => r.statut == RecolteStatut.rejetee).toList();
    final totalKg =
        recoltesValidees.fold(0.0, (s, r) => s + r.quantiteKg);
    final totalRevenu =
        recoltesValidees.fold(0.0, (s, r) => s + r.prixTotal);

    final dates = recoltes.map((r) => r.dateRecolte).toList()..sort();
    final premiereDate = dates.isNotEmpty ? dates.first : DateTime.now();
    final ancienneteMois =
        DateTime.now().difference(premiereDate).inDays / 30.0;

    final surfaceScore = _scoreSurface(surfaceHa);
    final diversificationScore = _scoreDiversification(cultures.length);
    final regulariteScore = _scoreRegularite(recoltesValidees.length, ancienneteMois);
    final validationScore = _scoreValidation(
        recoltesValidees.length, recoltesRejetees.length, recoltes.length);
    final volumeScore = _scoreVolume(totalKg, totalRevenu);
    final ancienneteScore = _scoreAnciennete(ancienneteMois);
    final rejetScore = _scoreRejet(recoltesRejetees.length);

    final valeurBrute = (surfaceScore * _weightSurface) +
        (diversificationScore * _weightDiversification) +
        (regulariteScore * _weightRegularite) +
        (validationScore * _weightValidation) +
        (volumeScore * _weightVolume) +
        (ancienneteScore * _weightAnciennete) +
        (rejetScore * _weightRejet);

    final valeur = valeurBrute.round().clamp(0, 1000);

    return ScoreModel(
      id: 's${DateTime.now().millisecondsSinceEpoch}',
      agriculteurId: agriculteurId,
      valeur: valeur,
      niveauRisque: _niveauRisque(valeur),
      dateCalcul: DateTime.now(),
      facteurs: {
        'Surface cultivée': surfaceScore / scoreMax,
        'Diversification des cultures': diversificationScore / scoreMax,
        'Régularité des récoltes': regulariteScore / scoreMax,
        'Fiabilité des données': validationScore / scoreMax,
        'Volume de production': volumeScore / scoreMax,
        'Ancienneté': ancienneteScore / scoreMax,
      },
      details: {
        'superficie_ha': surfaceHa.toStringAsFixed(2),
        'cultures': cultures.length.toString(),
        'recoltes_total': recoltes.length.toString(),
        'recoltes_validees': recoltesValidees.length.toString(),
        'recoltes_rejetees': recoltesRejetees.length.toString(),
        'total_kg': totalKg.toStringAsFixed(0),
        'total_revenu': totalRevenu.toStringAsFixed(0),
        'anciennete_mois': ancienneteMois.toStringAsFixed(0),
        'prix_moyen_kg': totalKg > 0
            ? (totalRevenu / totalKg).toStringAsFixed(0)
            : '0',
      },
    );
  }

  double _scoreSurface(double ha) {
    if (ha <= 0) return 0;
    if (ha >= 10) return scoreMax;
    return (ha / 10) * scoreMax;
  }

  double _scoreDiversification(int nbCultures) {
    if (nbCultures <= 0) return 0;
    if (nbCultures >= 5) return scoreMax;
    return (nbCultures / 5) * scoreMax;
  }

  double _scoreRegularite(int nbValidees, double ancienneteMois) {
    if (ancienneteMois <= 0) return 0;
    final recoltesParAn = nbValidees / (ancienneteMois / 12);
    if (recoltesParAn >= 4) return scoreMax;
    if (recoltesParAn <= 0) return 0;
    return (recoltesParAn / 4) * scoreMax;
  }

  double _scoreValidation(
      int nbValidees, int nbRejetees, int nbTotal) {
    if (nbTotal == 0) return 0;
    final ratio = nbValidees / nbTotal;
    return ratio * scoreMax;
  }

  double _scoreVolume(double totalKg, double totalRevenu) {
    if (totalKg <= 0) return 0;
    final scoreKg = (totalKg / 5000) * scoreMax * 0.6;
    final scoreRevenu = (totalRevenu / 10000000) * scoreMax * 0.4;
    return (scoreKg + scoreRevenu).clamp(0, scoreMax);
  }

  double _scoreAnciennete(double mois) {
    if (mois <= 0) return 0;
    if (mois >= 60) return scoreMax;
    return (mois / 60) * scoreMax;
  }

  double _scoreRejet(int nbRejetees) {
    if (nbRejetees <= 0) return scoreMax;
    final penalite = (nbRejetees * 100).clamp(0, scoreMax.toInt()).toDouble();
    return (scoreMax - penalite).clamp(0, scoreMax);
  }

  String _niveauRisque(int valeur) {
    if (valeur >= 700) return 'faible';
    if (valeur >= 400) return 'moyen';
    return 'eleve';
  }
}
