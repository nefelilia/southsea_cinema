import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import '../main_test.dart' show loadApp, TestMovieAssetBundle;

Future<void> pumpHomeWithTheme(
  WidgetTester tester,
  ThemeMode themeMode, {
  required String movieJson,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final ThemeModeRepository savedPreferences = ThemeModeRepository();
  await savedPreferences.saveThemeMode(themeMode);

  await tester.pumpWidget(
    SouthseaCinemaApp(
      movieRepository: MovieRepository(
        assetBundle: TestMovieAssetBundle(movieJson),
      ),
      themeModeRepository: ThemeModeRepository(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('HomeView tests', () {
    testWidgets('Empty and error messages follow the active theme',
        (tester) async {
      for (final ThemeMode themeMode in [
        ThemeMode.dark,
        ThemeMode.light,
      ]) {
        await pumpHomeWithTheme(
          tester,
          themeMode,
          movieJson: '[]',
        );

        final ThemeData theme = Theme.of(
          tester.element(find.byType(HomeView)),
        );
        final Scaffold scaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(HomeView),
            matching: find.byType(Scaffold),
          ),
        );
        final Text emptyMessage = tester.widget<Text>(
          find.text('No movies available'),
        );

        expect(scaffold.backgroundColor, theme.scaffoldBackgroundColor);
        expect(
          emptyMessage.style?.color,
          themeMode == ThemeMode.dark
              ? cinemaFontWhite
              : theme.colorScheme.onSurface,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        await pumpHomeWithTheme(
          tester,
          themeMode,
          movieJson: 'not valid json',
        );

        final ThemeData errorTheme = Theme.of(
          tester.element(find.byType(HomeView)),
        );
        final Text errorMessage = tester.widget<Text>(
          find.text('Unable to load movies'),
        );

        expect(
          errorMessage.style?.color,
          themeMode == ThemeMode.dark
              ? cinemaFontWhite
              : errorTheme.colorScheme.onSurface,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Home screen displays both movie cards', (tester) async {
      await loadApp(tester);

      expect(find.byType(MovieCard), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Harry Potter and the Chamber of Secrets'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        find.text('Harry Potter and the Chamber of Secrets'),
        findsOneWidget,
      );
    });

    testWidgets('Home screen displays both Harry Potter movies',
        (tester) async {
      await loadApp(tester);

      expect(
        find.text("Harry Potter and the Philosopher's Stone"),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Harry Potter and the Chamber of Secrets'),
        200,
      );

      expect(
        find.text('Harry Potter and the Chamber of Secrets'),
        findsOneWidget,
      );
    });

    testWidgets('Home screen displays booking buttons', (tester) async {
      await loadApp(tester);

      expect(find.text('Book Tickets'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Harry Potter and the Chamber of Secrets'),
        200,
      );

      expect(find.text('Book Tickets'), findsNWidgets(2));
    });

    testWidgets('Movie cards display ticket prices', (tester) async {
      await loadApp(tester);

      expect(find.text('Ticket: £8.50'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Ticket: £9.50'),
        200,
      );

      expect(find.text('Ticket: £9.50'), findsOneWidget);
    });
  });
}
