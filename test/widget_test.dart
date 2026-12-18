import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_book_notes/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MobileBookNotesApp()));

    expect(find.text('Mobile Book Notes - PT. LSKK'), findsOneWidget);
  });
}
