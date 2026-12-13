import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/theme/theme_cubit.dart';

import '../../helpers/test_helpers.dart';

void main() {
  late MockSettingsLocalDataSource dataSource;
  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
  });

  setUp(() {
    dataSource = MockSettingsLocalDataSource();
    // Default: nothing persisted yet.
    when(() => dataSource.readThemeMode()).thenReturn(null);
    when(() => dataSource.writeThemeMode(any())).thenAnswer((_) async {});
  });

  ThemeCubit buildCubit() => ThemeCubit(dataSource);

  group('ThemeCubit', () {
    test('initial state is ThemeMode.system when nothing is persisted', () {
      expect(buildCubit().state, ThemeMode.system);
    });

    test('initial state restores a previously persisted value', () {
      when(() => dataSource.readThemeMode()).thenReturn(ThemeMode.dark);
      expect(buildCubit().state, ThemeMode.dark);
    });

    blocTest<ThemeCubit, ThemeMode>(
      'setThemeMode emits the new mode',
      build: buildCubit,
      act: (cubit) => cubit.setThemeMode(ThemeMode.dark),
      expect: () => [ThemeMode.dark],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'setThemeMode writes the new mode to storage',
      build: buildCubit,
      act: (cubit) => cubit.setThemeMode(ThemeMode.light),
      verify: (_) =>
          verify(() => dataSource.writeThemeMode(ThemeMode.light)).called(1),
    );

    blocTest<ThemeCubit, ThemeMode>(
      'setThemeMode can cycle through all three modes',
      build: buildCubit,
      act: (cubit) async {
        await cubit.setThemeMode(ThemeMode.light);
        await cubit.setThemeMode(ThemeMode.dark);
        await cubit.setThemeMode(ThemeMode.system);
      },
      expect: () => [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
    );

    test('restores ThemeMode.light from storage', () {
      when(() => dataSource.readThemeMode()).thenReturn(ThemeMode.light);
      expect(buildCubit().state, ThemeMode.light);
    });

    test('restores ThemeMode.system from storage', () {
      when(() => dataSource.readThemeMode()).thenReturn(ThemeMode.system);
      expect(buildCubit().state, ThemeMode.system);
    });
  });
}
