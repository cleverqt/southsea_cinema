import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  final BasketRepository basket;

  const BasketView({
    super.key,
    required this.basket,
  });

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  List<Booking> _bookings = [];
  bool _loading = true;
  String _errorMessage = '';
  String _confirmationMessage = '';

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
        _loading = false;
        _errorMessage = 'Could not load bookings: $error';
      });
    }
  }

  String _formatDate(DateTime now) {
    final String day = now.day.toString().padLeft(2, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String hour = now.hour.toString().padLeft(2, '0');
    final String minute = now.minute.toString().padLeft(2, '0');

    return '$day/$month/${now.year} $hour:$minute';
  }

  Future<void> _checkout() async {
    final List<BasketItem> items = widget.basket.contents;

    if (items.isEmpty) {
      return;
    }

    final List<String> parts = [];

    for (final BasketItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }

    final String summary = parts.join(', ');
    final double total = widget.basket.total;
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

      widget.basket.clear();

      if (!mounted) {
        return;
      }

      setState(() {
        _confirmationMessage = 'Booking $bookingNumber saved';
      });

      await _loadBookings();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _confirmationMessage = 'Could not save your booking: $error';
      });
    }
  }

  Widget _buildBookingHistory() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Text(_errorMessage);
    }

    if (_bookings.isEmpty) {
      return const Text('No bookings yet');
    }

    return Column(
      children: [
        for (final Booking booking in _bookings)
          Card(
            color: cinemaSurface,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking #${booking.bookingNumber}',
                    style: const TextStyle(
                      color: cinemaBrand,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(booking.summary),
                  const SizedBox(height: 8),
                  Text(
                    'Total: £${booking.total.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 8),
                  Text(booking.date),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Southsea Cinema'),
      ),
      drawer: const NavDrawer(),
      body: AnimatedBuilder(
        animation: widget.basket,
        builder: (context, child) {
          final List<BasketItem> items = widget.basket.contents;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'MY ORDER',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (items.isEmpty) const Text('Your basket is empty.'),
              for (final BasketItem item in items)
                Card(
                  color: cinemaSurface,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.movie.title,
                          style: const TextStyle(
                            color: cinemaBrand,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(item.movie.screeningTime),
                        const SizedBox(height: 8),
                        Text(
                          '${item.quantity} Standard ticket(s)',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '£${item.totalPrice.toStringAsFixed(2)}',
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            tooltip: 'Remove ${item.movie.title}',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: cinemaBrand,
                            ),
                            onPressed: () {
                              widget.basket.removeTickets(
                                item.movie.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Total Due: £${widget.basket.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (items.isNotEmpty) ...[
                PrimaryButton(
                  label: 'CHECKOUT',
                  onPressed: () {
                    _checkout();
                  },
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'CLEAR BASKET',
                  onPressed: () {
                    widget.basket.clear();
                  },
                ),
              ],
              if (_confirmationMessage.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(_confirmationMessage),
              ],
              const SizedBox(height: 32),
              const Text(
                'PAST BOOKINGS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildBookingHistory(),
            ],
          );
        },
      ),
    );
  }
}
