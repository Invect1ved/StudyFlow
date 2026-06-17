import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/study_task.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        var tasks = List<StudyTask>.from(storage.tasks);
        if (_statusFilter != null) {
          tasks = tasks
              .where((t) => t.effectiveStatus == _statusFilter)
              .toList();
        }
        if (_priorityFilter != null) {
          tasks = tasks.where((t) => t.priority == _priorityFilter).toList();
        }
        tasks.sort((a, b) => a.deadline.compareTo(b.deadline));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Задания'),
            actions: [
              PopupMenuButton<TaskStatus?>(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Фильтр по статусу',
                onSelected: (v) => setState(() => _statusFilter = v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: null, child: Text('Все статусы')),
                  ...TaskStatus.values.map(
                    (s) => PopupMenuItem(value: s, child: Text(s.label)),
                  ),
                ],
              ),
              PopupMenuButton<TaskPriority?>(
                icon: const Icon(Icons.flag_outlined),
                tooltip: 'Фильтр по приоритету',
                onSelected: (v) => setState(() => _priorityFilter = v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: null, child: Text('Все приоритеты')),
                  ...TaskPriority.values.map(
                    (p) => PopupMenuItem(value: p, child: Text(p.label)),
                  ),
                ],
              ),
            ],
          ),
          body: tasks.isEmpty
              ? const EmptyState(
                  icon: Icons.task_outlined,
                  message: 'Заданий пока нет.\nНажмите + чтобы добавить.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TaskTile(
                        task: task,
                        subject: storage.subjectById(task.subjectId),
                        onTap: () => context.push('/tasks/${task.id}/edit'),
                        onToggle: () async {
                          if (task.status == TaskStatus.done) {
                            task.status = TaskStatus.newTask;
                          } else {
                            task.status = TaskStatus.done;
                          }
                          await storage.updateTask(task);
                        },
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => context.push('/tasks/new'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
