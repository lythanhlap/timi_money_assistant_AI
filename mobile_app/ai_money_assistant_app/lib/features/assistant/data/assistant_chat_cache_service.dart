import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AssistantChatCacheService {
  static const _key = 'assistant_chat_messages_v1';
  static const _savedAtKey = 'assistant_chat_messages_saved_at_v1';

  static const ttl = Duration(hours: 24);

  Future<void> save(List<Map<String, dynamic>> messages) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, jsonEncode(messages));
    await prefs.setString(_savedAtKey, DateTime.now().toIso8601String());
  }

  Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();

    final savedAtRaw = prefs.getString(_savedAtKey);
    final raw = prefs.getString(_key);

    if (savedAtRaw == null || raw == null) return [];

    final savedAt = DateTime.tryParse(savedAtRaw);
    if (savedAt == null) {
      await clear();
      return [];
    }

    final expired = DateTime.now().difference(savedAt) > ttl;
    if (expired) {
      await clear();
      return [];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
    await prefs.remove(_savedAtKey);
  }
}