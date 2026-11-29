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

      await database.insertBookingWithItems(
        booking,
        basketRepository.items,
      );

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
    final ThemeData theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final Color textColor =
        isDarkMode ? cinemaFontWhite : theme.colorScheme.onSurface;
    final Color mutedTextColor =
        isDarkMode ? Colors.grey : theme.colorScheme.onSurfaceVariant;

    return Card(
      color: theme.colorScheme.surface,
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
                  style: TextStyle(
                    color: textColor,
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
            if (booking.items.isEmpty)
              Text(
                booking.summary,
                style: TextStyle(color: textColor),
              )
            else
              for (final item in booking.items)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${item.movieTitle} - ${item.quantity} ticket(s) x '
                    '£${item.unitPrice.toStringAsFixed(2)} '
                    '= £${item.lineTotal.toStringAsFixed(2)}',
                    style: TextStyle(color: textColor),
                  ),
                ),
            const SizedBox(height: 4),
            Text(
              booking.date,
              style: TextStyle(
                fontSize: 12,
                color: mutedTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPastBookings() {
    final ThemeData theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final Color textColor =
        isDarkMode ? cinemaFontWhite : theme.colorScheme.onSurface;
    final Color mutedTextColor =
        isDarkMode ? Colors.grey : theme.colorScheme.onSurfaceVariant;

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    } else if (_errorMessage.isNotEmpty) {
      return Text(
        _errorMessage,
        style: TextStyle(color: textColor),
      );
    } else if (_bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            'No bookings yet',
            style: TextStyle(color: mutedTextColor, fontSize: 16),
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
    final ThemeData theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final Color textColor =
        isDarkMode ? cinemaFontWhite : theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'My Basket',
            style: cinemaHeaderStyle.copyWith(
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          if (items.isEmpty)
            Center(
              child: Text(
                'Your basket is empty',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                ),
              ),
            )
          else ...[
            ...items.map((item) {
              return Card(
                color: theme.colorScheme.surface,
                child: ListTile(
                  title: Text(
                    item.movie.title,
                    style: TextStyle(
                      color: textColor,
                    ),
                  ),
                  subtitle: Text(
                    '${item.quantity} ticket(s) × '
                    '${item.movie.formattedPrice}',
                    style: TextStyle(
                      color: textColor,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '£${item.totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: textColor,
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
              style: TextStyle(
                color: textColor,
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
          Text(
            'Past Bookings',
            style: cinemaHeaderStyle.copyWith(
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildPastBookings(),
        ],
      ),
    );
  }
}
