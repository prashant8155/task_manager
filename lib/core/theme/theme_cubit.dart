import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/theme/settings_local_data_source.dart';

/// Holds the currently selected [ThemeMode] and persists changes to storage.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._dataSource)
      : super(_dataSource.readThemeMode() ?? ThemeMode.system);

  final SettingsLocalDataSource _dataSource;

  /// Changes the active theme and writes it to storage.
  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _dataSource.writeThemeMode(mode);
  }
}
