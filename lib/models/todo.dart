class Todo {
  String id;
  String title;
  String description;
  bool isCompleted;
  String userId;
  String createdAt;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.userId,
    required this.createdAt,
  });

  factory Todo.fromMap(Map<dynamic, dynamic> map, String id) {
    return Todo(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'userId': userId,
      'createdAt': createdAt,
    };
  }
}
