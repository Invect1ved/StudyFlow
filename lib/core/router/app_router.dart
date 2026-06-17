import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/main_shell.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/subject_form_screen.dart';
import '../../screens/profile/subjects_screen.dart';
import '../../screens/schedule/schedule_form_screen.dart';
import '../../screens/schedule/schedule_screen.dart';
import '../../screens/statistics/statistics_screen.dart';
import '../../screens/tasks/task_form_screen.dart';
import '../../screens/tasks/tasks_screen.dart';
import '../../services/storage_service.dart';

class AppRouter {
  static GoRouter create(StorageService storage) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: storage,
      redirect: (context, state) {
        final loggedIn = storage.isLoggedIn;
        final onAuth = state.matchedLocation.startsWith('/login') ||
            state.matchedLocation.startsWith('/register') ||
            state.matchedLocation.startsWith('/forgot');

        if (!loggedIn && !onAuth) return '/login';
        if (loggedIn && onAuth) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/forgot',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (_, __) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/schedule',
              builder: (_, __) => const ScheduleScreen(),
            ),
            GoRoute(
              path: '/tasks',
              builder: (_, __) => const TasksScreen(),
            ),
            GoRoute(
              path: '/calendar',
              builder: (_, __) => const CalendarScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/tasks/new',
          builder: (_, __) => const TaskFormScreen(),
        ),
        GoRoute(
          path: '/tasks/:id/edit',
          builder: (_, state) => TaskFormScreen(taskId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/subjects',
          builder: (_, __) => const SubjectsScreen(),
        ),
        GoRoute(
          path: '/subjects/new',
          builder: (_, __) => const SubjectFormScreen(),
        ),
        GoRoute(
          path: '/subjects/:id/edit',
          builder: (_, state) =>
              SubjectFormScreen(subjectId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/schedule/new',
          builder: (_, __) => const ScheduleFormScreen(),
        ),
        GoRoute(
          path: '/schedule/:id/edit',
          builder: (_, state) =>
              ScheduleFormScreen(slotId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/statistics',
          builder: (_, __) => const StatisticsScreen(),
        ),
      ],
    );
  }
}
