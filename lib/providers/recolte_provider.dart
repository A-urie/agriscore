import 'package:flutter/material.dart';
import '../data/mock/mock_data.dart';
import '../data/models/recolte_model.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/sync_service.dart';

class RecolteProvider extends ChangeNotifier {
  List<RecolteModel> _recoltes = [];
  bool _isLoading = false;
  bool _isOffline = false;

  List<RecolteModel> get recoltes => _recoltes;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  List<RecolteModel> getByAgriculteur(String agriculteurId) =>
      _recoltes.where((r) => r.agriculteurId == agriculteurId).toList();

  List<RecolteModel> getByParcelle(String parcelleId) =>
      _recoltes.where((r) => r.parcelleId == parcelleId).toList();

  List<RecolteModel> getByStatut(RecolteStatut statut) =>
      _recoltes.where((r) => r.statut == statut).toList();

  Future<void> loadRecoltes() async {
    _isLoading = true;
    notifyListeners();

    final stored = LocalStorageService.getRecoltes();
    if (stored != null && stored.isNotEmpty) {
      _recoltes = stored.map((e) => RecolteModel.fromJson(e)).toList();
      _isOffline = true;
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
      _recoltes = List.from(MockData.recoltes);
      await _persistLocally();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRecolte(RecolteModel recolte) async {
    _recoltes.add(recolte);
    await _persistLocally();
    await _enqueueSync(recolte.id);
    notifyListeners();
  }

  Future<void> updateRecolte(RecolteModel updated) async {
    final index = _recoltes.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _recoltes[index] = updated;
      await _persistLocally();
      notifyListeners();
    }
  }

  Future<void> validerRecolte(
    String id,
    String valideePar, {
    RecolteStatut statut = RecolteStatut.validee,
    String? motifRejet,
  }) async {
    final index = _recoltes.indexWhere((r) => r.id == id);
    if (index != -1) {
      _recoltes[index] = _recoltes[index].copyWith(
        statut: statut,
        valideePar: valideePar,
        dateValidation: DateTime.now(),
        motifRejet: motifRejet,
        dateModification: DateTime.now(),
      );
      await _persistLocally();
      notifyListeners();
    }
  }

  Future<void> deleteRecolte(String id) async {
    _recoltes.removeWhere((r) => r.id == id);
    await _persistLocally();
    notifyListeners();
  }

  double get quantiteTotale =>
      _recoltes.where((r) => r.estValidee).fold(0.0, (sum, r) => sum + r.quantiteKg);

  int get nombreRecoltesValidees =>
      _recoltes.where((r) => r.estValidee).length;

  Future<void> _persistLocally() async {
    await LocalStorageService.saveRecoltes(
      _recoltes.map((r) => r.toJson()).toList(),
    );
  }

  Future<void> _enqueueSync(String recolteId) async {
    final recolte = _recoltes.firstWhere((r) => r.id == recolteId);
    final syncService = SyncService();
    await syncService.enqueue(
      type: 'create',
      entity: 'recolte',
      entityId: recolteId,
      data: recolte.toJson(),
    );
  }
}
