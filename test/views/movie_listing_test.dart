import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import '../main_test.dart' show loadApp;

void main() {
  setUp(() {
    basketRepository.clearBasket();
  });

  group('MovieListing tests', () {
    testWidgets('User can book tickets for a Harry Potter movie',
        (tester) async {
      await loadApp(tester);

      final bookButton = find.text('Book Tickets').first;

      await tester.ensureVisible(bookButton);
      await tester.tap(bookButton);
      await tester.pumpAndSettle();

      expect(find.byType(MovieListing), findsOneWidget);

      expect(
        find.text("Harry Potter and the Philosopher's Stone"),
        findsOneWidget,
      );

      final dropdown = find.byType(DropdownMenu<int>);

      expect(dropdown, findsOneWidget);

      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();

      final addButton = find.text('ADD TO ORDER');

      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();

      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(
        find.text('2 ticket(s) added to order'),
        findsOneWidget,
      );

      expect(basketRepository.totalTickets, 2);
      expect(basketRepository.totalPrice, 17.0);
    });
  });
}
