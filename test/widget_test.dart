import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan katalog destinasi Vistara tanpa login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jelajah Destinasi'), findsOneWidget);
    expect(find.text('Kawah Putih Ciwidey'), findsOneWidget);
    expect(find.text('Reservasi'), findsOneWidget);
  });
}
