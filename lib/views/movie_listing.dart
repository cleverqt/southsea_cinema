import 'package:flutter/material.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class MovieListing extends StatefulWidget {
  final BasketRepository basket;

  const MovieListing({
    super.key,
    required this.basket,
  });

  @override
  State<MovieListing> createState() => _MovieListingState();
}

class _MovieListingState extends State<MovieListing> {
  int selectedTickets = 1;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! Movie) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      });

      return const SizedBox();
    }

    final Movie movie = args;

    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              movie.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Image.asset(
              movie.posterImagePath,
              height: 150,
            ),
            const SizedBox(height: 12),
            Text("Price: ${movie.formattedPrice}"),
            const SizedBox(height: 12),
            Text(movie.screeningTime),
            const SizedBox(height: 12),
            Text(movie.synopsis),
            const SizedBox(height: 20),
            const Text('Number of tickets'),
            DropdownButton<int>(
              value: selectedTickets,
              items: const [
                DropdownMenuItem(value: 1, child: Text("1")),
                DropdownMenuItem(value: 2, child: Text("2")),
                DropdownMenuItem(value: 3, child: Text("3")),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    selectedTickets = val;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: "Add to order",
              onPressed: () {
                widget.basket.addTickets(movie, selectedTickets);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "$selectedTickets ticket(s) added",
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
