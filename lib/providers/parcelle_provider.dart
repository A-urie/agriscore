import 'package:flutter/material.dart';
import '../data/mock/mock_data.dart';
import '../data/models/parcelle_model.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/sync_service.dart';

class ParcelleProvider extends ChangeNotifier {
  List<ParcelleModel> _parcelles = [];
  bool _isLoading = false;
  bool _isOffline = false;

  List<ParcelleModel> get parcelles => _parcelles;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  List<ParcelleModel> getParcellesByAgriculteur(String agriculteurId) =>
      _parcelles.where((p) => p.agriculteurId == agriculteurId).toList();

  Future<void> loadParcelles() async {
    _isLoading = true;
    notifyListeners();

    // Tentative de chargement depuis le stockage local
    final stored = LocalStorageService.getParcelles();
    if (stored != null && stored.isNotEmpty) {
      _parcelles = stored.map((e) => ParcelleModel.fromJson(e)).toList();
      _isOffline = true;
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
      _parcelles = List.from(MockData.parcelles);
      await _persistLocally();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addParcelle(ParcelleModel parcelle) async {
    _parcelles.add(parcelle);
    await _persistLocally();
    await _enqueueSync(parcelle.id);
    notifyListeners();
  }

  Future<void> updateParcelle(ParcelleModel updated) async {
    final index = _parcelles.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _parcelles[index] = updated;
      await _persistLocally();
      notifyListeners();
    }
  }

  Future<void> deleteParcelle(String id) async {
    _parcelles.removeWhere((p) => p.id == id);
    await _persistLocally();
    notifyListeners();
  }

  Future<void> _persistLocally() async {
    await LocalStorageService.saveParcelles(
      _parcelles.map((p) => p.toJson()).toList(),
    );
  }

  Future<void> _enqueueSync(String parcelleId) async {
    final parcelle = _parcelles.firstWhere((p) => p.id == parcelleId);
    final syncService = SyncService();
    await syncService.enqueue(
      type: 'create',
      entity: 'parcelle',
      entityId: parcelleId,
      data: parcelle.toJson(),
    );
  }
}
