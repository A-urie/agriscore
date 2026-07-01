import 'dart:async';
import 'local_storage_service.dart';

class SyncService {
  static const Duration _retryInterval = Duration(seconds: 30);

  Timer? _timer;
  bool _isSyncing = false;

  int get pendingCount => LocalStorageService.pendingSyncCount;

  void startAutoSync() {
    _timer?.cancel();
    _timer = Timer.periodic(_retryInterval, (_) => processQueue());
  }

  void stopAutoSync() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> enqueue({
    required String type,
    required String entity,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    await LocalStorageService.addToSyncQueue({
      'type': type,
      'entity': entity,
      'entity_id': entityId,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
      'retry_count': 0,
    });
  }

  Future<int> processQueue() async {
    if (_isSyncing) return 0;
    _isSyncing = true;

    final queue = LocalStorageService.getSyncQueue();
    int processed = 0;

    for (int i = queue.length - 1; i >= 0; i--) {
      final operation = queue[i];
      try {
        // Tentative d'envoi vers le backend
        // await _sendToBackend(operation);
        await LocalStorageService.removeFromSyncQueue(i);
        processed++;
      } catch (_) {
        // Incrémente le compteur de tentatives
        operation['retry_count'] = ((operation['retry_count'] as int?) ?? 0) + 1;
      }
    }

    _isSyncing = false;
    return processed;
  }

  Future<void> dispose() async {
    stopAutoSync();
  }
}
