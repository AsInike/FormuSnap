import 'package:shared_preferences/shared_preferences.dart';
import 'package:project/data/models/formula_result.dart';
import 'package:project/data/models/history_item.dart';
import 'dart:convert';
import '../utils/logger.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorites';
  static const String _historyKey = 'history';

  late SharedPreferences _prefs;

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      AppLogger.info('LocalStorageService initialized');
    } catch (e) {
      AppLogger.error('Error initializing LocalStorageService', e);
    }
  }

  // Favorites methods
  Future<void> addFavorite(FormulaResult formula) async {
    try {
      final favorites = await getFavorites();
      favorites[formula.id] = formula.toJson();
      await _prefs.setString(_favoritesKey, jsonEncode(favorites));
      AppLogger.info('Added favorite: ${formula.name}');
    } catch (e) {
      AppLogger.error('Error adding favorite', e);
    }
  }

  Future<void> removeFavorite(String formulaId) async {
    try {
      final favorites = await getFavorites();
      favorites.remove(formulaId);
      await _prefs.setString(_favoritesKey, jsonEncode(favorites));
      AppLogger.info('Removed favorite: $formulaId');
    } catch (e) {
      AppLogger.error('Error removing favorite', e);
    }
  }

  Future<Map<String, dynamic>> getFavorites() async {
    try {
      final favoritesJson = _prefs.getString(_favoritesKey);
      if (favoritesJson == null) return {};
      return Map<String, dynamic>.from(jsonDecode(favoritesJson) as Map);
    } catch (e) {
      AppLogger.error('Error getting favorites', e);
      return {};
    }
  }

  Future<List<FormulaResult>> getFavoritesList() async {
    try {
      final favorites = await getFavorites();
      return favorites.values.map((fav) => FormulaResult.fromJson(fav as Map<String, dynamic>)).toList();
    } catch (e) {
      AppLogger.error('Error getting favorites list', e);
      return [];
    }
  }

  Future<bool> isFavorite(String formulaId) async {
    try {
      final favorites = await getFavorites();
      return favorites.containsKey(formulaId);
    } catch (e) {
      AppLogger.error('Error checking if favorite', e);
      return false;
    }
  }

  Future<void> saveFavorites(List<String> favoriteIds) async {
    try {
      final favorites = <String, dynamic>{};
      for (final id in favoriteIds) {
        favorites[id] = {'id': id};
      }
      await _prefs.setString(_favoritesKey, jsonEncode(favorites));
      AppLogger.info('Saved ${favoriteIds.length} favorites');
    } catch (e) {
      AppLogger.error('Error saving favorites', e);
    }
  }

  // History methods
  Future<void> addToHistory(HistoryItem item) async {
    try {
      final history = await getHistory();
      history[item.id] = item.toJson();
      await _prefs.setString(_historyKey, jsonEncode(history));
      AppLogger.info('Added to history: ${item.formulaName}');
    } catch (e) {
      AppLogger.error('Error adding to history', e);
    }
  }

  Future<Map<String, dynamic>> getHistory() async {
    try {
      final historyJson = _prefs.getString(_historyKey);
      if (historyJson == null) return {};
      return Map<String, dynamic>.from(jsonDecode(historyJson) as Map);
    } catch (e) {
      AppLogger.error('Error getting history', e);
      return {};
    }
  }

  Future<List<HistoryItem>> getHistoryList() async {
    try {
      final history = await getHistory();
      final historyList =
          history.values.map((item) => HistoryItem.fromJson(item as Map<String, dynamic>)).toList();
      
      // Sort by timestamp descending (most recent first)
      historyList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      return historyList;
    } catch (e) {
      AppLogger.error('Error getting history list', e);
      return [];
    }
  }

  Future<void> clearHistory() async {
    try {
      await _prefs.remove(_historyKey);
      AppLogger.info('History cleared');
    } catch (e) {
      AppLogger.error('Error clearing history', e);
    }
  }

  Future<void> removeFromHistory(String historyId) async {
    try {
      final history = await getHistory();
      history.remove(historyId);
      await _prefs.setString(_historyKey, jsonEncode(history));
      AppLogger.info('Removed from history: $historyId');
    } catch (e) {
      AppLogger.error('Error removing from history', e);
    }
  }

  // General storage methods
  Future<void> clear() async {
    try {
      await _prefs.clear();
      AppLogger.info('All storage cleared');
    } catch (e) {
      AppLogger.error('Error clearing storage', e);
    }
  }
}
