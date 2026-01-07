class FormulaResult {
  final String id;
  final String category;
  final String name;
  final String formula;
  final String description;
  final String example;
  bool isFavorite;

  FormulaResult({
    required this.id,
    required this.category,
    required this.name,
    required this.formula,
    required this.description,
    required this.example,
    this.isFavorite = false,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'name': name,
      'formula': formula,
      'description': description,
      'example': example,
      'isFavorite': isFavorite,
    };
  }

  // Create from JSON
  factory FormulaResult.fromJson(Map<String, dynamic> json) {
    return FormulaResult(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? '',
      name: json['name'] as String? ?? '',
      formula: json['formula'] as String? ?? '',
      description: json['description'] as String? ?? '',
      example: json['example'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  // Create a copy with modified fields
  FormulaResult copyWith({
    String? id,
    String? category,
    String? name,
    String? formula,
    String? description,
    String? example,
    bool? isFavorite,
  }) {
    return FormulaResult(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      formula: formula ?? this.formula,
      description: description ?? this.description,
      example: example ?? this.example,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() => 'FormulaResult(id: $id, name: $name, category: $category)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FormulaResult &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
