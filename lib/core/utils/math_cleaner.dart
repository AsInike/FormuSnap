import 'logger.dart';

class MathCleaner {
  /// Cleans OCR noise and normalizes mathematical expressions
  static String cleanMathText(String rawText) {
    AppLogger.info('Cleaning math text: $rawText');

    var cleaned = rawText.trim();

    // Remove common OCR noise
    cleaned = cleaned.replaceAll(RegExp(r'[^\w\s\+\-\*/\(\)\^\=\.\,]'), '');
    
    // Fix common OCR mistakes for numbers (but not in words)
    // Replace O with 0 only when surrounded by digits or operators
    cleaned = cleaned.replaceAll(RegExp(r'(\d)O(\d)'), r'$10$2');
    cleaned = cleaned.replaceAll(RegExp(r'O(\d)'), r'0$1');
    cleaned = cleaned.replaceAll(RegExp(r'(\d)O'), r'$10');
    
    // Fix capital I to 1 only when surrounded by digits
    cleaned = cleaned.replaceAll(RegExp(r'(\d)I(\d)'), r'$11$2');
    
    // DON'T convert lowercase 'l' to '1' - formula names use letters!
    // DON'T convert 'O' to '0' in words - keep letters as letters

    // Normalize spaces
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    // Remove trailing/leading spaces
    cleaned = cleaned.trim();

    // Convert common LaTeX patterns
    cleaned = _convertLatexPatterns(cleaned);

    AppLogger.info('Cleaned text: $cleaned');
    return cleaned;
  }

  /// Detects mathematical symbols in text
  static List<String> detectMathSymbols(String text) {
    final symbols = <String>{};

    // Common math symbols
    final mathPatterns = [
      'sqrt',
      'pi',
      'theta',
      'alpha',
      'beta',
      'gamma',
      'delta',
      'sigma',
      'integral',
      'sum',
      'product',
      'limit',
      'infinity',
      'exponential',
      'sin',
      'cos',
      'tan',
      'log',
      'ln',
    ];

    for (final pattern in mathPatterns) {
      if (text.toLowerCase().contains(pattern)) {
        symbols.add(pattern);
      }
    }

    // Also detect common operators
    if (text.contains('+')) symbols.add('plus');
    if (text.contains('-')) symbols.add('minus');
    if (text.contains('*')) symbols.add('multiply');
    if (text.contains('/')) symbols.add('divide');
    if (text.contains('^')) symbols.add('power');
    if (text.contains('=')) symbols.add('equals');

    AppLogger.info('Detected symbols: $symbols');
    return symbols.toList();
  }

  /// Converts LaTeX patterns to readable text
  static String _convertLatexPatterns(String text) {
    var result = text;

    // Common replacements
    result = result.replaceAll(r'\sqrt', 'sqrt');
    result = result.replaceAll(r'\pi', 'pi');
    result = result.replaceAll(r'\theta', 'theta');
    result = result.replaceAll(r'\alpha', 'alpha');
    result = result.replaceAll(r'\beta', 'beta');
    result = result.replaceAll(r'\gamma', 'gamma');
    result = result.replaceAll(r'\Delta', 'Delta');
    result = result.replaceAll(r'\Sigma', 'Sigma');
    result = result.replaceAll(r'\int', 'integral');
    result = result.replaceAll(r'\sum', 'sum');
    result = result.replaceAll(r'\lim', 'limit');
    result = result.replaceAll(r'\infty', 'infinity');

    // Remove curly braces
    result = result.replaceAll('{', '');
    result = result.replaceAll('}', '');

    return result;
  }

  /// Calculates similarity between two strings (Levenshtein distance)
  static double calculateSimilarity(String str1, String str2) {
    final s1 = str1.toLowerCase().replaceAll(RegExp(r'\s+'), '');
    final s2 = str2.toLowerCase().replaceAll(RegExp(r'\s+'), '');

    final distance = _levenshteinDistance(s1, s2);
    final maxLen = (s1.length > s2.length) ? s1.length : s2.length;

    if (maxLen == 0) return 1.0;

    final similarity = 1.0 - (distance / maxLen);
    return similarity;
  }

  /// Levenshtein distance algorithm
  static int _levenshteinDistance(String s1, String s2) {
    final len1 = s1.length;
    final len2 = s2.length;
    final d = List<List<int>>.generate(len1 + 1, (_) => List<int>.filled(len2 + 1, 0));

    for (int i = 0; i <= len1; i++) {
      d[i][0] = i;
    }

    for (int j = 0; j <= len2; j++) {
      d[0][j] = j;
    }

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        d[i][j] = (d[i - 1][j] + 1) < (d[i][j - 1] + 1)
            ? (d[i - 1][j] + 1)
            : (d[i][j - 1] + 1);
        d[i][j] = d[i][j] < (d[i - 1][j - 1] + cost) ? d[i][j] : (d[i - 1][j - 1] + cost);
      }
    }

    return d[len1][len2];
  }
}
