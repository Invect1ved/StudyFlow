import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_colors.dart';
import '../models/schedule_slot.dart';
import '../models/study_task.dart';
import '../models/subject.dart';
import '../models/user_profile.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'messaging_service.dart';

class StorageService extends ChangeNotifier {
  StorageService({
    AuthService? authService,
    FirestoreService? firestoreService,
    MessagingService? messagingService,
  })  : _auth = authService ?? AuthService(),
        _firestore = firestoreService ?? FirestoreService(),
        _messaging = messagingService ?? MessagingService();

  final AuthService _auth;
  final FirestoreService _firestore;
  final MessagingService _messaging;
  final _uuid = const Uuid();

  UserProfile? _currentUser;
  List<Subject> _subjects = [];
  List<ScheduleSlot> _schedule = [];
  List<StudyTask> _tasks = [];

  UserProfile? get currentUser => _currentUser;
  List<Subject> get subjects => List.unmodifiable(_subjects);
  List<ScheduleSlot> get schedule => List.unmodifiable(_schedule);
  List<StudyTask> get tasks => List.unmodifiable(_tasks);

  bool get isLoggedIn => _currentUser != null;

  Future<void> init() async {
    await _messaging.init();

    final user = _auth.currentUser;
    if (user != null) {
      await _loadUserSession(user.uid, user.email ?? '');
    }

    _auth.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser == null) {
        _clearLocalState();
        notifyListeners();
        return;
      }

