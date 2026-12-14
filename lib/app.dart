import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/di/injection.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/core/theme/theme_cubit.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/pages/settings_page.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_list_page.dart';

class TaskApp extends StatelessWidget {
  const TaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<TaskCubit>()..loadTasks()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (_, themeMode) => MaterialApp(
          title: 'Task Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: const MainShell(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Main shell — hosts the persistent bottom NavigationBar.
// ---------------------------------------------------------------------------
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pendingCount = context.select(
      (TaskCubit cubit) => cubit.state.pendingCount,
    );

    AppTheme.applySystemUi(Theme.of(context).brightness);

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          TaskListPage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppTheme.surfaceBorder(context),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: _TasksNavIcon(
                icon: Icons.checklist_outlined,
                pendingCount: pendingCount,
              ),
              selectedIcon: _TasksNavIcon(
                icon: Icons.checklist_rounded,
                pendingCount: pendingCount,
              ),
              label: 'Tasks',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _TasksNavIcon extends StatelessWidget {
  const _TasksNavIcon({
    required this.icon,
    required this.pendingCount,
  });

  final IconData icon;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    if (pendingCount <= 0) return Icon(icon);
    return Badge.count(
      count: pendingCount,
      maxCount: 99,
      child: Icon(icon),
    );
  }
}

// ---------------------------------------------------------------------------
// Startup error — shown when Hive fails to open.
// ---------------------------------------------------------------------------
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Could not open local storage.\nPlease restart the app.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
