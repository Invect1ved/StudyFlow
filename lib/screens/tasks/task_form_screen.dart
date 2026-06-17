import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/study_task.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _subjectId;
  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.newTask;
  StudyTask? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.taskId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _load() {
    final storage = context.storage;
    try {
      _existing = storage.tasks.firstWhere((t) => t.id == widget.taskId);
      _titleController.text = _existing!.title;
      _descriptionController.text = _existing!.description;
      _subjectId = _existing!.subjectId;
      _deadline = _existing!.deadline;
      _priority = _existing!.priority;
      _status = _existing!.status;
      setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final storage = context.storage;
    final userId = storage.currentUser!.id;

    if (_existing != null) {
      _existing!
        ..title = _titleController.text.trim()
        ..description = _descriptionController.text.trim()
        ..subjectId = _subjectId
        ..deadline = _deadline
        ..priority = _priority
        ..status = _status;
      await storage.updateTask(_existing!);
    } else {
      await storage.addTask(StudyTask(
        id: const Uuid().v4(),
        userId: userId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        subjectId: _subjectId,
        deadline: _deadline,
        priority: _priority,
        status: _status,
      ));
    }

    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    if (_existing == null) return;
    await context.storage.deleteTask(_existing!.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final subjects = storage.subjects;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.taskId == null ? 'Новое задание' : 'Редактирование'),
            actions: [
              if (_existing != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _delete,
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Название'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Введите название' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Описание'),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  value: _subjectId,
                  decoration: const InputDecoration(labelText: 'Предмет'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Без предмета')),
                    ...subjects.map(
                      (s) => DropdownMenuItem(value: s.id, child: Text(s.title)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _subjectId = v),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Дедлайн'),
                  subtitle: Text(
                    DateFormat('d MMMM yyyy, HH:mm', 'ru').format(_deadline),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TaskPriority>(
                  value: _priority,
                  decoration: const InputDecoration(labelText: 'Приоритет'),
                  items: TaskPriority.values
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _priority = v ?? _priority),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TaskStatus>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Статус'),
                  items: TaskStatus.values
                      .where((s) => s != TaskStatus.overdue)
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.label),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Сохранить'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
