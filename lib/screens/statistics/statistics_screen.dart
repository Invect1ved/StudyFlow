import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_task.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final tasks = storage.tasks;
        final total = tasks.length;
        final done = tasks.where((t) => t.status == TaskStatus.done).length;
        final overdue =
            tasks.where((t) => t.effectiveStatus == TaskStatus.overdue).length;
        final percent = total == 0 ? 0 : ((done / total) * 100).round();

        final loadByDay = <int, int>{};
        for (final task in tasks.where((t) => t.status != TaskStatus.done)) {
          final day = task.deadline.weekday;
          loadByDay[day] = (loadByDay[day] ?? 0) + 1;
        }
        final busiestDay = loadByDay.entries.isEmpty
            ? null
            : loadByDay.entries.reduce((a, b) => a.value > b.value ? a : b);

        const dayNames = [
          '',
          'Понедельник',
          'Вторник',
          'Среда',
          'Четверг',
          'Пятница',
          'Суббота',
          'Воскресенье',
        ];

        final subjectCounts = storage.taskCountBySubject();

        return Scaffold(
          appBar: AppBar(title: const Text('Статистика')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
                    value: '$total',
                    icon: Icons.list_alt,
                  ),
                  StatCard(
                    title: 'Выполнено',
                    value: '$done',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  StatCard(
                    title: 'Просрочено',
                    value: '$overdue',
                    icon: Icons.warning,
                    color: Colors.red,
                  ),
                  StatCard(
                    title: 'Процент выполнения',
                    value: '$percent%',
                    icon: Icons.trending_up,
                    color: Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Наиболее загруженный день'),
                  subtitle: Text(
                    busiestDay == null
                        ? 'Нет активных заданий'
                        : '${dayNames[busiestDay.key]} — ${busiestDay.value} заданий',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Нагрузка по предметам',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              if (subjectCounts.isEmpty)
                const Card(
                  child: ListTile(
                    title: Text('Нет активных заданий по предметам'),
                  ),
                )
              else
                ...subjectCounts.entries.map((entry) {
                  final subject = storage.subjectById(
                    entry.key == 'other' ? null : entry.key,
                  );
                  final title = subject?.title ?? 'Без предмета';
                  final maxCount = subjectCounts.values.reduce(
                    (a, b) => a > b ? a : b,
                  );
                  final progress = entry.value / maxCount;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (subject != null)
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: subject.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              const SizedBox(width: 8),
                              Text(title),
                              const Spacer(),
                              Text('${entry.value}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            color: subject?.color ??
                                Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
