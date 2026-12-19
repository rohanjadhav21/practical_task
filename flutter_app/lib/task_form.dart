import 'package:flutter/material.dart';
import 'api.dart';

class TaskFormScreen extends StatefulWidget {
  final Map? task;
  const TaskFormScreen({super.key, this.task});
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  String priority = 'Medium';
  DateTime dueDate = DateTime.now().add(const Duration(days: 1));
  bool saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      title.text = widget.task!['title'] ?? '';
      description.text = widget.task!['description'] ?? '';
      priority = widget.task!['priority'] ?? 'Medium';
      dueDate = DateTime.parse(widget.task!['dueDate']).toLocal();
    }
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(context: context, initialDate: dueDate,
      firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(dueDate));
    if (time == null) return;
    setState(() => dueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> save() async {
    if (title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter task title')));
      return;
    }
    setState(() => saving = true);
    try {
      await Api.saveTask({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'priority': priority,
        'dueDate': dueDate.toUtc().toIso8601String(),
      }, id: widget.task?['_id']);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() { title.dispose(); description.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.task == null ? 'Add Task' : 'Edit Task')),
      body: Padding(padding: const EdgeInsets.all(20), child: ListView(children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
        TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
        DropdownButtonFormField<String>(value: priority, decoration: const InputDecoration(labelText: 'Priority'),
          items: ['Low', 'Medium', 'High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
          onChanged: (value) { if (value != null) setState(() => priority = value); }),
        ListTile(title: const Text('Due date and time'), subtitle: Text(dueDate.toString()),
          trailing: const Icon(Icons.calendar_month), onTap: chooseDate),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: saving ? null : save, child: Text(saving ? 'Saving...' : 'Save')),
      ])));
  }
}
