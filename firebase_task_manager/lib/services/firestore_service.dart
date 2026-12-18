import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _tasks => _db.collection('tasks');

  Stream<List<TaskModel>> watchTasks(String userId) => _tasks.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
    final items = snapshot.docs.map(TaskModel.fromFirestore).toList();
    items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  });

  Future<String> addTask({required String userId, required String title, required String description, required DateTime dueDate, required String priority}) async {
    final doc = await _tasks.add({
      'title': title.trim(), 'description': description.trim(), 'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority, 'isCompleted': false, 'createdAt': FieldValue.serverTimestamp(), 'userId': userId,
    });
    return doc.id;
  }

  Future<void> updateTask(TaskModel task) => _tasks.doc(task.id).update(task.toMap());
  Future<void> deleteTask(String id) => _tasks.doc(id).delete();
  Future<TaskModel?> getTask(String id) async {
    final doc = await _tasks.doc(id).get();
    return doc.exists ? TaskModel.fromFirestore(doc) : null;
  }
}
