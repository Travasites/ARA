import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the bag, wishlist, certificates and settings on this device.
abstract interface class LocalStore {
  Map<String, dynamic>? read();
  Future<void> write(Map<String, dynamic> data);
}

class PrefsStore implements LocalStore {
  PrefsStore._(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'ara.device.v1';

  static Future<PrefsStore> open() async => PrefsStore._(await SharedPreferences.getInstance());

  @override
  Map<String, dynamic>? read() {
    final text = _prefs.getString(_key);
    if (text == null) return null;
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } on Object {
      return null; // Unreadable data: start fresh rather than fail to open.
    }
  }

  @override
  Future<void> write(Map<String, dynamic> data) => _prefs.setString(_key, jsonEncode(data));
}
