import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();

    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );

    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets('Checkout saves booking and clears basket',
      (WidgetTester tester) async {
    final BasketRepository basket = BasketRepository();

    const Movie movie = Movie(
      id: 'm1',
      title: 'NE ZHA 2',
      synopsis: 'A story about Ne Zha.',
      ageRating: 'PG',
      screeningTime: 'Saturday 11 Oct 2026 14:00',
      ticketPrice: 6.0,
      posterImagePath: 'images/nezha2.jpg',
    );

    basket.addTickets(movie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.ensureVisible(find.text('CHECKOUT'));

    await tester.runAsync(() async {
      await tester.tap(find.text('CHECKOUT'));
      await tester.pumpAndSettle();
    });

    await tester.pumpAndSettle();

    final List<Booking>? bookings = await tester.runAsync(() async {
      return CinemaDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);

    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1001);
      expect(bookings[0].summary, '2 x NE ZHA 2');
      expect(bookings[0].total, 12.0);
    }

    expect(basket.contents, isEmpty);
    expect(find.text('Booking 1001 saved'), findsOneWidget);

    basket.dispose();
  });

  testWidgets('Past bookings appear newest first', (WidgetTester tester) async {
    final BasketRepository basket = BasketRepository();

    await tester.runAsync(() async {
      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1001,
          summary: '1 x NE ZHA 2',
          total: 6.0,
          date: '01/01/2026 10:00',
        ),
      );

      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1002,
          summary: '2 x NE ZHA 2',
          total: 12.0,
          date: '02/01/2026 11:00',
        ),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.runAsync(() async {
      await tester.pumpAndSettle();
    });

    await tester.pumpAndSettle();

    expect(find.text('PAST BOOKINGS'), findsOneWidget);
    expect(find.text('Booking #1002'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget);
    expect(find.text('2 x NE ZHA 2'), findsOneWidget);

    final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;

    final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;

    expect(newestY, lessThan(oldestY));

    basket.dispose();
  });

  testWidgets('Checkout keeps basket when saving fails',
      (WidgetTester tester) async {
    final BasketRepository basket = BasketRepository();

    const Movie movie = Movie(
      id: 'm1',
      title: 'NE ZHA 2',
      synopsis: 'A story about Ne Zha.',
      ageRating: 'PG',
      screeningTime: 'Saturday 11 Oct 2026 14:00',
      ticketPrice: 6.0,
      posterImagePath: 'images/nezha2.jpg',
    );

    basket.addTickets(movie, 2);

    await tester.runAsync(() async {
      final Database database = await CinemaDatabase.instance.database;

      await database.execute('DROP TABLE bookings');
    });

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.ensureVisible(find.text('CHECKOUT'));

    await tester.runAsync(() async {
      await tester.tap(find.text('CHECKOUT'));
      await tester.pumpAndSettle();
    });

    await tester.pumpAndSettle();

    expect(basket.contents.length, 1);
    expect(basket.contents[0].quantity, 2);
    expect(basket.total, 12.0);

    expect(
      find.textContaining('Could not save your booking'),
      findsOneWidget,
    );

    basket.dispose();
  });

  testWidgets('Shows message when there are no past bookings',
      (WidgetTester tester) async {
    final BasketRepository basket = BasketRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(basket: basket),
      ),
    );

    await tester.runAsync(() async {
      await tester.pumpAndSettle();
    });

    await tester.pump();

    expect(find.text('PAST BOOKINGS'), findsOneWidget);
    expect(find.text('No bookings yet'), findsOneWidget);
    expect(find.text('Your basket is empty.'), findsOneWidget);

    basket.dispose();
  });
}
