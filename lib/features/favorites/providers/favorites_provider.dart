import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _favoritesKey = 'favorite_product_ids';
  Set<int> _favoriteIds = {};

  FavoritesProvider() {
    _loadFavorites();
  }

  Set<int> get favoriteIds => _favoriteIds;

  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  void toggleFavorite(int productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final stringList = _favoriteIds.map((id) => id.toString()).toList();
    await prefs.setStringList(_favoritesKey, stringList);
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = prefs.getStringList(_favoritesKey);
    if (stringList != null) {
      _favoriteIds = stringList.map((idStr) => int.tryParse(idStr)).whereType<int>().toSet();
      notifyListeners();
    }
  }
}
