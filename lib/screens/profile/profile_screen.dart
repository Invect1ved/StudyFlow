import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/user_profile.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _institutionController;
  late TextEditingController _groupController;
  bool _notifyDeadlines = true;
  bool _notifyClasses = true;
  bool _notifyOverdue = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _institutionController = TextEditingController();
    _groupController = TextEditingController();
  }

  void _syncFromUser(UserProfile user) {
    _nameController.text = user.name;
    _institutionController.text = user.institution;
    _groupController.text = user.groupName;
    _notifyDeadlines = user.notifyDeadlines;
    _notifyClasses = user.notifyClasses;
    _notifyOverdue = user.notifyOverdue;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  Future<void> _save(StorageService storage) async {
    final user = storage.currentUser!;
    user
      ..name = _nameController.text.trim()
      ..institution = _institutionController.text.trim()
      ..groupName = _groupController.text.trim()
      ..notifyDeadlines = _notifyDeadlines
      ..notifyClasses = _notifyClasses
      ..notifyOverdue = _notifyOverdue;
    await storage.updateProfile(user);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Профиль сохранён')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, _) {
        final user = storage.currentUser!;
        if (_nameController.text.isEmpty) _syncFromUser(user);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Профиль'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await storage.logout();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 48,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Имя'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Учебное заведение',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _groupController,
                decoration: const InputDecoration(labelText: 'Группа / класс'),
              ),
              const SizedBox(height: 24),
              Text(
                'Уведомления',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SwitchListTile(
                title: const Text('Дедлайны'),
                subtitle: const Text('Напоминания о сроках сдачи'),
                value: _notifyDeadlines,
                onChanged: (v) => setState(() => _notifyDeadlines = v),
              ),
              SwitchListTile(
                title: const Text('Занятия'),
                subtitle: const Text('Напоминания о парах'),
                value: _notifyClasses,
                onChanged: (v) => setState(() => _notifyClasses = v),
              ),
              SwitchListTile(
                title: const Text('Просроченные'),
                subtitle: const Text('Уведомления о невыполненных задачах'),
                value: _notifyOverdue,
                onChanged: (v) => setState(() => _notifyOverdue = v),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _save(storage),
                child: const Text('Сохранить'),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.book_outlined),
                title: const Text('Предметы'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/subjects'),
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart),
                title: const Text('Статистика'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/statistics'),
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Тема оформления'),
                trailing: DropdownButton<ThemeMode>(
                  value: context.themeNotifier.mode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('Системная'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Светлая'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Тёмная'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) context.themeNotifier.setMode(mode);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
