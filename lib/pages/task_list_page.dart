import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/sheets_api.dart';
import '../widgets/add_task_dialog.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({Key? key}) : super(key: key);

  @override
  _TaskListPageState createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  Future<void> _fetchTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await SheetsApi.getAllTasks();
      // Sort tasks by creation date
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      setState(() => _tasks = tasks);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar las tareas: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addTask(Task task) async {
    // Optimistic UI update
    setState(() {
      _tasks.insert(0, task);
    });
    
    final success = await SheetsApi.insertTask(task);
    if (!success) {
      if (!mounted) return;
      // Revert if failed
      setState(() {
        _tasks.removeWhere((t) => t.id == task.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al añadir la tarea')),
      );
    }
  }

  Future<void> _updateTaskInStateAndSheet(Task updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index == -1) return;
    
    final oldTask = _tasks[index];
    setState(() {
      _tasks[index] = updatedTask;
    });

    final success = await SheetsApi.updateTask(updatedTask);
    if (!success) {
      if (!mounted) return;
      setState(() {
        _tasks[index] = oldTask;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al actualizar la tarea')),
      );
    }
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await _updateTaskInStateAndSheet(updatedTask);
  }

  Future<void> _startTask(Task task) async {
    final updatedTask = task.copyWith(startTime: DateTime.now());
    await _updateTaskInStateAndSheet(updatedTask);
  }

  Future<void> _stopTask(Task task) async {
    final updatedTask = task.copyWith(
      endTime: DateTime.now(),
      isCompleted: true, // Auto-mark as completed when stopped
    );
    await _updateTaskInStateAndSheet(updatedTask);
  }

  Future<void> _deleteTask(Task task) async {
    // Optimistic UI update
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    setState(() {
      _tasks.removeAt(index);
    });

    final success = await SheetsApi.deleteTask(task.id);
    if (!success) {
      if (!mounted) return;
      // Revert if failed
      setState(() {
        _tasks.insert(index, task);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al borrar la tarea')),
      );
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AddTaskDialog(onTaskAdded: _addTask),
    );
  }

  Widget _buildTrailing(Task task) {
    if (task.startTime == null) {
      return IconButton(
        icon: const Icon(Icons.play_arrow, color: Colors.green),
        onPressed: () => _startTask(task),
        tooltip: 'Iniciar tarea',
      );
    } else if (task.endTime == null) {
      return IconButton(
        icon: const Icon(Icons.stop, color: Colors.red),
        onPressed: () => _stopTask(task),
        tooltip: 'Finalizar tarea',
      );
    } else {
      final duration = task.endTime!.difference(task.startTime!);
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      final hours = twoDigits(duration.inHours);
      final minutes = twoDigits(duration.inMinutes.remainder(60));
      final seconds = twoDigits(duration.inSeconds.remainder(60));
      return Text(
        '$hours:$minutes:$seconds',
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistinf Tareas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchTasks,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? const Center(child: Text('No hay tareas. ¡Añade una!'))
              : ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Dismissible(
                      key: Key(task.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _deleteTask(task),
                      child: ListTile(
                        leading: Checkbox(
                          value: task.isCompleted,
                          onChanged: (_) => _toggleTaskCompletion(task),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        subtitle: task.description.isNotEmpty
                            ? Text(task.description)
                            : null,
                        trailing: _buildTrailing(task),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
