import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan halaman login Vistara', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pumpAndSettle();

    expect(find.text('Vistara'), findsOneWidget);
  });
}
