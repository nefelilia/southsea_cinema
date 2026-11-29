import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  List<Booking> _bookings = [];
  bool _loading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      if (!mounted) {
        return;
      }

      setState(() {
        _bookings = bookings;
        _loading = false;
        _errorMessage = '';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'Could not load bookings: $error';
        _loading = false;
      });
    }
  }

  String _buildSummary(List<BasketItem> items) {
    final List<String> parts = [];

    for (final BasketItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }

    return parts.join(', ');
  }

  String _formatDate(DateTime now) {
    final String day = now.day.toString().padLeft(2, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String hour = now.hour.toString().padLeft(2, '0');
    final String minute = now.minute.toString().padLeft(2, '0');

    return '$day/$month/${now.year} $hour:$minute';
  }

  Future<void> checkout() async {
    final String summary = _buildSummary(basketRepository.items);
    final double total = basketRepository.totalPrice;
    final String date = _formatDate(DateTime.now());

    try {
      final CinemaDatabase database = CinemaDatabase.instance;
      final int bookingNumber = await database.getNextBookingNumber();

      final Booking booking = Booking(
        bookingNumber: bookingNumber,
        summary: summary,
        total: total,
        date: date,
      );

      await database.insertBooking(booking);

      basketRepository.clearBasket();

      if (!mounted) {
        return;
      }

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking $bookingNumber saved'),
        ),
      );

      await _loadBookings();
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your booking: $error'),
        ),
      );
    }
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      color: cinemaSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${booking.bookingNumber}',
                  style: const TextStyle(
                    color: cinemaFontWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '£${booking.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: cinemaBrand,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              booking.summary,
              style: const TextStyle(color: cinemaFontWhite),
            ),
            const SizedBox(height: 4),
            Text(
              booking.date,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPastBookings() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    } else if (_errorMessage.isNotEmpty) {
      return Text(
        _errorMessage,
        style: const TextStyle(color: cinemaFontWhite),
      );
    } else if (_bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text(
            'No bookings yet',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    } else {
      return Column(
        children: _bookings.map(_buildBookingCard).toList(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = basketRepository.items;

    return Scaffold(
      backgroundColor: cinemaBackground,
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'My Basket',
            style: cinemaHeaderStyle,
          ),
          const SizedBox(height: 20),
          if (items.isEmpty)
            const Center(
              child: Text(
                'Your basket is empty',
                style: TextStyle(
                  color: cinemaFontWhite,
                  fontSize: 18,
                ),
              ),
            )
          else ...[
            ...items.map((item) {
              return Card(
                color: cinemaSurface,
                child: ListTile(
                  title: Text(
                    item.movie.title,
                    style: const TextStyle(
                      color: cinemaFontWhite,
                    ),
                  ),
                  subtitle: Text(
                    '${item.quantity} ticket(s) × '
                    '${item.movie.formattedPrice}',
                    style: const TextStyle(
                      color: cinemaFontWhite,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '£${item.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: cinemaFontWhite,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                        ),
                        color: cinemaBrand,
                        tooltip: 'Remove one ticket',
                        onPressed: () {
                          setState(() {
                            basketRepository.removeTicket(
                              item.movie.id,
                            );
                          });
                        },
                      ),
                      IconButton(
                        key: ValueKey(item.movie.id),
                        icon: const Icon(Icons.delete),
                        color: cinemaBrand,
                        tooltip: 'Remove movie',
                        onPressed: () {
                          setState(() {
                            basketRepository.removeMovie(
                              item.movie.id,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Total tickets: ${basketRepository.totalTickets}',
              style: const TextStyle(
                color: cinemaFontWhite,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total price: '
              '£${basketRepository.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: cinemaBrand,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: 'CHECKOUT',
                onPressed: checkout,
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),
          const Text(
            'Past Bookings',
            style: cinemaHeaderStyle,
          ),
          const SizedBox(height: 12),
          _buildPastBookings(),
        ],
      ),
    );
  }
}
