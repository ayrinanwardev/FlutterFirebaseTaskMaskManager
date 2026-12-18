import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task;
  const AddEditTaskScreen({super.key, this.task});
  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}
class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime _dueDate;
  late String _priority;
  bool _saving = false;
  @override
  void initState() {
    super.initState(); final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _dueDate = task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _priority = task?.priority ?? 'Medium';
  }
  @override
  void dispose() { _title.dispose(); _description.dispose(); super.dispose(); }
  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _dueDate.isBefore(DateTime.now()) ? DateTime.now() : _dueDate, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime(2100));
    if (picked != null) setState(() => _dueDate = DateTime(picked.year, picked.month, picked.day, 23, 59));
  }
  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final provider = context.read<TaskProvider>();
      if (widget.task == null) {
        await provider.addTask(title: _title.text, description: _description.text, dueDate: _dueDate, priority: _priority);
      } else {
        await provider.updateTask(widget.task!.copyWith(title: _title.text.trim(), description: _description.text.trim(), dueDate: _dueDate, priority: _priority));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save task: $e')));
    } finally { if (mounted) setState(() => _saving = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.task == null ? 'Add task' : 'Edit task')), body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Form(key: _key, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('Task title', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), TextFormField(controller: _title, decoration: const InputDecoration(hintText: 'What needs to be done?'), validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null),
    const SizedBox(height: 18), const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), TextFormField(controller: _description, maxLines: 4, decoration: const InputDecoration(hintText: 'Add some details...')),
    const SizedBox(height: 18), const Text('Due date', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today_outlined), label: Text(DateFormat('EEE, dd MMM yyyy').format(_dueDate)), style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(15), alignment: Alignment.centerLeft)),
    const SizedBox(height: 18), const Text('Priority', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), DropdownButtonFormField<String>(value: _priority, decoration: const InputDecoration(), items: ['Low', 'Medium', 'High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => setState(() => _priority = v ?? 'Medium')),
    const SizedBox(height: 28), FilledButton(onPressed: _saving ? null : _save, style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)), child: _saving ? const CircularProgressIndicator() : Text(widget.task == null ? 'Create task' : 'Save changes')),
  ]))));
}
