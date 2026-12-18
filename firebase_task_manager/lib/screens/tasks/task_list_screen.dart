import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/task_card.dart';
import 'add_edit_task_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;
    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks', style: TextStyle(fontWeight: FontWeight.bold)), actions: [IconButton(tooltip: 'Sign out', onPressed: () => context.read<AuthProvider>().signOut(), icon: const Icon(Icons.logout))]),
      body: RefreshIndicator(onRefresh: () async { await Future<void>.delayed(const Duration(milliseconds: 300)); }, child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 100), children: [
        Text('Hello, ${auth.user?.displayName?.split(' ').first ?? auth.user?.email?.split('@').first ?? 'there'} 👋', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5), const Text('Let’s make today productive.', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 22), Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF5B5FEF), borderRadius: BorderRadius.circular(20)), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Your progress', style: TextStyle(color: Colors.white70)), const SizedBox(height: 7), Text('${tasks.where((t) => t.isCompleted).length} of ${tasks.length} tasks completed', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold))])), const Icon(Icons.task_alt_rounded, size: 45, color: Colors.white)])),
        const SizedBox(height: 26), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('All tasks', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), Text('${tasks.length} total', style: const TextStyle(color: Colors.black54))]),
        const SizedBox(height: 12),
        if (provider.isLoading) const Padding(padding: EdgeInsets.all(35), child: Center(child: CircularProgressIndicator()))
        else if (provider.error != null) Text('Could not load tasks: ${provider.error}')
        else if (tasks.isEmpty) const Padding(padding: EdgeInsets.all(35), child: Column(children: [Icon(Icons.inbox_outlined, size: 55, color: Colors.black26), SizedBox(height: 12), Text('No tasks yet', style: TextStyle(fontWeight: FontWeight.w600)), Text('Tap + to add your first task.', style: TextStyle(color: Colors.black54))]))
        else ...tasks.map((task) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TaskCard(task: task, onTap: () => Navigator.pushNamed(context, '/task-details', arguments: task.id), onChanged: (_) => context.read<TaskProvider>().toggleCompleted(task)))),
      ])),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditTaskScreen())), icon: const Icon(Icons.add), label: const Text('Add task')),
    );
  }
}
