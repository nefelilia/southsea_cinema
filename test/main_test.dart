import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart' as southsea_app;
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/home_view.dart';

class ThrowingThemeModeRepository extends ThemeModeRepository {
  @override
  Future<ThemeMode> loadThemeMode() async {
    throw Exception('Cannot load theme');
  }
}

class TestMovieAssetBundle extends CachingAssetBundle {
  final String jsonString;

  TestMovieAssetBundle(this.jsonString);

  @override
  Future<ByteData> load(String key) {
    return rootBundle.load(key);
  }

  @override
  Future<String> loadString(
    String key, {
    bool cache = true,
  }) async {
    if (key == 'assets/data/movies.json') {
      return jsonString;
    }

    return rootBundle.loadString(key, cache: cache);
  }
}

Future<void> loadApp(
  WidgetTester tester, {
  ThemeModeRepository? themeModeRepository,
}) async {
  if (themeModeRepository == null) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    themeModeRepository = ThemeModeRepository();
  }

  final String? jsonString = await tester.runAsync(() async {
    return await rootBundle.loadString(
      'assets/data/movies.json',
      cache: false,
    );
  });

  final MovieRepository repository = MovieRepository(
    assetBundle: TestMovieAssetBundle(jsonString!),
  );

  await tester.pumpWidget(
    southsea_app.SouthseaCinemaApp(
      movieRepository: repository,
      themeModeRepository: themeModeRepository,
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> loadAppWithSavedTheme(
    WidgetTester tester,
    ThemeMode themeMode,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final ThemeModeRepository preferencesRepository = ThemeModeRepository();
    await preferencesRepository.saveThemeMode(themeMode);

    await loadApp(
      tester,
      themeModeRepository: ThemeModeRepository(),
    );
  }

  testWidgets('App loads the home screen with the dark theme by default',
      (tester) async {
    await loadApp(tester);

    expect(find.byType(HomeView), findsOneWidget);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.scaffoldBackgroundColor, cinemaBackground);
    expect(app.darkTheme?.colorScheme.primary, cinemaBrand);
    expect(app.theme?.brightness, Brightness.light);
    expect(
      app.theme?.scaffoldBackgroundColor,
      const Color(0xFFF7F8FA),
    );
    expect(app.theme?.colorScheme.onSurface, cinemaBackground);
    expect(
      Theme.of(tester.element(find.byType(HomeView))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('App restores the saved light theme', (tester) async {
    await loadAppWithSavedTheme(tester, ThemeMode.light);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(HomeView))).brightness,
      Brightness.light,
    );
  });

  testWidgets('App restores the saved dark theme', (tester) async {
    await loadAppWithSavedTheme(tester, ThemeMode.dark);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(HomeView))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Main starts the Southsea Cinema application', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    southsea_app.main();

    expect(tester.binding, isNotNull);
  });

  testWidgets('Theme restoration failure is reported', (tester) async {
    FlutterErrorDetails? reportedError;
    final originalHandler = FlutterError.onError;

    try {
      FlutterError.onError = (FlutterErrorDetails details) {
        reportedError = details;
      };

      await tester.pumpWidget(
        southsea_app.SouthseaCinemaApp(
          themeModeRepository: ThrowingThemeModeRepository(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(reportedError, isNotNull);
      expect(
        reportedError!.exception.toString(),
        contains('Cannot load theme'),
      );
      expect(
        reportedError!.context.toString(),
        contains('restoring the saved theme mode'),
      );
    } finally {
      FlutterError.onError = originalHandler;
    }
  });

  testWidgets('Basket route creates the basket view', (tester) async {
    await loadApp(tester);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    final BuildContext context = tester.element(find.byType(HomeView));

    final Widget basketView = app.routes!['/basket']!(context);

    expect(basketView, isA<BasketView>());
  });
}
