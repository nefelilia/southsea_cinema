import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';

void main() {
  group('Movie model tests', () {
    const Movie movie = Movie(
      id: 'movie1',
      title: 'Test Movie',
      synopsis: 'A test movie synopsis',
      ageRating: 'PG',
      runtime: '120 minutes',
      screeningTime: '18:00',
      ticketPrice: 7.50,
      posterImagePath: 'assets/images/test.jpg',
    );

    test('Movie constructor stores all properties', () {
      expect(movie.id, 'movie1');
      expect(movie.title, 'Test Movie');
      expect(movie.synopsis, 'A test movie synopsis');
      expect(movie.ageRating, 'PG');
      expect(movie.runtime, '120 minutes');
      expect(movie.screeningTime, '18:00');
      expect(movie.ticketPrice, 7.50);
      expect(movie.posterImagePath, 'assets/images/test.jpg');
    });

    test('formattedPrice displays pounds and pence', () {
      expect(movie.formattedPrice, '£7.50');
    });

    test('formattedPrice displays two decimal places', () {
      const Movie wholePriceMovie = Movie(
        id: 'movie2',
        title: 'Another Movie',
        synopsis: 'Another synopsis',
        ageRating: '12A',
        runtime: '90 minutes',
        screeningTime: '20:00',
        ticketPrice: 10.0,
        posterImagePath: 'assets/images/test2.jpg',
      );

      expect(wholePriceMovie.formattedPrice, '£10.00');
    });
  });

  group('Movie JSON tests', () {
    final Map<String, dynamic> movieJson = {
      'id': 'hp1',
      'title': "Harry Potter and the Philosopher's Stone",
      'synopsis':
          'Harry discovers he is a wizard and begins his first year at Hogwarts.',
      'ageRating': 'PG',
      'runtime': '2h 32m',
      'screeningTime': '14:00',
      'ticketPrice': 8.50,
      'posterImagePath': 'assets/images/harry_potter_1.jpg',
    };

    test('Movie.fromJson reads all fields correctly', () {
      final Movie movie = Movie.fromJson(movieJson);

      expect(movie.id, 'hp1');
      expect(
        movie.title,
        "Harry Potter and the Philosopher's Stone",
      );
      expect(
        movie.synopsis,
        'Harry discovers he is a wizard and begins his first year at Hogwarts.',
      );
      expect(movie.ageRating, 'PG');
      expect(movie.runtime, '2h 32m');
      expect(movie.screeningTime, '14:00');
      expect(movie.ticketPrice, 8.50);
      expect(
        movie.posterImagePath,
        'assets/images/harry_potter_1.jpg',
      );
    });

    test('Movie.toJson returns all fields correctly', () {
      final Movie movie = Movie.fromJson(movieJson);

      expect(movie.toJson(), movieJson);
    });

    test('Movie.fromJson accepts whole-number prices', () {
      final Map<String, dynamic> json = {
        ...movieJson,
        'ticketPrice': 8,
      };

      final Movie movie = Movie.fromJson(json);

      expect(movie.ticketPrice, 8.0);
      expect(movie.ticketPrice, isA<double>());
      expect(movie.formattedPrice, '£8.00');
    });

    test('Movie JSON round trip preserves all fields', () {
      final Movie original = Movie.fromJson(movieJson);
      final Movie restored = Movie.fromJson(original.toJson());

      expect(restored.toJson(), original.toJson());
    });
  });
}
