import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:southsea_cinema/repositories/customer_settings_repository.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';
import '../main_test.dart' show loadApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ThemeModeRepository themeModeRepository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    themeModeRepository = ThemeModeRepository();
  });

  Future<void> openSettings(
    WidgetTester tester, {
    ThemeModeRepository? repository,
  }) async {
    await loadApp(
      tester,
      themeModeRepository: repository ?? themeModeRepository,
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();
  }

  group('Customer settings widget tests', () {
    testWidgets(
      'Settings form loads saved preferences',
      (tester) async {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.withData(
          <String, Object>{
            CustomerSettingsRepository.prefName: 'Alex Smith',
            CustomerSettingsRepository.prefAddress:
                '10 High Street, Portsmouth',
            CustomerSettingsRepository.prefEmail: 'alex@example.com',
            CustomerSettingsRepository.prefPatron: '1234',
            CustomerSettingsRepository.prefNewsletter: true,
          },
        );
        themeModeRepository = ThemeModeRepository();

        await openSettings(tester);

        expect(
          find.text('Alex Smith'),
          findsOneWidget,
        );

        expect(
          find.text('10 High Street, Portsmouth'),
          findsOneWidget,
        );

        expect(
          find.text('alex@example.com'),
          findsOneWidget,
        );

        expect(
          find.text('1234'),
          findsOneWidget,
        );

        final newsletter = tester.widget<SwitchListTile>(
          find.widgetWithText(SwitchListTile, 'Receive news by email'),
        );

        expect(newsletter.value, true);

        final darkMode = tester.widget<SwitchListTile>(
          find.widgetWithText(SwitchListTile, 'Dark mode'),
        );

        expect(darkMode.value, true);

        final Scaffold settingsScaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(SettingsView),
            matching: find.byType(Scaffold),
          ),
        );

        expect(settingsScaffold.backgroundColor, cinemaBackground);
        expect(
          tester.widget<Text>(find.text('My Settings')).style?.color,
          cinemaFontWhite,
        );
      },
    );

    testWidgets(
      'Settings styling uses readable light theme colors',
      (tester) async {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        final ThemeModeRepository savedPreferences = ThemeModeRepository();
        await savedPreferences.saveThemeMode(ThemeMode.light);
        themeModeRepository = ThemeModeRepository();

        await openSettings(tester);

        final ThemeData theme = Theme.of(
          tester.element(find.byType(SettingsView)),
        );
        final Scaffold settingsScaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(SettingsView),
            matching: find.byType(Scaffold),
          ),
        );

        expect(settingsScaffold.backgroundColor, theme.scaffoldBackgroundColor);
        expect(
          settingsScaffold.backgroundColor!.computeLuminance(),
          greaterThan(0.5),
        );
        expect(
          tester.widget<Text>(find.text('My Settings')).style?.color,
          theme.colorScheme.onSurface,
        );

        for (final TextField field in tester.widgetList<TextField>(
          find.descendant(
            of: find.byType(TextFormField),
            matching: find.byType(TextField),
          ),
        )) {
          expect(field.style?.color, theme.colorScheme.onSurface);
          expect(
            field.decoration?.labelStyle?.color,
            theme.colorScheme.onSurface,
          );
        }

        for (final String title in ['Receive news by email', 'Dark mode']) {
          final SwitchListTile switchTile = tester.widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, title),
          );
          final Text switchTitle = switchTile.title! as Text;

          expect(
            switchTitle.style?.color,
            theme.colorScheme.onSurface,
          );
          expect(switchTile.activeThumbColor, cinemaBrand);
        }
      },
    );

    testWidgets(
      'Dark mode switch applies and saves the selected theme',
      (tester) async {
        await openSettings(tester);

        final darkMode = find.widgetWithText(SwitchListTile, 'Dark mode');

        expect(
          tester.widget<SwitchListTile>(darkMode).value,
          isTrue,
        );

        await tester.ensureVisible(darkMode);
        await tester.tap(darkMode);
        await tester.pumpAndSettle();

        expect(
          tester.widget<SwitchListTile>(darkMode).value,
          isFalse,
        );
        expect(
          Theme.of(tester.element(find.byType(SettingsView))).brightness,
          Brightness.light,
        );
        expect(
          await themeModeRepository.loadThemeMode(),
          ThemeMode.light,
        );

        await tester.tap(darkMode);
        await tester.pumpAndSettle();

        expect(
          tester.widget<SwitchListTile>(darkMode).value,
          isTrue,
        );
        expect(
          Theme.of(tester.element(find.byType(SettingsView))).brightness,
          Brightness.dark,
        );
        expect(
          await themeModeRepository.loadThemeMode(),
          ThemeMode.dark,
        );
      },
    );

    testWidgets(
      'Cancelling profile edits does not revert the saved theme',
      (tester) async {
        await openSettings(tester);

        final darkMode = find.widgetWithText(SwitchListTile, 'Dark mode');
        await tester.ensureVisible(darkMode);
        await tester.tap(darkMode);
        await tester.pumpAndSettle();

        final TextFormField nameField = tester.widget<TextFormField>(
          find.byType(TextFormField).first,
        );
        final String originalName = nameField.controller!.text;

        await tester.enterText(
          find.byType(TextFormField).first,
          'Unsaved Profile Name',
        );

        final cancelButton = find.text('Cancel');
        await tester.ensureVisible(cancelButton);
        await tester.tap(cancelButton);
        await tester.pumpAndSettle();

        expect(nameField.controller!.text, originalName);
        expect(
          await themeModeRepository.loadThemeMode(),
          ThemeMode.light,
        );
        expect(
          Theme.of(tester.element(find.byType(SettingsView))).brightness,
          Brightness.light,
        );
      },
    );

    testWidgets(
      'Saving the form updates stored preferences',
      (tester) async {
        await openSettings(tester);

        final fields = find.byType(TextFormField);

        await tester.enterText(
          fields.at(0),
          'Jamie Smith',
        );

        await tester.enterText(
          fields.at(1),
          '20 High Street, Portsmouth',
        );

        await tester.enterText(
          fields.at(2),
          'jamie@example.com',
        );

        await tester.enterText(
          fields.at(3),
          '5678',
        );

        final newsletter = find.widgetWithText(
          SwitchListTile,
          'Receive news by email',
        );

        await tester.ensureVisible(newsletter);

        final newsletterWidget = tester.widget<SwitchListTile>(newsletter);

        if (!newsletterWidget.value) {
          await tester.tap(newsletter);
          await tester.pumpAndSettle();
        }

        expect(
          tester.widget<SwitchListTile>(newsletter).value,
          isTrue,
        );

        final saveButton = find.text('Save');

        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        final settings = await customerSettingsRepository.loadSettings();

        expect(settings.fullName, 'Jamie Smith');
        expect(
          settings.address,
          '20 High Street, Portsmouth',
        );
        expect(settings.email, 'jamie@example.com');
        expect(settings.patronNumber, '5678');
        expect(settings.receiveNews, true);
      },
    );

    testWidgets(
      'Reopening settings displays updated values',
      (tester) async {
        await openSettings(tester);

        final fields = find.byType(TextFormField);

        await tester.enterText(
          fields.at(0),
          'Taylor Smith',
        );

        await tester.enterText(
          fields.at(1),
          '30 High Street, Portsmouth',
        );

        await tester.enterText(
          fields.at(2),
          'taylor@example.com',
        );

        await tester.enterText(
          fields.at(3),
          '9012',
        );

        final saveButton = find.text('Save');

        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        // Close the settings page.
        await tester.pumpWidget(
          const SizedBox.shrink(),
        );
        await tester.pumpAndSettle();

        // Reopen the settings page.
        await openSettings(tester);

        expect(
          find.text('Taylor Smith'),
          findsOneWidget,
        );

        expect(
          find.text('30 High Street, Portsmouth'),
          findsOneWidget,
        );

        expect(
          find.text('taylor@example.com'),
          findsOneWidget,
        );

        expect(
          find.text('9012'),
          findsOneWidget,
        );
      },
    );
  });
}
