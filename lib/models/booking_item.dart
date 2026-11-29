class BookingItem {
  final int? id;
  final int? bookingId;
  final String movieId;
  final String movieTitle;
  final double unitPrice;
  final int quantity;

  const BookingItem({
    this.id,
    this.bookingId,
    required this.movieId,
    required this.movieTitle,
    required this.unitPrice,
    required this.quantity,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, Object?> toMap() {
    final Map<String, Object?> data = <String, Object?>{
      'booking_id': bookingId,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'unit_price': unitPrice,
      'quantity': quantity,
    };

    if (id != null) {
      data['id'] = id;
    }

    return data;
  }

  factory BookingItem.fromMap(Map<String, Object?> map) {
    final num unitPriceNumber = map['unit_price'] as num;
    final double unitPrice = unitPriceNumber.toDouble();

    return BookingItem(
      id: map['id'] as int?,
      bookingId: map['booking_id'] as int?,
      movieId: map['movie_id'] as String,
      movieTitle: map['movie_title'] as String,
      unitPrice: unitPrice,
      quantity: map['quantity'] as int,
    );
  }
}
