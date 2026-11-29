import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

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

Widget navDrawerTestApp(ThemeMode themeMode) {
  return MaterialApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    themeMode: themeMode,
    routes: {
      '/': (context) => Scaffold(
            appBar: AppBar(title: const Text('Cinema Home')),
            drawer: const NavDrawer(),
            body: const Text('Home screen'),
          ),
      '/basket': (context) => Scaffold(
            drawer: NavDrawer(),
            appBar: AppBar(title: Text('Cinema Basket')),
            body: Text('Basket screen'),
          ),
      '/settings': (context) => Scaffold(
            drawer: NavDrawer(),
            appBar: AppBar(title: Text('Cinema Settings')),
            body: Text('Settings screen'),
          ),
    },
  );
}

void main() {
  testWidgets('Close button dismisses the navigation drawer', (tester) async {
    await tester.pumpWidget(navDrawerTestApp(ThemeMode.dark));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('Cinema Home'), findsOneWidget);
  });

  testWidgets('Home tile returns to the home screen', (tester) async {
    await tester.pumpWidget(navDrawerTestApp(ThemeMode.dark));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Cinema Home'), findsOneWidget);
    expect(find.text('Basket screen'), findsNothing);
  });

  testWidgets('Navigation drawer colors follow both themes and routes work',
      (tester) async {
    for (final Brightness brightness in [
      Brightness.dark,
      Brightness.light,
    ]) {
      final ThemeMode themeMode =
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

      await tester.pumpWidget(navDrawerTestApp(themeMode));
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      final ThemeData theme = Theme.of(
        tester.element(find.byType(Drawer)),
      );
      final Color textColor = brightness == Brightness.dark
          ? cinemaFontWhite
          : theme.colorScheme.onSurface;
      final Drawer drawer = tester.widget<Drawer>(find.byType(Drawer));
      final Text drawerHeader = tester.widget<Text>(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text(appTitle),
        ),
      );
      final Container headerContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text(appTitle),
              matching: find.byType(Container),
            )
            .first,
      );

      expect(drawer.backgroundColor, theme.scaffoldBackgroundColor);
      expect(headerContainer.color, theme.colorScheme.surface);
      expect(drawerHeader.style?.color, textColor);

      for (final String title in ['Home', 'My Basket', 'My Settings']) {
        expect(
          tester.widget<Text>(find.text(title)).style?.color,
          textColor,
        );
      }

      expect(
        tester.widget<Icon>(find.byIcon(Icons.close)).color,
        cinemaBrand,
      );

      await tester.tap(find.text('My Basket'));
      await tester.pumpAndSettle();
      expect(find.text('Basket screen'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
