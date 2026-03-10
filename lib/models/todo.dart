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

  factory Todo.fromMap(Map map, String id) {
    return Todo(
      id: id,
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      isCompleted: map['isCompleted'] == true,
      userId: map['userId']?.toString() ?? '',
      createdAt: map['createdAt']?.toString() ?? '',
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
