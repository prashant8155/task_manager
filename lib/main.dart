import 'package:flutter/material.dart';
import 'package:task_manager/app.dart';
import 'package:task_manager/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await configureDependencies();
    runApp(const TaskApp());
  } catch (error, stackTrace) {
    debugPrint('Startup failed: $error\n$stackTrace');
    runApp(const StartupErrorApp());
  }
}
