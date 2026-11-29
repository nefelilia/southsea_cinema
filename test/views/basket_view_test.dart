import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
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

  ThemeData lightTheme() {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      colorScheme: ColorScheme.fromSeed(
        seedColor: cinemaBrand,
        brightness: Brightness.light,
      ).copyWith(
        primary: cinemaBrand,
        onPrimary: cinemaBackground,
        surface: Colors.white,
        onSurface: cinemaBackground,
      ),
    );
  }

  ThemeData darkTheme() {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: cinemaBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: cinemaBrand,
        primary: cinemaBrand,
        surface: cinemaSurface,
      ).copyWith(
        brightness: Brightness.dark,
      ),
    );
  }

  Widget basketApp(ThemeMode themeMode) {
    return MaterialApp(
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: themeMode,
      home: const BasketView(),
    );
  }

  setUp(() async {
    basketRepository.clearBasket();
    sqfliteFfiInit();

    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: CinemaDatabase.instance.createTables,
        onUpgrade: CinemaDatabase.instance.upgradeDatabase,
        onConfigure: CinemaDatabase.instance.configureDatabase,
      ),
    );

    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets('Basket and booking details follow light and dark themes',
      (WidgetTester tester) async {
    basketRepository.addTickets(testMovie, 2);

    await tester.runAsync(() async {
      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1001,
          summary: '1 x Harry Potter and the Chamber of Secrets',
          total: 15.00,
          date: '02/01/2026 11:00',
        ),
      );
    });

    for (final ThemeMode themeMode in [ThemeMode.dark, ThemeMode.light]) {
      await tester.runAsync(() async {
        await tester.pumpWidget(basketApp(themeMode));
        await tester.pumpAndSettle();
      });

      final ThemeData theme = Theme.of(
        tester.element(find.byType(BasketView)),
      );
      final Color textColor = themeMode == ThemeMode.dark
          ? cinemaFontWhite
          : theme.colorScheme.onSurface;
      final Color mutedTextColor = themeMode == ThemeMode.dark
          ? Colors.grey
          : theme.colorScheme.onSurfaceVariant;
      final Scaffold scaffold = tester.widget<Scaffold>(
        find.descendant(
          of: find.byType(BasketView),
          matching: find.byType(Scaffold),
        ),
      );

      expect(scaffold.backgroundColor, theme.scaffoldBackgroundColor);
      expect(
        tester.widget<Text>(find.text('My Basket')).style?.color,
        textColor,
      );
      expect(
        tester.widget<Text>(find.text(testMovie.title)).style?.color,
        textColor,
      );
      expect(
        tester.widget<Card>(find.byType(Card).first).color,
        theme.colorScheme.surface,
      );

      await tester.scrollUntilVisible(
        find.text('Booking #1001'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        tester.widget<Text>(find.text('Booking #1001')).style?.color,
        textColor,
      );
      expect(
        tester
            .widget<Text>(
              find.text('1 x Harry Potter and the Chamber of Secrets'),
            )
            .style
            ?.color,
        textColor,
      );
      expect(
        tester.widget<Text>(find.text('02/01/2026 11:00')).style?.color,
        mutedTextColor,
      );
      expect(
        tester
            .widget<Card>(
              find.ancestor(
                of: find.text('Booking #1001'),
                matching: find.byType(Card),
              ),
            )
            .color,
        theme.colorScheme.surface,
      );
    }
  });

  testWidgets('Light theme keeps empty and booking error messages readable',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(basketApp(ThemeMode.light));
      await tester.pumpAndSettle();
    });

    final ThemeData theme = Theme.of(
      tester.element(find.byType(BasketView)),
    );

    expect(
      tester.widget<Text>(find.text('Your basket is empty')).style?.color,
      theme.colorScheme.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('No bookings yet')).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      final Database database = await CinemaDatabase.instance.database;
      await database.execute('DROP TABLE bookings');

      await tester.pumpWidget(basketApp(ThemeMode.light));
      await tester.pumpAndSettle();
    });

    final Text errorMessage = tester.widget<Text>(
      find.textContaining('Could not load bookings:'),
    );
    final ThemeData errorTheme = Theme.of(
      tester.element(find.byType(BasketView)),
    );

    expect(errorMessage.style?.color, errorTheme.colorScheme.onSurface);
  });

  testWidgets('Checkout saves the booking and clears the basket',
      (WidgetTester tester) async {
    basketRepository.addTickets(testMovie, 2);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.runAsync(() async {
      await tester.tap(find.text('CHECKOUT'));
      await tester.pumpAndSettle();
    });

    await tester.pumpAndSettle();

    final List<Booking>? bookings = await tester.runAsync(() async {
      return await CinemaDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);

    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1001);
      expect(
        bookings[0].summary,
        '2 x Harry Potter and the Philosopher\'s Stone',
      );
      expect(bookings[0].total, 17.00);
      expect(bookings[0].items.length, 1);
      expect(bookings[0].items[0].movieId, testMovie.id);
      expect(bookings[0].items[0].movieTitle, testMovie.title);
      expect(bookings[0].items[0].unitPrice, testMovie.ticketPrice);
      expect(bookings[0].items[0].quantity, 2);
      expect(bookings[0].items[0].lineTotal, 17.00);
    }

    expect(basketRepository.items, isEmpty);
    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget);
  });

  testWidgets('Checkout keeps the basket when saving fails',
      (WidgetTester tester) async {
    basketRepository.addTickets(testMovie, 2);

    await tester.runAsync(() async {
      final Database database = await CinemaDatabase.instance.database;

      await database.execute('DROP TABLE bookings');

      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.runAsync(() async {
      await tester.tap(find.text('CHECKOUT'));
      await tester.pumpAndSettle();
    });

    await tester.pumpAndSettle();

    expect(basketRepository.items.length, 1);
    expect(basketRepository.totalTickets, 2);
    expect(find.text(testMovie.title), findsOneWidget);
    expect(
      find.textContaining('Could not save your booking'),
      findsOneWidget,
    );
  });

  testWidgets('Past bookings show items or legacy summaries',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await CinemaDatabase.instance.insertBookingWithItems(
        const Booking(
          bookingNumber: 1002,
          summary: '2 x Harry Potter and the Philosopher\'s Stone',
          total: 17.00,
          date: '02/01/2026 11:00',
        ),
        const <BasketItem>[
          BasketItem(
            movie: testMovie,
            quantity: 2,
          ),
        ],
      );

      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1001,
          summary: '1 x Harry Potter and the Chamber of Secrets',
          total: 9.50,
          date: '01/01/2026 10:00',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.pump();

    expect(
      find.text(
        'Harry Potter and the Philosopher\'s Stone - 2 ticket(s) x '
        '£8.50 = £17.00',
      ),
      findsOneWidget,
    );
    expect(
      find.text('1 x Harry Potter and the Chamber of Secrets'),
      findsOneWidget,
    );
  });

  testWidgets('Past bookings appear newest first', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1001,
          summary: '1 x Harry Potter and the Chamber of Secrets',
          total: 9.50,
          date: '01/01/2026 10:00',
        ),
      );

      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1002,
          summary: '2 x Harry Potter and the Philosopher\'s Stone',
          total: 17.00,
          date: '02/01/2026 11:00',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.pump();

    expect(find.text('Booking #1002'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget);
    expect(
      find.text('2 x Harry Potter and the Philosopher\'s Stone'),
      findsOneWidget,
    );

    final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;

    final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;

    expect(newestY, lessThan(oldestY));
  });

  testWidgets('Past bookings shows an empty state',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.pump();

    expect(find.text('No bookings yet'), findsOneWidget);
  });
  testWidgets('Deleting the middle movie keeps the other two',
      (WidgetTester tester) async {
    const Movie secondMovie = Movie(
      id: 'hp2',
      title: 'Harry Potter and the Chamber of Secrets',
      synopsis: 'Harry returns to Hogwarts.',
      ageRating: 'PG',
      runtime: '2h 41m',
      screeningTime: '17:30',
      ticketPrice: 9.50,
      posterImagePath: 'assets/images/harry_potter_2.jpg',
    );

    const Movie thirdMovie = Movie(
      id: 'hp3',
      title: 'Harry Potter and the Prisoner of Azkaban',
      synopsis: 'Harry begins his third year at Hogwarts.',
      ageRating: 'PG',
      runtime: '2h 22m',
      screeningTime: '20:00',
      ticketPrice: 10.00,
      posterImagePath: 'assets/images/harry_potter_3.jpg',
    );

    basketRepository.addTickets(testMovie, 1);
    basketRepository.addTickets(secondMovie, 1);
    basketRepository.addTickets(thirdMovie, 1);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: BasketView()),
      );
      await tester.pumpAndSettle();
    });

    await tester.pump();

    expect(find.text(testMovie.title), findsOneWidget);
    expect(find.text(secondMovie.title), findsOneWidget);
    expect(find.text(thirdMovie.title), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hp2')));
    await tester.pumpAndSettle();

    expect(find.text(testMovie.title), findsOneWidget);
    expect(find.text(secondMovie.title), findsNothing);
    expect(find.text(thirdMovie.title), findsOneWidget);

    expect(basketRepository.items.length, 2);
  });
}
