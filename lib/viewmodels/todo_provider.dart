import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  final DatabaseReference _dbRef =
      FirebaseDatabase.instance.ref().child('todos');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Todo> _todos = [];
  List<Todo> get todos => _todos;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchTodos() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final event =
      await _dbRef.orderByChild('userId').equalTo(user.uid).once();

      final snapshot = event.snapshot;

      _todos.clear();

      if (snapshot.exists) {
        final data = snapshot.value;

        if (data is Map) {
          data.forEach((key, value) {
            if (value is Map) {
              _todos.add(
                Todo.fromMap(Map<String, dynamic>.from(value), key.toString()),
              );
            }
          });
        }

        _todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      debugPrint("Error fetching todos: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTodo(String title, String description) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final newTodoRef = _dbRef.push();
      final todo = Todo(
        id: newTodoRef.key!,
        title: title,
        description: description,
        userId: user.uid,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );

      await newTodoRef.set(todo.toMap());
      _todos.insert(0, todo);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding todo: $e");
    }
  }

  Future<void> updateTodo(
      Todo todo, String newTitle, String newDescription) async {
    try {
      await _dbRef.child(todo.id).update({
        'title': newTitle,
        'description': newDescription,
      });

      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index].title = newTitle;
        _todos[index].description = newDescription;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating todo: $e");
    }
  }

  Future<void> toggleTodoCompletion(Todo todo) async {
    try {
      final newStatus = !todo.isCompleted;
      await _dbRef.child(todo.id).update({
        'isCompleted': newStatus,
      });

      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index].isCompleted = newStatus;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error toggling completion: $e");
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      await _dbRef.child(id).remove();
      _todos.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting todo: $e");
    }
  }

  void clearTodos() {
    _todos.clear();
    notifyListeners();
  }
}
