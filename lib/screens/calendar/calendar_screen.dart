import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/study_task.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  int _loadForDay(StorageService storage, DateTime day) {
    return storage.tasksForDate(day).length +
        (storage.scheduleForWeekday(day.weekday).isNotEmpty ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final selected = _selectedDay ?? _focusedDay;
        final dayTasks = storage.tasksForDate(selected);
        final daySchedule = storage.scheduleForWeekday(selected.weekday);

        return Scaffold(
          appBar: AppBar(title: const Text('Календарь')),
          body: Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                locale: 'ru_RU',
                calendarFormat: CalendarFormat.month,
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final load = _loadForDay(storage, day);
                    if (load == 0) return null;
                    return Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Center(child: Text('${day.day}')),
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: load > 2
                                ? Colors.red
                                : load > 1
                                    ? Colors.orange
                                    : Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      DateFormat('d MMMM yyyy', 'ru').format(selected),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text('${dayTasks.length} заданий'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (daySchedule.isNotEmpty) ...[
                      Text(
                        'Занятия',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      ...daySchedule.map((slot) {
                        final subject = storage.subjectById(slot.subjectId);
                        return Card(
                          child: ListTile(
                            leading: Icon(Icons.schedule, color: subject?.color),
                            title: Text(subject?.title ?? 'Предмет'),
                            subtitle: Text('${slot.startTime} – ${slot.endTime}'),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Задания',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    if (dayTasks.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('На этот день заданий нет'),
                      )
                    else
                      ...dayTasks.map((task) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TaskTile(
                              task: task,
                              subject: storage.subjectById(task.subjectId),
                              onTap: () =>
                                  context.push('/tasks/${task.id}/edit'),
                            ),
                          )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
