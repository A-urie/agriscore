import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/models/chat_message.dart';
import '../data/models/user_model.dart';
import '../data/services/local_storage_service.dart';

class ChatProvider extends ChangeNotifier {
  static const String _convKey = 'chat_conversations';

  List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => _messages;

  List<ChatMessage> get unread =>
      _messages.where((m) => !m.read).toList();

  int unreadCount(String conversationId) =>
      _messages.where((m) => m.conversationId == conversationId && !m.read).length;

  int get totalUnread => _messages.where((m) => !m.read).length;

  String conversationIdFor(UserModel a, UserModel b) {
    final ids = [a.id, b.id]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  List<ChatMessage> getConversation(String convId) =>
      _messages.where((m) => m.conversationId == convId).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  List<Map<String, dynamic>> getConversations() {
    final grouped = <String, List<ChatMessage>>{};
    for (final m in _messages) {
      grouped.putIfAbsent(m.conversationId, () => []);
      grouped[m.conversationId]!.add(m);
    }
    final result = <Map<String, dynamic>>[];
    for (final entry in grouped.entries) {
      final msgs = entry.value
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      result.add({
        'conversationId': entry.key,
        'lastMessage': msgs.first.text,
        'lastTime': msgs.first.timestamp,
        'unread': msgs.where((m) => !m.read).length,
      });
    }
    result.sort((a, b) => (b['lastTime'] as DateTime).compareTo(a['lastTime'] as DateTime));
    return result;
  }

  Future<void> load() async {
    final raw = LocalStorageService.getJsonList(_convKey);
    if (raw != null) {
      _messages = raw.map((j) => ChatMessage.fromJson(j)).toList();
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
  }) async {
    final msg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      text: text,
      timestamp: DateTime.now(),
      read: true,
    );
    _messages.add(msg);
    await _persist();
    notifyListeners();
  }

  Future<void> markAsRead(String conversationId) async {
    bool changed = false;
    for (int i = 0; i < _messages.length; i++) {
      if (_messages[i].conversationId == conversationId && !_messages[i].read) {
        _messages[i] = _messages[i].copyWith(read: true);
        changed = true;
      }
    }
    if (changed) {
      await _persist();
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    final data = _messages.map((m) => m.toJson()).toList();
    final json = jsonEncode(data);
    await LocalStorageService.saveString(_convKey, json);
  }
}
