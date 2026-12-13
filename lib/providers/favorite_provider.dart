import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  List<String> _favoritePasarIds = [];

  List<String> get favoritePasarIds => List.unmodifiable(_favoritePasarIds);

  Future<void> loadFavorites(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    _favoritePasarIds = preferences.getStringList('favorites_$userId') ?? [];
    notifyListeners();
  }

  bool isFavorite(String pasarId) => _favoritePasarIds.contains(pasarId);

  Future<void> toggleFavorite(String pasarId, String userId) async {
    if (_favoritePasarIds.contains(pasarId)) {
      _favoritePasarIds.remove(pasarId);
    } else {
      _favoritePasarIds.add(pasarId);
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('favorites_$userId', _favoritePasarIds);
    notifyListeners();
  }

  void clearAll() {
    _favoritePasarIds = [];
    notifyListeners();
  }
}
