import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

const Movie testMovie = Movie(
  id: 'hp1',
  title: 'Harry Potter and the Philosopher\'s Stone',
  synopsis: 'Harry discovers he is a wizard.',
  ageRating: 'PG',
  runtime: '2h 32m',
  screeningTime: '14:00',
  ticketPrice: 8.50,
  posterImagePath: 'assets/images/harry_potter_1.jpg',
);

ThemeData themeFor(Brightness brightness) {
  final bool isDarkMode = brightness == Brightness.dark;
  final ThemeData baseTheme = isDarkMode ? ThemeData.dark() : ThemeData.light();

  return baseTheme.copyWith(
    scaffoldBackgroundColor:
        isDarkMode ? cinemaBackground : const Color(0xFFF7F8FA),
    colorScheme: baseTheme.colorScheme.copyWith(
      primary: cinemaBrand,
      onPrimary: cinemaBackground,
      surface: isDarkMode ? cinemaSurface : Colors.white,
      onSurface: isDarkMode ? cinemaFontWhite : cinemaBackground,
    ),
  );
}

void main() {
  testWidgets('Movie card surface and text follow both themes', (tester) async {
    for (final Brightness brightness in [
      Brightness.dark,
      Brightness.light,
    ]) {
      final ThemeData lightTheme = themeFor(Brightness.light);
      final ThemeData darkTheme = themeFor(Brightness.dark);
      final ThemeMode themeMode =
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MovieCard(movie: testMovie),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ThemeData activeTheme = Theme.of(
        tester.element(find.byType(MovieCard)),
      );

      expect(
        tester.widget<Card>(find.byType(Card)).color,
        activeTheme.colorScheme.surface,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text(testMovie.title)))
            .style
            .color,
        activeTheme.textTheme.bodyMedium?.color,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text(testMovie.synopsis)))
            .style
            .color,
        activeTheme.textTheme.bodyMedium?.color,
      );
    }
  });
}
