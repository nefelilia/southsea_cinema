import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  const BookingItem item = BookingItem(
    id: 4,
    bookingId: 7,
    movieId: 'hp1',
    movieTitle: 'Harry Potter and the Philosopher\'s Stone',
    unitPrice: 8.50,
    quantity: 2,
  );

  test('Booking item converts to a database map', () {
    expect(item.toMap(), <String, Object?>{
      'id': 4,
      'booking_id': 7,
      'movie_id': 'hp1',
      'movie_title': 'Harry Potter and the Philosopher\'s Stone',
      'unit_price': 8.50,
      'quantity': 2,
    });
  });

  test('Database map converts to a booking item', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 4,
      'booking_id': 7,
      'movie_id': 'hp1',
      'movie_title': 'Harry Potter and the Philosopher\'s Stone',
      'unit_price': 8,
      'quantity': 2,
    };

    final BookingItem restored = BookingItem.fromMap(row);

    expect(restored.id, 4);
    expect(restored.bookingId, 7);
    expect(restored.movieId, 'hp1');
    expect(restored.movieTitle, 'Harry Potter and the Philosopher\'s Stone');
    expect(restored.unitPrice, 8.0);
    expect(restored.quantity, 2);
  });

  test('Line total uses unit price and quantity', () {
    expect(item.lineTotal, 17.00);
  });
}
