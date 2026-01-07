import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:project/data/models/formula_result.dart';
import 'package:project/core/services/local_storage_service.dart';
import '../../core/utils/logger.dart';

class FormulaRepository {
  List<FormulaResult> _formulas = [];
  final LocalStorageService? _storageService;

  FormulaRepository({LocalStorageService? storageService})
      : _storageService = storageService;

  /// Loads all formulas from JSON asset
  Future<void> loadFormulas() async {
    try {
      AppLogger.info('Loading formulas from asset');

      final jsonString = await rootBundle.loadString('assets/data/formulas.json');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      final formulasList = jsonData['formulas'] as List<dynamic>;

      _formulas = formulasList
          .map((formula) => FormulaResult.fromJson(formula as Map<String, dynamic>))
          .toList();

      AppLogger.info('Loaded ${_formulas.length} formulas');
      
      // Load favorites from local storage
      await _loadFavorites();
    } catch (e) {
      AppLogger.error('Error loading formulas', e);
      _formulas = [];
    }
  }

  /// Loads favorites from local storage
  Future<void> _loadFavorites() async {
    try {
      if (_storageService == null) return;
      
      final favoritesMap = await _storageService.getFavorites();
      final favoriteIds = favoritesMap.keys.toSet();
      
      for (final formula in _formulas) {
        formula.isFavorite = favoriteIds.contains(formula.id);
      }
      
      AppLogger.info('Loaded ${favoriteIds.length} favorites');
    } catch (e) {
      AppLogger.error('Error loading favorites', e);
    }
  }

  /// Gets all formulas
  List<FormulaResult> getAllFormulas() {
    return _formulas;
  }

  /// Gets formulas by category
  List<FormulaResult> getFormulasByCategory(String category) {
    try {
      return _formulas.where((formula) => formula.category == category).toList();
    } catch (e) {
      AppLogger.error('Error getting formulas by category', e);
      return [];
    }
  }

  /// Gets a formula by ID
  FormulaResult? getFormulaById(String id) {
    try {
      return _formulas.firstWhere((formula) => formula.id == id);
    } catch (e) {
      AppLogger.warning('Formula not found: $id');
      return null;
    }
  }

  /// Searches formulas by name
  List<FormulaResult> searchFormulasByName(String query) {
    try {
      final lowercaseQuery = query.toLowerCase();
      return _formulas
          .where((formula) => formula.name.toLowerCase().contains(lowercaseQuery))
          .toList();
    } catch (e) {
      AppLogger.error('Error searching formulas by name', e);
      return [];
    }
  }

  /// Searches formulas by keyword in description
  List<FormulaResult> searchFormulasByKeyword(String keyword) {
    try {
      final lowercaseKeyword = keyword.toLowerCase();
      return _formulas.where((formula) {
        return formula.description.toLowerCase().contains(lowercaseKeyword) ||
            formula.name.toLowerCase().contains(lowercaseKeyword) ||
            formula.example.toLowerCase().contains(lowercaseKeyword);
      }).toList();
    } catch (e) {
      AppLogger.error('Error searching formulas by keyword', e);
      return [];
    }
  }

  /// Searches formulas by symbol/formula content
  List<FormulaResult> searchFormulasBySymbol(String symbol) {
    try {
      final lowercaseSymbol = symbol.toLowerCase();
      return _formulas
          .where((formula) => formula.formula.toLowerCase().contains(lowercaseSymbol))
          .toList();
    } catch (e) {
      AppLogger.error('Error searching formulas by symbol', e);
      return [];
    }
  }

  /// Performs comprehensive search
  List<FormulaResult> searchFormulas(String query) {
    try {
      // Normalize the query: remove special characters, lowercase, trim
      final normalizedQuery = _normalizeText(query);
      
      final nameResults = _searchByNormalizedName(normalizedQuery);
      final keywordResults = _searchByNormalizedKeyword(normalizedQuery);
      final symbolResults = searchFormulasBySymbol(query);

      // Combine and remove duplicates while maintaining order
      final seen = <String>{};
      final combined = <FormulaResult>[];

      for (final result in [...nameResults, ...keywordResults, ...symbolResults]) {
        if (seen.add(result.id)) {
          combined.add(result);
        }
      }

      return combined;
    } catch (e) {
      AppLogger.error('Error performing comprehensive search', e);
      return [];
    }
  }

