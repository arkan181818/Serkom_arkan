import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ujian_serkom/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('BagShopApp initializes cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const BagShopApp());
    expect(find.byType(BagShopApp), findsOneWidget);
  });
}
