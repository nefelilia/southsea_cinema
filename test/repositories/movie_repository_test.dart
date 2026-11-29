import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MovieRepository repository;

  setUp(() {
    repository = MovieRepository();
  });

  group('MovieRepository tests', () {
    test('getMovies returns two movies', () async {
      final List<Movie> movies = await repository.getMovies();

      expect(movies.length, 2);
    });

    test('getMovies contains correct Harry Potter movies', () async {
      final List<Movie> movies = await repository.getMovies();

      expect(
        movies[0].title,
        "Harry Potter and the Philosopher's Stone",
      );

      expect(
        movies[1].title,
        'Harry Potter and the Chamber of Secrets',
      );
    });

    test('getMovieById finds existing movie', () async {
      final Movie? movie = await repository.getMovieById('hp1');

      expect(movie, isNotNull);

      expect(
        movie!.title,
        "Harry Potter and the Philosopher's Stone",
      );

      expect(movie.ticketPrice, 8.50);
    });

    test('getMovieById returns null for missing movie', () async {
      final Movie? movie = await repository.getMovieById('unknown');

      expect(movie, isNull);
    });

    test('Loads all movies from the JSON asset', () async {
      final List<Movie> movies = await repository.loadMoviesFromAsset();

      expect(movies.length, 2);

      expect(movies[0].id, 'hp1');
      expect(
        movies[0].title,
        "Harry Potter and the Philosopher's Stone",
      );
      expect(movies[0].ticketPrice, 8.50);
      expect(movies[0].ageRating, 'PG');
      expect(movies[0].runtime, '2h 32m');
      expect(movies[0].screeningTime, '14:00');
      expect(
        movies[0].posterImagePath,
        'assets/images/harry_potter_1.jpg',
      );

      expect(movies[1].id, 'hp2');
      expect(
        movies[1].title,
        'Harry Potter and the Chamber of Secrets',
      );
      expect(movies[1].ticketPrice, 9.50);
      expect(movies[1].ageRating, 'PG');
      expect(movies[1].runtime, '2h 41m');
      expect(movies[1].screeningTime, '17:30');
      expect(
        movies[1].posterImagePath,
        'assets/images/harry_potter_2.jpg',
      );
    });

    test('Loaded movies have valid synopses', () async {
      final List<Movie> movies = await repository.loadMoviesFromAsset();

      expect(
        movies[0].synopsis,
        'Harry discovers he is a wizard and begins his first year at Hogwarts.',
      );

      expect(
        movies[1].synopsis,
        'Harry returns to Hogwarts and investigates a mysterious hidden chamber.',
      );
    });
  });
}