  /// Normalizes text for better matching (removes apostrophes, special chars, lowercases)
  String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll("'", '')  // Remove apostrophes
        .replaceAll("'", '')  // Remove curly apostrophes
        .replaceAll('"', '')  // Remove quotes
        .replaceAll(RegExp(r'[^\w\s]'), '') // Remove special characters except spaces
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize whitespace
        .trim();
  }

  /// Search by normalized name for better matching
  List<FormulaResult> _searchByNormalizedName(String normalizedQuery) {
    try {
      final queryWords = normalizedQuery.split(' ').where((w) => w.isNotEmpty).toList();
      
      return _formulas.where((formula) {
        final normalizedName = _normalizeText(formula.name);
        final nameWords = normalizedName.split(' ').where((w) => w.isNotEmpty).toList();
        
        // Check if formula name contains the query as substring
        if (normalizedName.contains(normalizedQuery)) {
          return true;
        }
        
        // Check word-by-word matching (at least 50% of query words must match)
        int matchedWords = 0;
        for (final queryWord in queryWords) {
          for (final nameWord in nameWords) {
            // Check if words match (allowing for plural differences)
            if (nameWord.contains(queryWord) || queryWord.contains(nameWord)) {
              matchedWords++;
              break;
            }
          }
        }
        
        final matchPercentage = queryWords.isEmpty ? 0 : (matchedWords / queryWords.length);
        return matchPercentage >= 0.5;
      }).toList();
    } catch (e) {
      AppLogger.error('Error searching formulas by normalized name', e);
      return [];
    }
  }

  /// Search by normalized keyword for better matching
  List<FormulaResult> _searchByNormalizedKeyword(String normalizedQuery) {
    try {
      final queryWords = normalizedQuery.split(' ').where((w) => w.isNotEmpty).toList();
      
      return _formulas.where((formula) {
        final normalizedName = _normalizeText(formula.name);
        final normalizedDesc = _normalizeText(formula.description);
        final normalizedExample = _normalizeText(formula.example);
        
        // Exact substring match
        if (normalizedDesc.contains(normalizedQuery) ||
            normalizedName.contains(normalizedQuery) ||
            normalizedExample.contains(normalizedQuery)) {
          return true;
        }
        
        // Word-based matching for description and example
        final allText = '$normalizedName $normalizedDesc $normalizedExample';
        int matchedWords = 0;
        for (final queryWord in queryWords) {
          if (allText.contains(queryWord)) {
            matchedWords++;
          }
        }
        
        final matchPercentage = queryWords.isEmpty ? 0 : (matchedWords / queryWords.length);
        return matchPercentage >= 0.5;
      }).toList();
    } catch (e) {
      AppLogger.error('Error searching formulas by normalized keyword', e);
      return [];
    }
  }

  /// Gets all unique categories
  List<String> getCategories() {
    try {
      final categories = <String>{};
      for (final formula in _formulas) {
        categories.add(formula.category);
      }
      return categories.toList()..sort();
    } catch (e) {
      AppLogger.error('Error getting categories', e);
      return [];
    }
  }

  /// Gets formula count
  int getFormulaCount() {
    return _formulas.length;
  }

  /// Gets formula count by category
  int getFormulaCountByCategory(String category) {
    try {
      return _formulas.where((formula) => formula.category == category).length;
    } catch (e) {
      AppLogger.error('Error getting formula count by category', e);
      return 0;
    }
  }

  /// Toggles favorite status for a formula
  Future<void> toggleFavorite(String formulaId) async {
    try {
      final formula = _formulas.firstWhere((f) => f.id == formulaId);
      formula.isFavorite = !formula.isFavorite;
      
      // Save to local storage
      await _saveFavorites();
      
      AppLogger.info('Toggled favorite for ${formula.name}');
    } catch (e) {
      AppLogger.error('Error toggling favorite', e);
    }
  }

  /// Saves favorites to local storage
  Future<void> _saveFavorites() async {
    try {
      if (_storageService == null) return;
      
      final favoriteIds = _formulas
          .where((formula) => formula.isFavorite)
          .map((formula) => formula.id)
          .toList();
      
      await _storageService.saveFavorites(favoriteIds);
    } catch (e) {
      AppLogger.error('Error saving favorites', e);
    }
  }

  /// Gets all favorite formulas
  List<FormulaResult> getFavorites() {
    return _formulas.where((formula) => formula.isFavorite).toList();
  }
}
