class SecureNote {
  final String id;
  final String title;
  final String content;
  final String type;
  final String? icon;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  SecureNote({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    this.icon,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SecureNote.fromJson(Map<String, dynamic> json) {
    try {
      return SecureNote(
        id: json['id'].toString(),
        title: json['title'] ?? '',
        content: json['content'] ?? '',
        type: json['type'] ?? 'other',
        icon: json['icon'],
        // ✅ Safe boolean parsing
        isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
        // ✅ Safe DateTime parsing
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'])
            : DateTime.now(),
      );
    } catch (e) {
      print('❌ Error parsing SecureNote: $e');
      print('JSON: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type,
      'icon': icon,
      'is_favorite': isFavorite,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SecureNote copyWith({
    String? id,
    String? title,
    String? content,
    String? type,
    String? icon,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SecureNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}