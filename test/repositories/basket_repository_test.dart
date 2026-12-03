import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

void main() {
  const movie = Movie(
    id: 'm1',
    title: 'NE ZHA 2',
    synopsis: 'Test synopsis',
    ageRating: 'PG',
    screeningTime: 'Saturday 14:00',
    ticketPrice: 6.00,
    posterImagePath: 'images/nezha2.jpg',
  );

  group('BasketRepository tests', () {
    late BasketRepository basket;

    setUp(() {
      basket = BasketRepository();
    });

    test('basket starts empty', () {
      expect(basket.contents, isEmpty);
      expect(basket.total, 0.0);
    });

    test('adds tickets to basket', () {
      basket.addTickets(movie, 2);

      expect(basket.contents.length, 1);
      expect(basket.contents.first.quantity, 2);
      expect(basket.total, 12.0);
    });

    test('adds more tickets for the same movie', () {
      basket.addTickets(movie, 2);
      basket.addTickets(movie, 1);

      expect(basket.contents.length, 1);
      expect(basket.contents.first.quantity, 3);
      expect(basket.total, 18.0);
    });

    test('removes tickets from basket', () {
      basket.addTickets(movie, 2);
      basket.removeTickets('m1');

      expect(basket.contents, isEmpty);
      expect(basket.total, 0.0);
    });

    test('clears the basket', () {
      basket.addTickets(movie, 3);
      basket.clear();

      expect(basket.contents, isEmpty);
      expect(basket.total, 0.0);
    });

    test('ignores invalid ticket quantities', () {
      basket.addTickets(movie, 0);
      basket.addTickets(movie, -1);

      expect(basket.contents, isEmpty);
    });
  });
}
