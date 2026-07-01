import 'package:flutter/material.dart';
import '../data/models/parcelle_model.dart';
import '../data/models/recolte_model.dart';
import '../data/models/score_model.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/scoring_service.dart';

class ScoreProvider extends ChangeNotifier {
  ScoreModel? _score;
  bool _isLoading = false;
  final ScoringService _scoringService = ScoringService();
  List<ScoreModel> _scoreHistory = [];

  ScoreModel? get score => _score;
  bool get isLoading => _isLoading;
  List<ScoreModel> get scoreHistory => List.unmodifiable(_scoreHistory);

  int get recoltesValideesCount {
    final v = _score?.details?['recoltes_validees'];
    return v != null ? int.tryParse(v) ?? 0 : 0;
  }

  int get recoltesEnAttenteCount {
    final total = int.tryParse(_score?.details?['recoltes_total'] ?? '0') ?? 0;
    final validees = recoltesValideesCount;
    final rejetees =
        int.tryParse(_score?.details?['recoltes_rejetees'] ?? '0') ?? 0;
    return total - validees - rejetees;
  }

  double get totalKgValide {
    final v = _score?.details?['total_kg'];
    return v != null ? double.tryParse(v) ?? 0.0 : 0.0;
  }

  Future<void> loadHistory() async {
    final stored = LocalStorageService.getJsonList('score_history');
    if (stored != null) {
      _scoreHistory = stored.map((j) => ScoreModel.fromJson(j)).toList();
      notifyListeners();
    }
  }

  Future<void> loadScore(
    String agriculteurId, {
    List<ParcelleModel>? parcelles,
    List<RecolteModel>? recoltes,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      _score = _scoringService.calculerScore(
        agriculteurId: agriculteurId,
        parcelles: parcelles ?? [],
        recoltes: recoltes ?? [],
      );
      if (_score != null) {
        await _saveToHistory(_score!);
      }
    } catch (_) {
      _score = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> recalculerScore(
    String agriculteurId, {
    List<ParcelleModel>? parcelles,
    List<RecolteModel>? recoltes,
  }) async {
    await loadScore(agriculteurId, parcelles: parcelles, recoltes: recoltes);
  }

  Future<void> _saveToHistory(ScoreModel score) async {
    _scoreHistory.removeWhere((s) =>
        s.dateCalcul.day == score.dateCalcul.day &&
        s.dateCalcul.month == score.dateCalcul.month &&
        s.dateCalcul.year == score.dateCalcul.year);
    _scoreHistory.add(score);
    await LocalStorageService.saveJsonList(
      'score_history',
      _scoreHistory.map((s) => s.toJson()).toList(),
    );
  }
}
