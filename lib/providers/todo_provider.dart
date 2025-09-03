import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/firebase_service.dart';

class TodoProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Add a new task
  Future<void> addTask(String title, String description) async {
    if (title.trim().isEmpty) {
      _setError('Task title cannot be empty');
      return;
    }

    _setLoading(true);
    _setError(null);

    try {
      final now = DateTime.now();
      final task = Task(
        id: '', // Will be set by Firebase
        title: title.trim(),
        description: description.trim(),
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );

      await FirebaseService.addTask(task);
    } catch (e) {
      _setError('Failed to add task: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update task
  Future<void> updateTask(Task task) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedTask = task.copyWith(updatedAt: DateTime.now());
      await FirebaseService.updateTask(updatedTask);
    } catch (e) {
      _setError('Failed to update task: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Delete task
  Future<void> deleteTask(String taskId) async {
    _setLoading(true);
    _setError(null);

    try {
      await FirebaseService.deleteTask(taskId);
    } catch (e) {
      _setError('Failed to delete task: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Toggle task completion status
  Future<void> toggleTaskStatus(String taskId, bool isCompleted) async {
    _setLoading(true);
    _setError(null);

    try {
      await FirebaseService.toggleTaskStatus(taskId, isCompleted);
    } catch (e) {
      _setError('Failed to toggle task status: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Clear error
  void clearError() {
    _setError(null);
  }
}
