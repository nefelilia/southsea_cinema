import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';

void main() {
  late ThemeModeRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    repository = ThemeModeRepository();
  });

  group('ThemeModeRepository tests', () {
    test('Defaults to dark mode when no preference is saved', () async {
      final result = await repository.loadThemeMode();

      expect(result, ThemeMode.dark);
    });

    test('Saves and restores light mode', () async {
      await repository.saveThemeMode(ThemeMode.light);

      final result = await repository.loadThemeMode();

      expect(result, ThemeMode.light);
    });

    test('Saves and restores dark mode', () async {
      await repository.saveThemeMode(ThemeMode.dark);

      final result = await repository.loadThemeMode();

      expect(result, ThemeMode.dark);
    });

    test('Rejects system mode instead of saving it', () async {
      await expectLater(
        repository.saveThemeMode(ThemeMode.system),
        throwsArgumentError,
      );
    });

    test('Defaults to dark mode for invalid stored values', () async {
      for (final Object invalidValue in ['sepia', 1]) {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.withData(
          <String, Object>{
            ThemeModeRepository.prefThemeMode: invalidValue,
          },
        );
        final invalidRepository = ThemeModeRepository();

        expect(
          await invalidRepository.loadThemeMode(),
          ThemeMode.dark,
        );
      }
    });
  });
}
