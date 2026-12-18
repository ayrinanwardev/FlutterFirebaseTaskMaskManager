import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final ValueChanged<bool?> onChanged;
  const TaskCard({super.key, required this.task, required this.onTap, required this.onChanged});
  Color get priorityColor => task.priority == 'High' ? Colors.red : task.priority == 'Low' ? Colors.green : Colors.orange;
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), child: Row(children: [
    Checkbox(value: task.isCompleted, onChanged: onChanged, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))),
    const SizedBox(width: 6), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(task.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, decoration: task.isCompleted ? TextDecoration.lineThrough : null, color: task.isCompleted ? Colors.black45 : null)), if (task.description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(task.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54))), const SizedBox(height: 8), Row(children: [Icon(Icons.calendar_today_outlined, size: 13, color: Colors.grey.shade600), const SizedBox(width: 5), Text(DateFormat('dd MMM').format(task.dueDate), style: const TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(width: 12), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: priorityColor.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text(task.priority, style: TextStyle(fontSize: 11, color: priorityColor, fontWeight: FontWeight.w600)))])])), const Icon(Icons.chevron_right, color: Colors.grey),
  ]))));
}
