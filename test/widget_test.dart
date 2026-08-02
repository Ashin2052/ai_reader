import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_pdf_reader/main.dart';
import 'package:ai_pdf_reader/providers/book_provider.dart';

void main() {
  testWidgets('renders the library screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [allBooksProvider.overrideWith((ref) async => [])],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Your library is empty'), findsOneWidget);
  });
}
