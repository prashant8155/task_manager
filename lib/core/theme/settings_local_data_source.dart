import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

/// Persists app settings (currently only [ThemeMode]) in a dedicated Hive box.
abstract interface class SettingsLocalDataSource {
  /// Returns the stored [ThemeMode], or `null` when nothing has been saved yet.
  ThemeMode? readThemeMode();

  /// Writes [mode] to storage.
  Future<void> writeThemeMode(ThemeMode mode);
}

class HiveSettingsLocalDataSource implements SettingsLocalDataSource {
  const HiveSettingsLocalDataSource(this._box);

  final Box<dynamic> _box;

  static const String _themeModeKey = 'theme_mode';

  @override
  ThemeMode? readThemeMode() {
    final stored = _box.get(_themeModeKey) as String?;
    if (stored == null) return null;
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  @override
  Future<void> writeThemeMode(ThemeMode mode) =>
      _box.put(_themeModeKey, mode.name);
}
