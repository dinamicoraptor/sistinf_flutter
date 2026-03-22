import 'package:flutter/material.dart';
import '../models/task.dart';
import 'package:uuid/uuid.dart';

class AddTaskDialog extends StatefulWidget {
  final Function(Task) onTaskSaved;
  final Task? taskToEdit;

  const AddTaskDialog({Key? key, required this.onTaskSaved, this.taskToEdit}) : super(key: key);

  @override
  _AddTaskDialogState createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _uuid = Uuid();
  
  DateTime? _startTime;
  DateTime? _endTime;
  DateTime? _notificationTime;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descriptionController = TextEditingController(text: widget.taskToEdit?.description ?? '');
    _startTime = widget.taskToEdit?.startTime;
    _endTime = widget.taskToEdit?.endTime;
    _notificationTime = widget.taskToEdit?.notificationTime;
  }

  Future<void> _pickDateTime(BuildContext context, Function(DateTime) onPicked, DateTime? initialDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      final initialTime = initialDate != null 
          ? TimeOfDay(hour: initialDate.hour, minute: initialDate.minute)
          : TimeOfDay.now();
      
      final time = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );
      if (time != null) {
        onPicked(DateTime(date.year, date.month, date.day, time.hour, time.minute));
      }
    }
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty) return;

    final savedTask = Task(
      id: widget.taskToEdit?.id ?? _uuid.v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      isCompleted: widget.taskToEdit?.isCompleted ?? false,
      createdAt: widget.taskToEdit?.createdAt ?? DateTime.now(),
      startTime: _startTime,
      endTime: _endTime,
      notificationTime: _notificationTime,
    );

    widget.onTaskSaved(savedTask);
    Navigator.of(context).pop();
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'No establecido';
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.taskToEdit != null;
    
    return AlertDialog(
      title: Text(isEditing ? 'Editar Tarea' : 'Nueva Tarea'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
              autofocus: !isEditing,
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Inicio:'),
                TextButton(
                  onPressed: () => _pickDateTime(context, (dt) => setState(() => _startTime = dt), _startTime),
                  child: Text(_formatDateTime(_startTime)),
                )
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Fin:'),
                TextButton(
                  onPressed: () => _pickDateTime(context, (dt) => setState(() => _endTime = dt), _endTime),
                  child: Text(_formatDateTime(_endTime)),
                )
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Aviso:'),
                TextButton(
                  onPressed: () => _pickDateTime(context, (dt) => setState(() => _notificationTime = dt), _notificationTime),
                  child: Text(_formatDateTime(_notificationTime)),
                )
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Guardar' : 'Añadir'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
