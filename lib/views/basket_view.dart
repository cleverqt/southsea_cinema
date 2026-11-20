import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatelessWidget {
  final BasketRepository basket;

  const BasketView({
    super.key,
    required this.basket,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Southsea Cinema'),
      ),
      drawer: const NavDrawer(),
      body: AnimatedBuilder(
        animation: basket,
        builder: (context, child) {
          final items = basket.contents;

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
              for (final item in items)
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
                              basket.removeTickets(item.movie.id);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Total Due: £${basket.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (items.isNotEmpty)
                PrimaryButton(
                  label: 'CLEAR BASKET',
                  onPressed: () {
                    basket.clear();
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
