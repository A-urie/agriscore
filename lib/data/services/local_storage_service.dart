import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../mock/mock_data.dart';

class LocalStorageService {
  static const String _boxName = 'agriscore_local';
  static const String _syncQueueKey = 'sync_queue';
  static const String _parcellesKey = 'parcelles';
  static const String _recoltesKey = 'recoltes';
  static const String _creditsKey = 'credits';
  static const String _usersKey = 'users';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  static Box get _box => Hive.box(_boxName);

  // --- String ---
  static Future<void> saveString(String key, String value) async {
    await _box.put(key, value);
  }

  static String? getString(String key) => _box.get(key);

  // --- JSON ---
  static Future<void> saveJson(String key, Map<String, dynamic> value) async {
    await _box.put(key, jsonEncode(value));
  }

  static Map<String, dynamic>? getJson(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // --- JSON List ---
  static Future<void> saveJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    await _box.put(key, jsonEncode(value));
  }

  static List<Map<String, dynamic>>? getJsonList(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }

  // --- Entity storage ---
  static Future<void> saveParcelles(
    List<Map<String, dynamic>> parcelles,
  ) async {
    await saveJsonList(_parcellesKey, parcelles);
  }

  static List<Map<String, dynamic>>? getParcelles() =>
      getJsonList(_parcellesKey);

  static Future<void> saveRecoltes(
    List<Map<String, dynamic>> recoltes,
  ) async {
    await saveJsonList(_recoltesKey, recoltes);
  }

  static List<Map<String, dynamic>>? getRecoltes() =>
      getJsonList(_recoltesKey);

  // --- Credits ---
  static Future<void> saveCredits(List<Map<String, dynamic>> credits) async {
    await saveJsonList(_creditsKey, credits);
  }

  static List<Map<String, dynamic>>? getCredits() =>
      getJsonList(_creditsKey);

  // --- Users ---
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final users = getJsonList(_usersKey) ?? [];
    users.removeWhere((u) => u['id'] == user['id']);
    users.add(user);
    await saveJsonList(_usersKey, users);
  }

  static List<Map<String, dynamic>>? getUsers() => getJsonList(_usersKey);

  /// Retourne tous les utilisateurs (mock + stockés, tous rôles confondus)
  static List<UserModel> getAllUsers() {
    final all = MockData.tousLesUtilisateurs;
    final stored = getUsers();
    if (stored == null) return all;
    final registered = stored.map((j) => UserModel.fromJson(j)).toList();
    for (final r in registered) {
      if (!all.any((a) => a.id == r.id)) {
        all.add(r);
      }
    }
    return all;
  }

  static Future<void> deleteUser(String id) async {
    final users = getJsonList(_usersKey) ?? [];
    users.removeWhere((u) => u['id'] == id);
    await saveJsonList(_usersKey, users);
  }

  /// Retourne tous les agriculteurs (mock + stockés)
  static List<UserModel> getAgriculteurs() {
    final mockAgriculteurs = MockData.agriculteurs;
    final stored = getUsers();
    if (stored == null) return mockAgriculteurs;
    final registered =
        stored.where((u) => u['role'] == 'agriculteur').map((j) => UserModel.fromJson(j)).toList();
    return [...mockAgriculteurs, ...registered];
  }

  static Future<void> saveUserAsync(UserModel user) async {
    await saveUser(user.toJson());
  }

  // --- Sync queue ---
  static Future<void> addToSyncQueue(Map<String, dynamic> operation) async {
    final queue = _getSyncQueue();
    queue.add(operation);
    await _saveSyncQueue(queue);
  }

  static List<Map<String, dynamic>> getSyncQueue() => _getSyncQueue();

  static Future<void> removeFromSyncQueue(int index) async {
    final queue = _getSyncQueue();
    if (index < queue.length) {
      queue.removeAt(index);
      await _saveSyncQueue(queue);
    }
  }

  static Future<void> clearSyncQueue() async {
    await _box.delete(_syncQueueKey);
  }

  static int get pendingSyncCount => _getSyncQueue().length;

  static List<Map<String, dynamic>> _getSyncQueue() {
    final raw = _box.get(_syncQueueKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> _saveSyncQueue(List<Map<String, dynamic>> queue) async {
    await _box.put(_syncQueueKey, jsonEncode(queue));
  }

  // --- Reports ---
  static const String _reportsKey = 'reports';

  static Future<void> saveReport(ReportModel report) async {
    final list = getJsonList(_reportsKey) ?? [];
    list.insert(0, report.toJson());
    await saveJsonList(_reportsKey, list);
  }

  static List<ReportModel> getReports() {
    final raw = getJsonList(_reportsKey);
    if (raw == null) return [];
    return raw.map((j) => ReportModel.fromJson(j)).toList();
  }

  static Future<void> deleteReport(String id) async {
    final list = getJsonList(_reportsKey) ?? [];
    list.removeWhere((r) => r['id'] == id);
    await saveJsonList(_reportsKey, list);
  }

  // --- Chat settings ---
  static const String _chatThemeKey = 'chat_theme';
  static const String _chatSoundKey = 'chat_sound';

  static String getChatTheme() => getString(_chatThemeKey) ?? 'classic';
  static Future<void> setChatTheme(String value) => saveString(_chatThemeKey, value);

  static bool getChatSoundEnabled() => getString(_chatSoundKey) != 'off';
  static Future<void> setChatSoundEnabled(bool enabled) =>
      saveString(_chatSoundKey, enabled ? 'on' : 'off');

  // --- Delete key ---
  static Future<void> remove(String key) async {
    await _box.delete(key);
  }

  // --- Clear all ---
  static Future<void> clear() async {
    await _box.clear();
  }
}