      if (_currentUser?.id != firebaseUser.uid) {
        await _loadUserSession(firebaseUser.uid, firebaseUser.email ?? '');
        notifyListeners();
      }
    });

    notifyListeners();
  }

  Future<void> _loadUserSession(String userId, String email) async {
    var profile = await _firestore.getUserProfile(userId);
    profile ??= UserProfile(
      id: userId,
      name: _auth.currentUser?.displayName ?? email.split('@').first,
      email: email,
    );
    await _firestore.saveUserProfile(profile);

    _currentUser = profile;
    await _loadUserData(userId);
    await _syncFcmToken(userId);
  }

  Future<void> _syncFcmToken(String userId) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _firestore.updateFcmToken(userId, token);
    }
  }

  void _clearLocalState() {
    _currentUser = null;
    _subjects = [];
    _schedule = [];
    _tasks = [];
  }

  Future<void> _loadUserData(String userId) async {
    _subjects = await _firestore.getSubjects(userId);
    _schedule = await _firestore.getSchedule(userId);
    _tasks = await _firestore.getTasks(userId);
    _refreshOverdueTasks();
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final error = await _auth.register(
      name: name,
      email: email,
      password: password,
    );
    if (error != null) return error;

    final user = _auth.currentUser;
    if (user == null) return 'Не удалось создать аккаунт';

    final profile = UserProfile(
      id: user.uid,
      name: name.trim(),
      email: email.trim().toLowerCase(),
    );
    await _firestore.saveUserProfile(profile);
    _currentUser = profile;
    _subjects = [];
    _schedule = [];
    _tasks = [];
    await _seedDemoData();
    await _syncFcmToken(user.uid);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final error = await _auth.login(email: email, password: password);
    if (error != null) return error;

    final user = _auth.currentUser;
    if (user == null) return 'Не удалось войти';

    await _loadUserSession(user.uid, user.email ?? email);
    notifyListeners();
    return null;
  }

  Future<String?> resetPassword(String email) =>
      _auth.sendPasswordReset(email);

  Future<void> logout() async {
    await _auth.signOut();
    _clearLocalState();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _firestore.saveUserProfile(profile);
    _currentUser = profile;
    notifyListeners();
  }

  Subject? subjectById(String? id) {
    if (id == null) return null;
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addSubject(Subject subject) async {
    await _firestore.saveSubject(subject);
    _subjects.add(subject);
    notifyListeners();
  }

  Future<void> updateSubject(Subject subject) async {
    await _firestore.saveSubject(subject);
    final index = _subjects.indexWhere((s) => s.id == subject.id);
    if (index != -1) _subjects[index] = subject;
    notifyListeners();
  }

  Future<void> deleteSubject(String id) async {
    final userId = _currentUser!.id;
    await _firestore.deleteSubject(userId, id);
    await _firestore.deleteScheduleBySubject(userId, id);
    await _firestore.clearSubjectFromTasks(userId, id);

    _subjects.removeWhere((s) => s.id == id);
    _schedule.removeWhere((s) => s.subjectId == id);
    for (final task in _tasks.where((t) => t.subjectId == id)) {
      task.subjectId = null;
    }
    notifyListeners();
  }

  Future<void> addScheduleSlot(ScheduleSlot slot) async {
    await _firestore.saveScheduleSlot(slot);
    _schedule.add(slot);
    notifyListeners();
  }

  Future<void> updateScheduleSlot(ScheduleSlot slot) async {
    await _firestore.saveScheduleSlot(slot);
    final index = _schedule.indexWhere((s) => s.id == slot.id);
    if (index != -1) _schedule[index] = slot;
    notifyListeners();
  }

  Future<void> deleteScheduleSlot(String id) async {
    await _firestore.deleteScheduleSlot(_currentUser!.id, id);
    _schedule.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<void> addTask(StudyTask task) async {
    await _firestore.saveTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(StudyTask task) async {
    task.updatedAt = DateTime.now();
    await _firestore.saveTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) _tasks[index] = task;
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _firestore.deleteTask(_currentUser!.id, id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void _refreshOverdueTasks() {
    for (final task in _tasks) {
      if (task.isOverdue && task.status != TaskStatus.done) {
        task.status = TaskStatus.overdue;
      }
    }
  }

  List<ScheduleSlot> scheduleForWeekday(int weekday) {
    return _schedule.where((s) => s.weekday == weekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<StudyTask> tasksForDate(DateTime date) {
    return _tasks.where((t) {
      return t.deadline.year == date.year &&
          t.deadline.month == date.month &&
          t.deadline.day == date.day;
    }).toList();
  }

  Map<String, int> taskCountBySubject() {
    final counts = <String, int>{};
    for (final task in _tasks.where((t) => t.status != TaskStatus.done)) {
      final key = task.subjectId ?? 'other';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> _seedDemoData() async {
    if (_subjects.isNotEmpty) return;
    final userId = _currentUser!.id;

    final math = Subject(
      id: _uuid.v4(),
      userId: userId,
      title: 'Математика',
      teacher: 'Иванова А.С.',
      room: '204',
      colorValue: AppColors.subjectPalette[0].toARGB32(),
    );
    final history = Subject(
      id: _uuid.v4(),
      userId: userId,
      title: 'История',
      teacher: 'Петров В.К.',
      room: '112',
      colorValue: AppColors.subjectPalette[2].toARGB32(),
    );

    await addSubject(math);
    await addSubject(history);

    await addScheduleSlot(ScheduleSlot(
      id: _uuid.v4(),
      userId: userId,
      subjectId: math.id,
      weekday: DateTime.monday,
      startTime: '09:00',
      endTime: '10:30',
      room: '204',
    ));
    await addScheduleSlot(ScheduleSlot(
      id: _uuid.v4(),
      userId: userId,
      subjectId: history.id,
      weekday: DateTime.wednesday,
      startTime: '11:00',
      endTime: '12:30',
      room: '112',
    ));

    await addTask(StudyTask(
      id: _uuid.v4(),
      userId: userId,
      title: 'Лабораторная работа №3',
      description: 'Решить задачи 1–15 из учебника',
      subjectId: math.id,
      deadline: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.high,
    ));
    await addTask(StudyTask(
      id: _uuid.v4(),
      userId: userId,
      title: 'Реферат по теме',
      description: '5–7 страниц, список литературы',
      subjectId: history.id,
      deadline: DateTime.now().add(const Duration(days: 5)),
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
    ));
  }
}
