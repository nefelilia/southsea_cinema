import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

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

Future<void> loadApp(WidgetTester tester) async {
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
    SouthseaCinemaApp(
      movieRepository: repository,
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App loads the home screen', (tester) async {
    await loadApp(tester);

    expect(find.byType(HomeView), findsOneWidget);
  });
}
