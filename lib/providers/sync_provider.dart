import 'dart:async';
import 'package:flutter/material.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  final SyncService _syncService = SyncService();
  Timer? _statusTimer;
  int _pendingCount = 0;

  int get pendingCount => _pendingCount;
  bool get hasPendingSync => _pendingCount > 0;

  Future<void> init() async {
    _pendingCount = LocalStorageService.pendingSyncCount;
    _syncService.startAutoSync();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final count = LocalStorageService.pendingSyncCount;
      if (count != _pendingCount) {
        _pendingCount = count;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<void> syncNow() async {
    await _syncService.processQueue();
    _pendingCount = LocalStorageService.pendingSyncCount;
    notifyListeners();
  }

  Future<void> enqueueOperation({
    required String type,
    required String entity,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    await _syncService.enqueue(
      type: type,
      entity: entity,
      entityId: entityId,
      data: data,
    );
    _pendingCount = LocalStorageService.pendingSyncCount;
    notifyListeners();
  }

  @override
  void dispose() {
    _syncService.dispose();
    _statusTimer?.cancel();
    super.dispose();
  }
}
