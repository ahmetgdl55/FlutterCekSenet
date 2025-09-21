class Document {
  final String id;
  final String bordroNo;
  final String scNo;
  final DocumentType tip;
  final String? onYuzPath;
  final String? arkaYuzPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Document({
    required this.id,
    required this.bordroNo,
    required this.scNo,
    required this.tip,
    this.onYuzPath,
    this.arkaYuzPath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      bordroNo: json['bordroNo'],
      scNo: json['scNo'],
      tip: DocumentType.values[json['tip']],
      onYuzPath: json['onYuzPath'],
      arkaYuzPath: json['arkaYuzPath'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bordroNo': bordroNo,
      'scNo': scNo,
      'tip': tip.index,
      'onYuzPath': onYuzPath,
      'arkaYuzPath': arkaYuzPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Document copyWith({
    String? id,
    String? bordroNo,
    String? scNo,
    DocumentType? tip,
    String? onYuzPath,
    String? arkaYuzPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Document(
      id: id ?? this.id,
      bordroNo: bordroNo ?? this.bordroNo,
      scNo: scNo ?? this.scNo,
      tip: tip ?? this.tip,
      onYuzPath: onYuzPath ?? this.onYuzPath,
      arkaYuzPath: arkaYuzPath ?? this.arkaYuzPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum DocumentType {
  cek(0, 'Çek'),
  senet(1, 'Senet');

  const DocumentType(this.value, this.displayName);
  final int value;
  final String displayName;

  static DocumentType fromValue(int value) {
    return DocumentType.values.firstWhere((type) => type.value == value);
  }
}
