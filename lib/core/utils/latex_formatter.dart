class LaTexFormatter {
  /// Formats a formula string to LaTeX format
  static String formatToLatex(String formula) {
    var result = formula;

    // Basic formatting
    result = result.replaceAll('sqrt(', r'\sqrt{');
    result = result.replaceAll('pi', r'\pi');
    result = result.replaceAll('theta', r'\theta');
    result = result.replaceAll('alpha', r'\alpha');
    result = result.replaceAll('beta', r'\beta');
    result = result.replaceAll('gamma', r'\gamma');

    // Superscript formatting
    result = _formatSuperscript(result);

    // Subscript formatting
    result = _formatSubscript(result);

    return result;
  }

  /// Formats superscripts (e.g., x^2 to x^{2})
  static String _formatSuperscript(String formula) {
    final regex = RegExp(r'\^(\w+)');
    return formula.replaceAllMapped(regex, (match) {
      final exponent = match.group(1);
      return '^{$exponent}';
    });
  }

  /// Formats subscripts (e.g., x_1 to x_{1})
  static String _formatSubscript(String formula) {
    final regex = RegExp(r'_(\w+)');
    return formula.replaceAllMapped(regex, (match) {
      final subscript = match.group(1);
      return '_{$subscript}';
    });
  }

  /// Converts formatted formula to plain text for display
  static String formatToPlainText(String formula) {
    var result = formula;

    result = result.replaceAll(r'\sqrt{', 'sqrt(');
    result = result.replaceAll(r'\pi', 'π');
    result = result.replaceAll(r'\theta', 'θ');
    result = result.replaceAll(r'\alpha', 'α');
    result = result.replaceAll(r'\beta', 'β');
    result = result.replaceAll(r'\gamma', 'γ');

    return result;
  }

  /// Checks if a string looks like a mathematical formula
  static bool looksLikeFormula(String text) {
    final mathIndicators = [
      RegExp(r'\d+\s*[\+\-\*/]\s*\d+'),
      RegExp(r'\w+\s*='),
      RegExp(r'\(.*\)'),
      RegExp(r'\^|\sqrt|sin|cos|tan|log|integral|sum'),
    ];

    for (final indicator in mathIndicators) {
      if (indicator.hasMatch(text)) {
        return true;
      }
    }

    return false;
  }
}
