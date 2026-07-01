import 'package:flutter/material.dart';
import '../data/mock/mock_data.dart';
import '../data/models/credit_model.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/sync_service.dart';

class CreditProvider extends ChangeNotifier {
  List<CreditModel> _credits = [];
  bool _isLoading = false;

  List<CreditModel> get credits => _credits;
  bool get isLoading => _isLoading;

  List<CreditModel> get enAttente =>
      _credits.where((c) => c.enAttente).toList();
  List<CreditModel> get approuves =>
      _credits.where((c) => c.estAccepte).toList();
  List<CreditModel> get rejetes =>
      _credits.where((c) => c.estRejete).toList();

  double get montantTotalEmprunte =>
      _credits.where((c) => c.estAccepte).fold(0.0, (s, c) => s + c.montant);

  Future<void> _loadFromStorage() async {
    final stored = LocalStorageService.getCredits();
    if (stored != null && stored.isNotEmpty) {
      _credits = stored.map((e) => CreditModel.fromJson(e)).toList();
    } else {
      _credits = List.from(MockData.credits);
      await _persistLocally();
    }
  }

  Future<void> loadCredits(String agriculteurId) async {
    _isLoading = true;
    notifyListeners();

    await _loadFromStorage();
    _credits = _credits.where((c) => c.agriculteurId == agriculteurId).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllCredits() async {
    _isLoading = true;
    notifyListeners();

    await _loadFromStorage();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCredit(CreditModel credit) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));
    _credits.insert(0, credit);
    await _persistLocally();
    await _enqueueSync(credit.id);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _persistLocally() async {
    await LocalStorageService.saveCredits(
      _credits.map((c) => c.toJson()).toList(),
    );
  }

  Future<void> _enqueueSync(String creditId) async {
    final credit = _credits.firstWhere((c) => c.id == creditId);
    final syncService = SyncService();
    await syncService.enqueue(
      type: 'create',
      entity: 'credit',
      entityId: creditId,
      data: credit.toJson(),
    );
  }

  Future<void> updateStatut(
    String creditId,
    String nouveauStatut, {
    String? motifRejet,
  }) async {
    final idx = _credits.indexWhere((c) => c.id == creditId);
    if (idx == -1) return;

    _credits[idx] = _credits[idx].copyWith(
      statut: nouveauStatut,
      motifRejet: motifRejet,
      decisionAgent: 'agent_credit',
    );
    await _persistLocally();
    notifyListeners();
  }
}
