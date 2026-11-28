import 'package:shared_preferences/shared_preferences.dart';

class FlashcardSavedService {
  static const String _savedKey = 'flashcard_temas_descargados_ids';

  Future<List<String>> getSavedIds() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_savedKey) ?? <String>[];
  }

  Future<void> saveSavedIds(List<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_savedKey, ids);
  }

  Future<void> toggleSaved(String id) async {
    final ids = await getSavedIds();
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await saveSavedIds(ids);
  }
}
