class HistoryItem {
  final String id;
  final String formulaId;
  final String formulaName;
  final String category;
  final String extractedText;
  final DateTime timestamp;
  final String imagePath;

  HistoryItem({
    required this.id,
    required this.formulaId,
    required this.formulaName,
    required this.category,
    required this.extractedText,
    required this.timestamp,
    required this.imagePath,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'formulaId': formulaId,
      'formulaName': formulaName,
      'category': category,
      'extractedText': extractedText,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  // Create from JSON
  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] as String? ?? '',
      formulaId: json['formulaId'] as String? ?? '',
      formulaName: json['formulaName'] as String? ?? '',
      category: json['category'] as String? ?? '',
      extractedText: json['extractedText'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      imagePath: json['imagePath'] as String? ?? '',
    );
  }

  // Create a copy with modified fields
  HistoryItem copyWith({
    String? id,
    String? formulaId,
    String? formulaName,
    String? category,
    String? extractedText,
    DateTime? timestamp,
    String? imagePath,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      formulaId: formulaId ?? this.formulaId,
      formulaName: formulaName ?? this.formulaName,
      category: category ?? this.category,
      extractedText: extractedText ?? this.extractedText,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  String toString() =>
      'HistoryItem(id: $id, formulaName: $formulaName, timestamp: $timestamp)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
