import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import 'add_edit_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailsScreen({super.key, required this.taskId});
  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}
class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Future<TaskModel?> _future;
  @override
  void initState() { super.initState(); _future = context.read<TaskProvider>().getTask(widget.taskId); }
  Future<void> _reload() async { setState(() => _future = context.read<TaskProvider>().getTask(widget.taskId)); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Task details'), actions: [IconButton(onPressed: () async { final task = await _future; if (task != null && mounted) { await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task))); await _reload(); } }, icon: const Icon(Icons.edit_outlined)), IconButton(onPressed: () async { await context.read<TaskProvider>().deleteTask(widget.taskId); if (mounted) Navigator.pop(context); }, icon: const Icon(Icons.delete_outline))]), body: FutureBuilder<TaskModel?>(future: _future, builder: (_, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
    final task = snapshot.data;
    if (task == null) return const Center(child: Text('Task not found.'));
    return ListView(padding: const EdgeInsets.all(22), children: [Text(task.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 14), Text(task.description.isEmpty ? 'No description provided.' : task.description, style: const TextStyle(fontSize: 16, height: 1.5)), const SizedBox(height: 26), _detail('Due date', DateFormat('EEEE, dd MMMM yyyy').format(task.dueDate), Icons.calendar_today_outlined), _detail('Priority', task.priority, Icons.flag_outlined), _detail('Created', DateFormat('dd MMM yyyy, hh:mm a').format(task.createdAt), Icons.access_time), const SizedBox(height: 20), SwitchListTile(value: task.isCompleted, onChanged: (_) async { await context.read<TaskProvider>().toggleCompleted(task); await _reload(); }, title: const Text('Completed'), contentPadding: EdgeInsets.zero),]);
  }));
  Widget _detail(String title, String value, IconData icon) => Card(child: ListTile(leading: Icon(icon, color: const Color(0xFF5B5FEF)), title: Text(title, style: const TextStyle(color: Colors.black54, fontSize: 12)), subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))));
}
