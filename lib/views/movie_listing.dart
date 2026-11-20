import 'package:flutter/material.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class MovieListing extends StatefulWidget {
  const MovieListing({super.key});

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
        Navigator.pop(context);
      });
      return const SizedBox();
    }
    final Movie movie = args;

    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      drawer: const NavDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(movie.title),
            Image.asset(movie.posterImagePath, height: 150),
            Text("Price: ${movie.formattedPrice}"),
            Text(movie.synopsis),
            DropdownButton<int>(
              value: selectedTickets,
              items: const [
                DropdownMenuItem(value: 1, child: Text("1")),
                DropdownMenuItem(value: 2, child: Text("2")),
                DropdownMenuItem(value: 3, child: Text("3")),
              ],
              onChanged: (val) {
                setState(() {
                  if (val != null) selectedTickets = val;
                });
              },
            ),
            PrimaryButton(
              label: "Add to order",
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$selectedTickets ticket(s) added"),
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
