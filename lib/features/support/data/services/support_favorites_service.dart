import 'package:shared_preferences/shared_preferences.dart';

class SupportFavoritesService {
  static const String _favoritesKey = 'support_favorite_ids';

  Future<List<String>> getFavoriteIds() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_favoritesKey) ?? <String>[];
  }

  Future<void> saveFavoriteIds(List<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_favoritesKey, ids);
  }

  Future<bool> isFavorite(String id) async {
    final ids = await getFavoriteIds();
    return ids.contains(id);
  }

  Future<void> toggleFavorite(String id) async {
    final ids = await getFavoriteIds();
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await saveFavoriteIds(ids);
  }
}
