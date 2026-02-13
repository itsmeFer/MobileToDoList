class TodoItem {
  final String id;
  final String title;
  final bool isCompleted;
  final String category;
  final String priority;
  final DateTime? dueDate;
  final DateTime createdAt;
  final String? description;

  TodoItem({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.category,
    required this.priority,
    this.dueDate,
    required this.createdAt,
    this.description,
  });

  // Tambahkan fromJson
  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'].toString(),
      title: json['title'],
      isCompleted: json['is_completed'] ?? false,
      category: json['category'],
      priority: json['priority'],
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      description: json['description'],
    );
  }

  // Tambahkan toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'is_completed': isCompleted,
      'due_date': dueDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  TodoItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? category,
    String? priority,
    DateTime? dueDate,
    DateTime? createdAt,
    String? description,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
    );
  }
}