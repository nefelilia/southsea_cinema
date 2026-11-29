import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/repositories/theme_mode_repository.dart';

const Color _lightBackground = Color(0xFFF7F8FA);
const Color _lightSurface = Color(0xFFFFFFFF);

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  final MovieRepository? movieRepository;
  final ThemeModeRepository? themeModeRepository;

  const SouthseaCinemaApp({
    super.key,
    this.movieRepository,
    this.themeModeRepository,
  });

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _restoreThemeMode();
  }

  Future<void> _restoreThemeMode() async {
    try {
      final ThemeMode themeMode =
          await (widget.themeModeRepository ?? themeModeRepository)
              .loadThemeMode();

      if (!mounted) {
        return;
      }

      setState(() {
        _themeMode = themeMode;
      });
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'southsea_cinema',
          context: ErrorDescription('while restoring the saved theme mode'),
        ),
      );
    }
  }

  Future<void> _updateThemeMode(ThemeMode themeMode) async {
    await (widget.themeModeRepository ?? themeModeRepository)
        .saveThemeMode(themeMode);

    if (!mounted) {
      return;
    }

    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: _lightBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cinemaBrand,
          brightness: Brightness.light,
        ).copyWith(
          primary: cinemaBrand,
          onPrimary: cinemaBackground,
          surface: _lightSurface,
          onSurface: cinemaBackground,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _lightSurface,
          iconTheme: IconThemeData(
            color: cinemaBrand,
          ),
          titleTextStyle: TextStyle(
            color: cinemaBackground,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: cinemaBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cinemaBrand,
          primary: cinemaBrand,
          surface: cinemaSurface,
        ).copyWith(
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cinemaSurface,
          iconTheme: IconThemeData(
            color: cinemaBrand,
          ),
          titleTextStyle: cinemaHeaderStyle,
          elevation: 0,
        ),
      ),
      themeMode: _themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => HomeView(
              repository: widget.movieRepository,
            ),
        '/basket': (context) => const BasketView(),
        '/settings': (context) => SettingsView(
              onThemeModeChanged: _updateThemeMode,
            ),
      },
    );
  }
}
