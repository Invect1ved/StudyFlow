import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/study_task.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final user = storage.currentUser!;
        final today = DateTime.now();
        final todaySchedule =
            storage.scheduleForWeekday(today.weekday);
        final upcomingTasks = storage.tasks
            .where((t) => t.status != TaskStatus.done)
            .toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        final activeTasks = upcomingTasks.take(5).toList();
        final doneCount =
            storage.tasks.where((t) => t.status == TaskStatus.done).length;
        final overdueCount = storage.tasks
            .where((t) => t.effectiveStatus == TaskStatus.overdue)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('StudyFlow'),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: () => context.push('/statistics'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Привет, ${user.name}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                DateFormat('EEEE, d MMMM', 'ru').format(today),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  StatCard(
                    title: 'Всего задач',
                    value: '${storage.tasks.length}',
                    icon: Icons.task_alt,
                  ),
                  StatCard(
                    title: 'Выполнено',
                    value: '$doneCount',
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                  StatCard(
                    title: 'Просрочено',
                    value: '$overdueCount',
                    icon: Icons.warning_amber,
                    color: Colors.red,
                  ),
                  StatCard(
                    title: 'Пар сегодня',
                    value: '${todaySchedule.length}',
                    icon: Icons.schedule,
                    color: Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Расписание на сегодня',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/schedule'),
                    child: const Text('Все'),
                  ),
                ],
              ),
              if (todaySchedule.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.event_available),
                    title: Text('Сегодня пар нет'),
                  ),
                )
              else
                ...todaySchedule.map((slot) {
                  final subject = storage.subjectById(slot.subjectId);
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            subject?.color.withValues(alpha: 0.2),
                        child: Icon(Icons.book, color: subject?.color),
                      ),
                      title: Text(subject?.title ?? 'Предмет'),
                      subtitle: Text(
                        '${slot.startTime} – ${slot.endTime} · ${slot.room}',
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ближайшие задания',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/tasks'),
                    child: const Text('Все'),
                  ),
                ],
              ),
              if (activeTasks.isEmpty)
                const EmptyState(
                  icon: Icons.celebration,
                  message: 'Все задания выполнены!',
                )
              else
                ...activeTasks.map((task) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskTile(
                      task: task,
                      subject: storage.subjectById(task.subjectId),
                      onTap: () => context.push('/tasks/${task.id}/edit'),
                    ),
                  );
                }),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/tasks/new'),
            icon: const Icon(Icons.add),
            label: const Text('Задание'),
          ),
        );
      },
    );
  }
}
