import 'package:project/core/services/local_storage_service.dart';
import 'package:project/data/models/history_item.dart';
import 'package:project/core/utils/logger.dart';

class HistoryRepository {
  final LocalStorageService _storageService;

  HistoryRepository({required LocalStorageService storageService})
      : _storageService = storageService;

  /// Adds item to history
  Future<void> addToHistory(HistoryItem item) async {
    try {
      await _storageService.addToHistory(item);
      AppLogger.info('Item added to history repository');
    } catch (e) {
      AppLogger.error('Error adding to history repository', e);
    }
  }

  /// Gets history list
  Future<List<HistoryItem>> getHistory() async {
    try {
      return await _storageService.getHistoryList();
    } catch (e) {
      AppLogger.error('Error getting history from repository', e);
      return [];
    }
  }

  /// Clears all history
  Future<void> clearHistory() async {
    try {
      await _storageService.clearHistory();
      AppLogger.info('History cleared in repository');
    } catch (e) {
      AppLogger.error('Error clearing history in repository', e);
    }
  }

  /// Removes item from history
  Future<void> removeFromHistory(String historyId) async {
    try {
      await _storageService.removeFromHistory(historyId);
      AppLogger.info('Item removed from history repository');
    } catch (e) {
      AppLogger.error('Error removing from history repository', e);
    }
  }

  /// Gets history count
  Future<int> getHistoryCount() async {
    try {
      final history = await getHistory();
      return history.length;
    } catch (e) {
      AppLogger.error('Error getting history count', e);
      return 0;
    }
  }

  /// Gets recent history items (limit)
  Future<List<HistoryItem>> getRecentHistory(int limit) async {
    try {
      final history = await getHistory();
      return history.take(limit).toList();
    } catch (e) {
      AppLogger.error('Error getting recent history', e);
      return [];
    }
  }

  /// Searches history by formula name
  Future<List<HistoryItem>> searchHistory(String query) async {
    try {
      final history = await getHistory();
      final lowercaseQuery = query.toLowerCase();

      return history
          .where((item) => item.formulaName.toLowerCase().contains(lowercaseQuery))
          .toList();
    } catch (e) {
      AppLogger.error('Error searching history', e);
      return [];
    }
  }

  /// Gets history items by category
  Future<List<HistoryItem>> getHistoryByCategory(String category) async {
    try {
      final history = await getHistory();
      return history.where((item) => item.category == category).toList();
    } catch (e) {
      AppLogger.error('Error getting history by category', e);
      return [];
    }
  }
}
