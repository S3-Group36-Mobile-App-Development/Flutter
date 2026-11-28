import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ProfileLocalService {
  static const String _perfilPrefix = 'profile_cache_';
  static const String _pendientesPrefix = 'profile_pending_';
  static const String _institucionesKey = 'institutions_cache';
  static const String _institucionesFechaKey = 'institutions_cache_at';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();


  Future<Map<String, dynamic>?> readProfile(String userId) async {
    final raw = (await _prefs).getString('$_perfilPrefix$userId');
    if (raw == null) return null;

    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(String userId, Map<String, dynamic> json) async {
    await (await _prefs).setString('$_perfilPrefix$userId', jsonEncode(json));
  }


  Future<Map<String, dynamic>> readPending(String userId) async {
    final raw = (await _prefs).getString('$_pendientesPrefix$userId');
    if (raw == null) return {};

    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> savePending(String userId, Map<String, dynamic> pending) async {
    final prefs = await _prefs;
    if (pending.isEmpty) {
      await prefs.remove('$_pendientesPrefix$userId');
      return;
    }
    await prefs.setString('$_pendientesPrefix$userId', jsonEncode(pending));
  }


  Future<String?> readInstitutionsRaw() async {
    return (await _prefs).getString(_institucionesKey);
  }

  Future<DateTime?> readInstitutionsSavedAt() async {
    final millis = (await _prefs).getInt(_institucionesFechaKey);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> saveInstitutionsRaw(String raw) async {
    final prefs = await _prefs;
    await prefs.setString(_institucionesKey, raw);
    await prefs.setInt(
      _institucionesFechaKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> clearUser(String userId) async {
    final prefs = await _prefs;
    await prefs.remove('$_perfilPrefix$userId');
    await prefs.remove('$_pendientesPrefix$userId');
  }
}
