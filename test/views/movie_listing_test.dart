import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';
import '../main_test.dart' show loadApp;

Future<void> loadAppWithTheme(
  WidgetTester tester,
  ThemeMode themeMode,
) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final ThemeModeRepository savedPreferences = ThemeModeRepository();
  await savedPreferences.saveThemeMode(themeMode);

  await loadApp(
    tester,
    themeModeRepository: ThemeModeRepository(),
  );
}

Future<void> openFirstMovieListing(WidgetTester tester) async {
  final bookButton = find.text('Book Tickets').first;
  await tester.ensureVisible(bookButton);
  await tester.tap(bookButton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    basketRepository.clearBasket();
  });

  group('MovieListing tests', () {
    testWidgets('Film details and ticket prices follow the active theme',
        (tester) async {
      for (final ThemeMode themeMode in [
        ThemeMode.dark,
        ThemeMode.light,
      ]) {
        await loadAppWithTheme(tester, themeMode);
        await openFirstMovieListing(tester);

        final ThemeData theme = Theme.of(
          tester.element(find.byType(MovieListing)),
        );
        final Scaffold scaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(MovieListing),
            matching: find.byType(Scaffold),
          ),
        );
        final Color textColor = themeMode == ThemeMode.dark
            ? cinemaFontWhite
            : theme.colorScheme.onSurface;
        final Color mutedTextColor = themeMode == ThemeMode.dark
            ? cinemaFontMuted
            : theme.colorScheme.onSurfaceVariant;

        expect(scaffold.backgroundColor, theme.scaffoldBackgroundColor);
        expect(
          tester
              .widget<Text>(
                find.text("Harry Potter and the Philosopher's Stone"),
              )
              .style
              ?.color,
          textColor,
        );
        expect(
          tester
              .widget<Text>(
                find.text(
                  'Harry discovers he is a wizard and begins his first year '
                  'at Hogwarts.',
                ),
              )
              .style
              ?.color,
          mutedTextColor,
        );

        for (final String detail in [
          'PG',
          '2h 32m',
          'Screening: 14:00',
          'Ticket: £8.50',
          'Tickets',
        ]) {
          expect(
            tester.widget<Text>(find.text(detail)).style?.color,
            textColor,
          );
        }

        expect(
          tester
              .widget<Text>(
                find.text('0 ticket(s) added to order'),
              )
              .style
              ?.color,
          mutedTextColor,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });

    testWidgets('User can book tickets for a Harry Potter movie',
        (tester) async {
      await loadApp(tester);

      final bookButton = find.text('Book Tickets').first;

      await tester.ensureVisible(bookButton);
      await tester.tap(bookButton);
      await tester.pumpAndSettle();

      expect(find.byType(MovieListing), findsOneWidget);

      expect(
        find.text("Harry Potter and the Philosopher's Stone"),
        findsOneWidget,
      );

      final dropdown = find.byType(DropdownMenu<int>);

      expect(dropdown, findsOneWidget);

      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();

      final addButton = find.text('ADD TO ORDER');

      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();

      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(
        find.text('2 ticket(s) added to order'),
        findsOneWidget,
      );

      expect(basketRepository.totalTickets, 2);
      expect(basketRepository.totalPrice, 17.0);
    });
  });
}
