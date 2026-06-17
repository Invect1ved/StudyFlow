import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

const _weekdays = [
  'Понедельник',
  'Вторник',
  'Среда',
  'Четверг',
  'Пятница',
  'Суббота',
  'Воскресенье',
];

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _weekView = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 7,
      vsync: this,
      initialIndex: DateTime.now().weekday - 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Расписание'),
            actions: [
              IconButton(
                tooltip: _weekView ? 'По дням' : 'По неделе',
                icon: Icon(_weekView ? Icons.view_day : Icons.view_week),
                onPressed: () => setState(() => _weekView = !_weekView),
              ),
            ],
            bottom: _weekView
                ? null
                : TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabs: _weekdays.map((d) => Tab(text: d)).toList(),
                  ),
          ),
          body: _weekView
              ? _WeekView(storage: storage)
              : TabBarView(
                  controller: _tabController,
                  children: List.generate(7, (i) {
                    return _DaySchedule(
                      weekday: i + 1,
                      storage: storage,
                    );
                  }),
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => context.push('/schedule/new'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class _DaySchedule extends StatelessWidget {
  const _DaySchedule({required this.weekday, required this.storage});

  final int weekday;
  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    final slots = storage.scheduleForWeekday(weekday);

    if (slots.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy,
        message: 'На этот день занятий нет',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        final subject = storage.subjectById(slot.subjectId);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            onTap: () => context.push('/schedule/${slot.id}/edit'),
            leading: Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: subject?.color ?? Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            title: Text(subject?.title ?? 'Предмет'),
            subtitle: Text(
              '${slot.startTime} – ${slot.endTime}\n'
              '${subject?.teacher ?? ''} · ${slot.room}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({required this.storage});

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 7,
      itemBuilder: (context, i) {
        final weekday = i + 1;
        final slots = storage.scheduleForWeekday(weekday);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _weekdays[i],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            if (slots.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Нет занятий'),
              )
            else
              ...slots.map((slot) {
                final subject = storage.subjectById(slot.subjectId);
                return Card(
                  child: ListTile(
                    onTap: () => context.push('/schedule/${slot.id}/edit'),
                    title: Text(subject?.title ?? 'Предмет'),
                    subtitle: Text('${slot.startTime} – ${slot.endTime}'),
                  ),
                );
              }),
            const Divider(),
          ],
        );
      },
    );
  }
}
