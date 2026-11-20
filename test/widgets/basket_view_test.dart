import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

void main() {
  const movie = Movie(
    id: 'm1',
    title: 'NE ZHA 2',
    synopsis: 'Test movie',
    ageRating: 'PG',
    screeningTime: 'Saturday 14:00',
    ticketPrice: 6.00,
    posterImagePath: 'images/nezha2.jpg',
  );

  testWidgets('Basket shows empty message', (tester) async {
    final basket = BasketRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    expect(
      find.text('Your basket is empty.'),
      findsOneWidget,
    );
    expect(find.text('Total Due: £0.00'), findsOneWidget);
  });

  testWidgets('Basket displays tickets and total', (tester) async {
    final basket = BasketRepository();
    basket.addTickets(movie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    expect(find.text('NE ZHA 2'), findsOneWidget);
    expect(find.text('2 Standard ticket(s)'), findsOneWidget);
    expect(find.text('Total Due: £12.00'), findsOneWidget);
  });

  testWidgets('Basket removes tickets', (tester) async {
    final basket = BasketRepository();
    basket.addTickets(movie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('Total Due: £0.00'), findsOneWidget);
  });

  testWidgets('Basket can be cleared', (tester) async {
    final basket = BasketRepository();
    basket.addTickets(movie, 3);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.tap(find.text('CLEAR BASKET'));
    await tester.pump();

    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('Total Due: £0.00'), findsOneWidget);
  });
}
