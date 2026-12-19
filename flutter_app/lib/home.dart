import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'api.dart';
import 'task_form.dart';
import 'profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List tasks = [];
  bool loading = true;
  String search = '';
  String status = 'all';
  String priority = '';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    setState(() => loading = true);
    try {
      final result = await Api.getTasks(search: search, status: status, priority: priority);
      if (mounted) setState(() => tasks = result);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> editTask(Map task) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)));
    loadTasks();
  }

  Future<void> addTask() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskFormScreen()));
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((t) => t['completed'] == false).length;
    final completed = tasks.where((t) => t['completed'] == true).length;
    final overdue = tasks.where((t) => t['completed'] == false && DateTime.parse(t['dueDate']).isBefore(DateTime.now())).length;
    final upcoming = tasks.where((t) {
      final date = DateTime.parse(t['dueDate']);
      return t['completed'] == false && !date.isBefore(DateTime.now()) && date.isBefore(DateTime.now().add(const Duration(days: 7)));
    }).length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks'), actions: [
        IconButton(icon: const Icon(Icons.person), onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          loadTasks();
        }),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: addTask, child: const Icon(Icons.add)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            _count('Pending', pending), _count('Completed', completed),
            _count('Overdue', overdue), _count('Upcoming (7d)', upcoming),
          ]),
          TextField(
            decoration: const InputDecoration(labelText: 'Search title or description', prefixIcon: Icon(Icons.search)),
            onChanged: (value) { search = value; loadTasks(); },
          ),
          Row(children: [
            Expanded(child: DropdownButtonFormField<String>(
              value: status, decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'completed', child: Text('Completed')),
              ],
              onChanged: (value) { status = value!; loadTasks(); },
            )),
            const SizedBox(width: 10),
            Expanded(child: DropdownButtonFormField<String>(
              value: priority, decoration: const InputDecoration(labelText: 'Priority'),
              items: const [
                DropdownMenuItem(value: '', child: Text('All')),
                DropdownMenuItem(value: 'Low', child: Text('Low')),
                DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                DropdownMenuItem(value: 'High', child: Text('High')),
              ],
              onChanged: (value) { priority = value!; loadTasks(); },
            )),
          ]),
        ])),
        Expanded(child: loading ? const Center(child: CircularProgressIndicator()) :
          tasks.isEmpty ? const Center(child: Text('No tasks found')) :
          RefreshIndicator(onRefresh: loadTasks, child: ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              final due = DateTime.parse(task['dueDate']).toLocal();
              final isOverdue = !task['completed'] && due.isBefore(DateTime.now());
              return Card(child: ListTile(
                leading: Checkbox(value: task['completed'], onChanged: (value) async {
                  await Api.setCompleted(task['_id'], value!); loadTasks();
                }),
                title: Text(task['title'], style: TextStyle(
                  decoration: task['completed'] ? TextDecoration.lineThrough : null)),
                subtitle: Text('${task['priority']} • ${DateFormat('dd MMM yyyy, hh:mm a').format(due)}${isOverdue ? ' • OVERDUE' : ''}'),
                onTap: () => editTask(task),
                trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
                  await Api.deleteTask(task['_id']); loadTasks();
                }),
              ));
            },
          )),
        ),
      ]),
    );
  }

  Widget _count(String label, int number) => Chip(label: Text('$label: $number'));
}
