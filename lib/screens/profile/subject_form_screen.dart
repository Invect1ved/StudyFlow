import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../models/subject.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';

class SubjectFormScreen extends StatefulWidget {
  const SubjectFormScreen({super.key, this.subjectId});

  final String? subjectId;

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _teacherController = TextEditingController();
  final _roomController = TextEditingController();
  final _notesController = TextEditingController();
  int _colorValue = AppColors.subjectPalette[0].toARGB32();
  Subject? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.subjectId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _load() {
    final storage = context.storage;
    try {
      _existing = storage.subjects.firstWhere((s) => s.id == widget.subjectId);
      _titleController.text = _existing!.title;
      _teacherController.text = _existing!.teacher;
      _roomController.text = _existing!.room;
      _notesController.text = _existing!.notes;
      _colorValue = _existing!.colorValue;
      setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _titleController.dispose();
    _teacherController.dispose();
    _roomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final storage = context.storage;
    final userId = storage.currentUser!.id;

    if (_existing != null) {
      _existing!
        ..title = _titleController.text.trim()
        ..teacher = _teacherController.text.trim()
        ..room = _roomController.text.trim()
        ..notes = _notesController.text.trim()
        ..colorValue = _colorValue;
      await storage.updateSubject(_existing!);
    } else {
      await storage.addSubject(Subject(
        id: const Uuid().v4(),
        userId: userId,
        title: _titleController.text.trim(),
        teacher: _teacherController.text.trim(),
        room: _roomController.text.trim(),
        colorValue: _colorValue,
        notes: _notesController.text.trim(),
      ));
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectId == null ? 'Новый предмет' : 'Редактирование'),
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
              controller: _teacherController,
              decoration: const InputDecoration(labelText: 'Преподаватель'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _roomController,
              decoration: const InputDecoration(labelText: 'Кабинет'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Заметки'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Text('Цвет метки', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppColors.subjectPalette.map((color) {
                final value = color.toARGB32();
                final selected = _colorValue == value;
                return GestureDetector(
                  onTap: () => setState(() => _colorValue = value),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }).toList(),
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
  }
}
