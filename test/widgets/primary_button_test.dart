import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

ThemeData themeFor(Brightness brightness) {
  final bool isDarkMode = brightness == Brightness.dark;
  final ThemeData baseTheme = isDarkMode ? ThemeData.dark() : ThemeData.light();

  return baseTheme.copyWith(
    colorScheme: baseTheme.colorScheme.copyWith(
      primary: cinemaBrand,
      onPrimary: cinemaBackground,
    ),
  );
}

void main() {
  testWidgets('PrimaryButton styling and tap behavior work in both themes',
      (tester) async {
    for (final Brightness brightness in [
      Brightness.dark,
      Brightness.light,
    ]) {
      bool wasPressed = false;
      final ThemeMode themeMode =
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

      await tester.pumpWidget(
        MaterialApp(
          theme: themeFor(Brightness.light),
          darkTheme: themeFor(Brightness.dark),
          themeMode: themeMode,
          home: Scaffold(
            body: PrimaryButton(
              label: 'Test Button',
              onPressed: () {
                wasPressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);

      final ElevatedButton button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      final ThemeData theme = Theme.of(
        tester.element(find.text('Test Button')),
      );

      expect(
        button.style?.backgroundColor?.resolve({}),
        theme.colorScheme.primary,
      );
      expect(
        button.style?.foregroundColor?.resolve({}),
        brightness == Brightness.dark
            ? cinemaBackground
            : theme.colorScheme.onPrimary,
      );

      final ShapeBorder? shape = button.style?.shape?.resolve({});
      expect(shape, isA<RoundedRectangleBorder>());
      expect(
        (shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.zero,
      );

      await tester.tap(find.text('Test Button'));
      await tester.pump();

      expect(wasPressed, isTrue);
    }
  });
}
