import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

class HomeView extends StatefulWidget {
  final MovieRepository? repository;

  const HomeView({
    super.key,
    this.repository,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<Movie> _movies = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      final repository = widget.repository ?? MovieRepository();

      final movies = await repository.loadMoviesFromAsset();

      if (!mounted) return;

      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load movies';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color textColor = theme.brightness == Brightness.dark
        ? cinemaFontWhite
        : theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: _buildBody(textColor),
    );
  }

  Widget _buildBody(Color textColor) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: cinemaBrand,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
          ),
        ),
      );
    }

    if (_movies.isEmpty) {
      return Center(
        child: Text(
          'No movies available',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _movies.length,
      itemBuilder: (context, index) {
        return MovieCard(
          movie: _movies[index],
        );
      },
    );
  }
}
