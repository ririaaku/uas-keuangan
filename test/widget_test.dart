import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mymoney/app.dart';
import 'package:mymoney/config/firebase_config.dart';

void main() {
  testWidgets('MyMoneyApp renders main dashboard', (WidgetTester tester) async {
    useFirebase = false;
    await initializeDateFormatting('id_ID', null);

    await tester.pumpWidget(const MyMoneyApp());
    await tester.pumpAndSettle();

    expect(find.text('MyMoney'), findsOneWidget);
    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Statistik'), findsOneWidget);
  });
}
