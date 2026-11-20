import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:southsea_cinema/models/movie.dart';

class MovieRepository {
  List<Movie>? _cachedMovies;

  List<Movie> getMovies() {
    if (_cachedMovies != null) {
      return _cachedMovies!;
    }

    return [
      const Movie(
        id: 'm1',
        title: 'NE ZHA 2',
        synopsis: 'A story about Ne Zha and Ao Bing protecting Chentang Pass.',
        ageRating: 'PG',
        screeningTime: 'Saturday 11 Oct 2026 14:00',
        ticketPrice: 6.00,
        posterImagePath: 'images/nezha2.jpg',
      ),
      const Movie(
        id: 'm2',
        title: 'PLEASANT GOAT',
        synopsis: 'Goats and wolf work together to save their world.',
        ageRating: 'U',
        screeningTime: 'Sunday 12 Oct 2026 17:30',
        ticketPrice: 6.00,
        posterImagePath: 'images/xiyangyang.jpg',
      ),
      const Movie(
        id: 'm3',
        title: 'Stranger Things',
        synopsis: 'A mysterious story in a small town.',
        ageRating: '12',
        screeningTime: 'Friday 17 Oct 2026 19:00',
        ticketPrice: 9.00,
        posterImagePath: 'images/Stranger Things.jpg',
      ),
    ];
  }

  Movie? getMovieById(String id) {
    final movies = getMovies();

    for (final movie in movies) {
      if (movie.id == id) {
        return movie;
      }
    }

    return null;
  }

  Future<List<Movie>> loadMoviesFromAsset({
    String assetPath = 'assets/data/movies.json',
  }) async {
    final String jsonString = await rootBundle.loadString(assetPath);

    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

    final List<Movie> movies = jsonList.map((item) {
      return Movie.fromJson(item as Map<String, dynamic>);
    }).toList();

    _cachedMovies = movies;

    return movies;
  }
}
