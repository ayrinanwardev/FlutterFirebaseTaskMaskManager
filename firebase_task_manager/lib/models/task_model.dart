import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final String priority;
  final bool isCompleted;
  final DateTime createdAt;
  final String userId;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
    required this.userId,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return TaskModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      priority: data['priority'] ?? 'Medium',
      isCompleted: data['isCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'dueDate': Timestamp.fromDate(dueDate),
    'priority': priority,
    'isCompleted': isCompleted,
    'createdAt': Timestamp.fromDate(createdAt),
    'userId': userId,
  };

  TaskModel copyWith({String? title, String? description, DateTime? dueDate, String? priority, bool? isCompleted}) => TaskModel(
    id: id, title: title ?? this.title, description: description ?? this.description,
    dueDate: dueDate ?? this.dueDate, priority: priority ?? this.priority,
    isCompleted: isCompleted ?? this.isCompleted, createdAt: createdAt, userId: userId,
  );
}
