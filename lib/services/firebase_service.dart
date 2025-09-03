import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'tasks';

  // Add a new task
  static Future<String> addTask(Task task) async {
    try {
      final docRef = await _firestore.collection(_collection).add(task.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  // Get all tasks
  static Stream<List<Task>> getTasks() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Task.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // Update task
  static Future<void> updateTask(Task task) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(task.id)
          .update(task.toMap());
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  // Delete task
  static Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection(_collection).doc(taskId).delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  // Toggle task completion status
  static Future<void> toggleTaskStatus(String taskId, bool isCompleted) async {
    try {
      await _firestore.collection(_collection).doc(taskId).update({
        'isCompleted': isCompleted,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to toggle task status: $e');
    }
  }
}
