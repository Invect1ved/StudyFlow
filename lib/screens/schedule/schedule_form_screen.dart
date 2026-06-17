import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/schedule_slot.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';

class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({super.key, this.slotId});

  final String? slotId;

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _subjectId;
  int _weekday = DateTime.now().weekday;
  final _startController = TextEditingController(text: '09:00');
  final _endController = TextEditingController(text: '10:30');
  final _roomController = TextEditingController();
  final _commentController = TextEditingController();
  ScheduleSlot? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.slotId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _load() {
    final storage = context.storage;
    try {
      _existing = storage.schedule.firstWhere((s) => s.id == widget.slotId);
    } catch (_) {
      return;
    }
    if (_existing != null) {
      _subjectId = _existing!.subjectId;
      _weekday = _existing!.weekday;
      _startController.text = _existing!.startTime;
      _endController.text = _existing!.endTime;
      _roomController.text = _existing!.room;
      _commentController.text = _existing!.comment;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _roomController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _subjectId == null) {
      if (_subjectId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Выберите предмет')),
        );
      }
      return;
    }

    final storage = context.storage;
    final userId = storage.currentUser!.id;

    if (_existing != null) {
      _existing!
        ..subjectId = _subjectId!
        ..weekday = _weekday
        ..startTime = _startController.text.trim()
        ..endTime = _endController.text.trim()
        ..room = _roomController.text.trim()
        ..comment = _commentController.text.trim();
      await storage.updateScheduleSlot(_existing!);
    } else {
      await storage.addScheduleSlot(ScheduleSlot(
        id: const Uuid().v4(),
        userId: userId,
        subjectId: _subjectId!,
        weekday: _weekday,
        startTime: _startController.text.trim(),
        endTime: _endController.text.trim(),
        room: _roomController.text.trim(),
        comment: _commentController.text.trim(),
      ));
    }

    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    if (_existing == null) return;
    await context.storage.deleteScheduleSlot(_existing!.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final subjects = storage.subjects;
        _subjectId ??= subjects.isNotEmpty ? subjects.first.id : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.slotId == null ? 'Новое занятие' : 'Редактирование'),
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
                if (subjects.isEmpty)
                  Card(
                    child: ListTile(
                      title: const Text('Сначала добавьте предмет'),
                      trailing: TextButton(
                        onPressed: () => context.push('/subjects/new'),
                        child: const Text('Добавить'),
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    value: _subjectId,
                    decoration: const InputDecoration(labelText: 'Предмет'),
                    items: subjects
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.title),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _subjectId = v),
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _weekday,
                  decoration: const InputDecoration(labelText: 'День недели'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Понедельник')),
                    DropdownMenuItem(value: 2, child: Text('Вторник')),
                    DropdownMenuItem(value: 3, child: Text('Среда')),
                    DropdownMenuItem(value: 4, child: Text('Четверг')),
                    DropdownMenuItem(value: 5, child: Text('Пятница')),
                    DropdownMenuItem(value: 6, child: Text('Суббота')),
                    DropdownMenuItem(value: 7, child: Text('Воскресенье')),
                  ],
                  onChanged: (v) => setState(() => _weekday = v ?? 1),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _startController,
                        decoration: const InputDecoration(
                          labelText: 'Начало (ЧЧ:ММ)',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Обязательно' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _endController,
                        decoration: const InputDecoration(
                          labelText: 'Конец (ЧЧ:ММ)',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Обязательно' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _roomController,
                  decoration: const InputDecoration(labelText: 'Аудитория'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _commentController,
                  decoration: const InputDecoration(labelText: 'Комментарий'),
                  maxLines: 2,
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
