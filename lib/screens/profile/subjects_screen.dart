import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final subjects = storage.subjects;

        return Scaffold(
          appBar: AppBar(title: const Text('Предметы')),
          body: subjects.isEmpty
              ? const EmptyState(
                  icon: Icons.book_outlined,
                  message: 'Добавьте первый предмет',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    final subject = subjects[index];
                    return Card(
                      child: ListTile(
                        onTap: () => context.push('/subjects/${subject.id}/edit'),
                        leading: CircleAvatar(backgroundColor: subject.color),
                        title: Text(subject.title),
                        subtitle: Text(
                          '${subject.teacher} · ${subject.room}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => storage.deleteSubject(subject.id),
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => context.push('/subjects/new'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
