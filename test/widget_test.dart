import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mymoney/app.dart';
import 'package:mymoney/config/firebase_config.dart';
import 'package:mymoney/models/transaction_model.dart';
import 'package:mymoney/services/auth_service.dart';
import 'package:mymoney/services/notification_service.dart';

void main() {
  setUp(() {
    useFirebase = false;
    AuthService.setDemoUserForTest(null);
    NotificationService.clearAll();
  });

  testWidgets('MyMoneyApp shows login page when logged out and dashboard after login',
      (WidgetTester tester) async {
    await initializeDateFormatting('id_ID', null);

    await tester.pumpWidget(const MyMoneyApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke MyMoney'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('MyMoney'), findsOneWidget);
    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Statistik'), findsOneWidget);
    expect(
      NotificationService.notificationsNotifier.value.first.title,
      'Login Berhasil',
    );
  });

  test('NotificationService records savings notification', () async {
    await initializeDateFormatting('id_ID', null);

    final savings = TransactionModel(
      id: '1',
      type: 'income',
      amount: 150000,
      category: 'Tabungan',
      note: 'Tabungan bulanan',
      date: DateTime(2026, 12, 12),
    );

    await NotificationService.notifyTransactionAdded(savings);

    final notifications = NotificationService.notificationsNotifier.value;
    expect(notifications, hasLength(1));
    expect(notifications.first.title, 'Uang Tabungan Tercatat');
    expect(notifications.first.body, contains('150.000'));
  });
}
