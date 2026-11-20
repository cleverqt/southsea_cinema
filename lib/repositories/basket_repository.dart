import 'package:flutter/foundation.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';

class BasketRepository extends ChangeNotifier {
  final List<BasketItem> _items = [];

  List<BasketItem> get contents => List.unmodifiable(_items);

  double get total {
    return _items.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  void addTickets(Movie movie, int quantity) {
    if (quantity <= 0) return;

    final index = _items.indexWhere(
      (item) => item.movie.id == movie.id,
    );

    if (index == -1) {
      _items.add(
        BasketItem(movie: movie, quantity: quantity),
      );
    } else {
      final oldItem = _items[index];

      _items[index] = BasketItem(
        movie: movie,
        quantity: oldItem.quantity + quantity,
      );
    }

    notifyListeners();
  }

  void removeTickets(String movieId) {
    _items.removeWhere(
      (item) => item.movie.id == movieId,
    );

    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
