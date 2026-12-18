import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';

class TaskProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<TaskModel>>? _subscription;
  List<TaskModel> tasks = [];
  bool isLoading = false;
  String? error;
  String? _userId;

  void setUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _subscription?.cancel();
    tasks = [];
    if (userId == null) { isLoading = false; notifyListeners(); return; }
    isLoading = true; notifyListeners();
    _subscription = _service.watchTasks(userId).listen((value) {
      tasks = value; isLoading = false; error = null; notifyListeners();
    }, onError: (e) { error = e.toString(); isLoading = false; notifyListeners(); });
  }

  Future<void> addTask({required String title, required String description, required DateTime dueDate, required String priority}) async {
    if (_userId == null) throw StateError('Please sign in first.');
    await _service.addTask(userId: _userId!, title: title, description: description, dueDate: dueDate, priority: priority);
  }
  Future<void> updateTask(TaskModel task) => _service.updateTask(task);
  Future<void> toggleCompleted(TaskModel task) => _service.updateTask(task.copyWith(isCompleted: !task.isCompleted));
  Future<void> deleteTask(String id) => _service.deleteTask(id);
  Future<TaskModel?> getTask(String id) => _service.getTask(id);
  @override
  void dispose() { _subscription?.cancel(); super.dispose(); }
}
