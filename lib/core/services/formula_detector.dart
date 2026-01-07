import 'package:project/data/models/formula_result.dart';
import '../utils/logger.dart';
import '../utils/math_cleaner.dart';

class FormulaDetector {
  /// Detects and matches formulas based on extracted text
  /// Returns a list of matching formulas sorted by similarity
  List<FormulaResult> detectFormulas(
    String extractedText,
    List<FormulaResult> availableFormulas,
  ) {
    try {
      AppLogger.info('Detecting formulas for text: $extractedText');

      final matches = <MapEntry<FormulaResult, double>>[];

      // Calculate similarity for each formula
      for (final formula in availableFormulas) {
        final formulaSimilarity1 =
            MathCleaner.calculateSimilarity(extractedText, formula.formula);
        final formulaSimilarity2 =
            MathCleaner.calculateSimilarity(extractedText, formula.name);
        final formulaSimilarity3 =
            MathCleaner.calculateSimilarity(extractedText, formula.description);

        final maxSimilarity =
            [formulaSimilarity1, formulaSimilarity2, formulaSimilarity3].reduce(
          (value, element) => value > element ? value : element,
        );

        if (maxSimilarity > 0.4) {
          // Threshold for match
          matches.add(MapEntry(formula, maxSimilarity));
        }
      }

      // Sort by similarity (highest first)
      matches.sort((a, b) => b.value.compareTo(a.value));

      AppLogger.info('Found ${matches.length} matching formulas');

      return matches.map((entry) => entry.key).toList();
    } catch (e) {
      AppLogger.error('Error detecting formulas', e);
      return [];
    }
  }

  /// Detects best matching formula
  FormulaResult? detectBestFormula(
    String extractedText,
    List<FormulaResult> availableFormulas,
  ) {
    final matches = detectFormulas(extractedText, availableFormulas);
    return matches.isNotEmpty ? matches.first : null;
  }

  /// Detects formulas by category
  List<FormulaResult> detectFormulasByCategory(
    String extractedText,
    List<FormulaResult> availableFormulas,
    String category,
  ) {
    final categoryFormulas =
        availableFormulas.where((f) => f.category == category).toList();
    return detectFormulas(extractedText, categoryFormulas);
  }

  /// Extracts keywords from text for advanced search
  List<String> extractKeywords(String text) {
    final keywords = <String>[];
    final words = text.split(RegExp(r'\s+'));

    for (final word in words) {
      if (word.length > 2) {
        keywords.add(word.toLowerCase());
      }
    }

    return keywords;
  }
}
