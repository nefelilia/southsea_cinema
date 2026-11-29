import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;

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

  Booking buildRecord(
    int bookingNumber,
    String summary,
    double total,
  ) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  test('Fresh file-backed database creates tables and seed bookings', () async {
    await CinemaDatabase.instance.close();

    final Directory directory = await Directory.systemTemp.createTemp(
      'southsea_cinema_fresh',
    );

    await databaseFactoryFfiNoIsolate.setDatabasesPath(directory.path);

    final Database database = await CinemaDatabase.instance.database;
    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    final List<Map<String, Object?>> tables = await database.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'booking_items'",
    );
    final List<Map<String, Object?>> version =
        await database.rawQuery('PRAGMA user_version');

    expect(version.first['user_version'], 2);
    expect(tables.length, 1);
    expect(bookings.length, 3);
    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);

    await CinemaDatabase.instance.close();
    await databaseFactoryFfiNoIsolate.deleteDatabase(
      path.join(directory.path, 'cinema_data.db'),
    );
    await directory.delete(recursive: true);
  });

  test('Closing and reopening database restores cached data', () async {
    await CinemaDatabase.instance.close();

    final Directory directory = await Directory.systemTemp.createTemp(
      'southsea_cinema_reopen',
    );

    await databaseFactoryFfiNoIsolate.setDatabasesPath(directory.path);

    await CinemaDatabase.instance.database;
    await CinemaDatabase.instance.insertBooking(
      buildRecord(1004, 'Reopened booking', 25.50),
    );

    await CinemaDatabase.instance.close();

    await CinemaDatabase.instance.database;
    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings.length, 4);
    expect(bookings[0].bookingNumber, 1004);
    expect(bookings[0].summary, 'Reopened booking');
    expect(bookings[0].total, 25.50);

    await CinemaDatabase.instance.close();
    await databaseFactoryFfiNoIsolate.deleteDatabase(
      path.join(directory.path, 'cinema_data.db'),
    );
    await directory.delete(recursive: true);
  });

  test('insertBooking stores a booking and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      buildRecord(
        1001,
        '1 x Harry Potter and the Philosopher\'s Stone',
        8.50,
      ),
    );

    expect(id, greaterThan(0));

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(
      bookings[0].summary,
      '1 x Harry Potter and the Philosopher\'s Stone',
    );
    expect(bookings[0].total, 8.50);
  });

  test('insertBookingWithItems stores booking and linked items', () async {
    const Movie movie = Movie(
      id: 'hp1',
      title: 'Harry Potter and the Philosopher\'s Stone',
      synopsis: 'Harry discovers he is a wizard.',
      ageRating: 'PG',
      runtime: '2h 32m',
      screeningTime: '14:00',
      ticketPrice: 8.50,
      posterImagePath: 'assets/images/harry_potter_1.jpg',
    );
    const BasketItem basketItem = BasketItem(
      movie: movie,
      quantity: 2,
    );

    final int bookingId = await CinemaDatabase.instance.insertBookingWithItems(
      buildRecord(
        1001,
        '2 x Harry Potter and the Philosopher\'s Stone',
        17.00,
      ),
      const <BasketItem>[basketItem],
    );

    final Database database = await CinemaDatabase.instance.database;
    final List<Map<String, Object?>> items =
        await database.query('booking_items');

    expect(bookingId, greaterThan(0));
    expect(items.length, 1);
    expect(items.first['booking_id'], bookingId);
    expect(items.first['movie_id'], 'hp1');
    expect(items.first['movie_title'],
        'Harry Potter and the Philosopher\'s Stone');
    expect(items.first['unit_price'], 8.50);
    expect(items.first['quantity'], 2);
  });

  test('getAllBookings retrieves linked booking items', () async {
    const Movie movie = Movie(
      id: 'hp2',
      title: 'Harry Potter and the Chamber of Secrets',
      synopsis: 'Harry returns to Hogwarts.',
      ageRating: 'PG',
      runtime: '2h 41m',
      screeningTime: '17:30',
      ticketPrice: 9.50,
      posterImagePath: 'assets/images/harry_potter_2.jpg',
    );
    const BasketItem basketItem = BasketItem(
      movie: movie,
      quantity: 3,
    );

    await CinemaDatabase.instance.insertBookingWithItems(
      buildRecord(
        1002,
        '3 x Harry Potter and the Chamber of Secrets',
        28.50,
      ),
      const <BasketItem>[basketItem],
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings.length, 1);
    expect(bookings.first.items.length, 1);
    expect(bookings.first.items.first.movieId, 'hp2');
    expect(bookings.first.items.first.movieTitle,
        'Harry Potter and the Chamber of Secrets');
    expect(bookings.first.items.first.unitPrice, 9.50);
    expect(bookings.first.items.first.quantity, 3);
    expect(bookings.first.items.first.lineTotal, 28.50);
  });

  test('Failed item insert rolls back booking and earlier items', () async {
    const Movie validMovie = Movie(
      id: 'hp1',
      title: 'Harry Potter and the Philosopher\'s Stone',
      synopsis: 'Harry discovers he is a wizard.',
      ageRating: 'PG',
      runtime: '2h 32m',
      screeningTime: '14:00',
      ticketPrice: 8.50,
      posterImagePath: 'assets/images/harry_potter_1.jpg',
    );
    const Movie invalidMovie = Movie(
      id: 'invalid',
      title: 'Invalid movie',
      synopsis: 'Invalid quantity.',
      ageRating: 'PG',
      runtime: '1h',
      screeningTime: '12:00',
      ticketPrice: 10.00,
      posterImagePath: 'assets/images/invalid.jpg',
    );
    const BasketItem validItem = BasketItem(
      movie: validMovie,
      quantity: 1,
    );
    const BasketItem invalidItem = BasketItem(
      movie: invalidMovie,
      quantity: 0,
    );

    await expectLater(
      CinemaDatabase.instance.insertBookingWithItems(
        buildRecord(1003, 'Mixed booking', 18.50),
        const <BasketItem>[validItem, invalidItem],
      ),
      throwsA(isA<Exception>()),
    );

    final Database database = await CinemaDatabase.instance.database;
    final List<Map<String, Object?>> bookings =
        await database.query('bookings');
    final List<Map<String, Object?>> items =
        await database.query('booking_items');

    expect(bookings, isEmpty);
    expect(items, isEmpty);
  });

  test('Database creates the booking_items table', () async {
    final Database database = await CinemaDatabase.instance.database;

    final List<Map<String, Object?>> tables = await database.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'booking_items'",
    );

    expect(tables.length, 1);
  });

  test('Booking items have a foreign key to bookings', () async {
    final Database database = await CinemaDatabase.instance.database;

    final List<Map<String, Object?>> foreignKeys = await database.rawQuery(
      'PRAGMA foreign_key_list(booking_items)',
    );
    final List<Map<String, Object?>> pragma =
        await database.rawQuery('PRAGMA foreign_keys');

    expect(pragma.first['foreign_keys'], 1);
    expect(foreignKeys.length, 1);
    expect(foreignKeys.first['table'], 'bookings');
    expect(foreignKeys.first['from'], 'booking_id');
    expect(foreignKeys.first['to'], 'id');

    await expectLater(
      database.insert(
        'booking_items',
        <String, Object?>{
          'booking_id': 999,
          'movie_id': 'hp1',
          'movie_title': 'Harry Potter',
          'unit_price': 8.50,
          'quantity': 1,
        },
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('Booking items enforce unit price and quantity checks', () async {
    final Database database = await CinemaDatabase.instance.database;
    final int bookingId = await database.insert(
      'bookings',
      <String, Object?>{
        'booking_number': 1001,
        'summary': 'Booking',
        'total': 0,
        'date': '01/01/2026 10:00',
      },
    );

    await expectLater(
      database.insert(
        'booking_items',
        <String, Object?>{
          'booking_id': bookingId,
          'movie_id': 'hp1',
          'movie_title': 'Harry Potter',
          'unit_price': -1,
          'quantity': 1,
        },
      ),
      throwsA(isA<Exception>()),
    );

    await expectLater(
      database.insert(
        'booking_items',
        <String, Object?>{
          'booking_id': bookingId,
          'movie_id': 'hp1',
          'movie_title': 'Harry Potter',
          'unit_price': 8.50,
          'quantity': 0,
        },
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('File-backed version 1 database migrates without losing bookings',
      () async {
    await CinemaDatabase.instance.close();

    final Directory directory = await Directory.systemTemp.createTemp(
      'southsea_cinema_migration',
    );
    final String filePath = path.join(directory.path, 'cinema_migration.db');

    await databaseFactoryFfiNoIsolate.deleteDatabase(filePath);

    final Database versionOne = await databaseFactoryFfiNoIsolate.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: CinemaDatabase.instance.configureDatabase,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE bookings (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              booking_number INTEGER NOT NULL,
              summary TEXT NOT NULL,
              total REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');
        },
      ),
    );

    await versionOne.insert(
      'bookings',
      <String, Object?>{
        'booking_number': 1001,
        'summary': '1 x Harry Potter',
        'total': 8.50,
        'date': '01/01/2026 10:00',
      },
    );
    await versionOne.close();

    final Database versionTwo = await databaseFactoryFfiNoIsolate.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: CinemaDatabase.instance.configureDatabase,
        onUpgrade: CinemaDatabase.instance.upgradeDatabase,
      ),
    );
    CinemaDatabase.instance.setDatabase(versionTwo);

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings.first.bookingNumber, 1001);
    expect(bookings.first.summary, '1 x Harry Potter');
    expect(bookings.first.total, 8.50);
    expect(bookings.first.date, '01/01/2026 10:00');

    final List<Map<String, Object?>> tables = await versionTwo.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'booking_items'",
    );
    expect(tables.length, 1);

    await versionTwo.insert(
      'booking_items',
      <String, Object?>{
        'booking_id': bookings.first.id,
        'movie_id': 'hp1',
        'movie_title': 'Harry Potter',
        'unit_price': 8.50,
        'quantity': 1,
      },
    );

    final List<Map<String, Object?>> items =
        await versionTwo.query('booking_items');
    expect(items.length, 1);

    await CinemaDatabase.instance.close();
    await databaseFactoryFfiNoIsolate.deleteDatabase(filePath);
    await directory.delete(recursive: true);
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1001);

    await CinemaDatabase.instance.insertBooking(
      buildRecord(1005, 'Booking', 8.50),
    );

    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1006);
  });

  test('getAllBookings returns highest booking number first', () async {
    await CinemaDatabase.instance.insertBooking(
      buildRecord(1001, 'First', 8.50),
    );

    await CinemaDatabase.instance.insertBooking(
      buildRecord(1003, 'Third', 17.00),
    );

    await CinemaDatabase.instance.insertBooking(
      buildRecord(1002, 'Second', 9.50),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });
}
