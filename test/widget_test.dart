import 'package:flutter/widgets.dart';
import 'package:dinati_mobile/data/dinati_database.dart';
import 'package:dinati_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('parses money exactly into minor units', () {
    expect(parseMinorAmount('125.50'), 12550);
    expect(parseMinorAmount('7,2'), 720);
    expect(parseMinorAmount('0'), isNull);
    expect(parseMinorAmount('-4'), isNull);
    expect(parseMinorAmount('1.234'), isNull);
  });

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('stores customers and calculates debt minus payments', () async {
    final db = DinatiDatabase.instance;
    final customerId = await db.addCustomer(
      name: 'عميل اختبار',
      phone: '0999999999',
    );

    await db.addTransaction(
      customerId: customerId,
      kind: 'debt',
      amountMinor: 12550,
      currency: 'SYP',
      description: 'دين تجريبي',
    );
    await db.addTransaction(
      customerId: customerId,
      kind: 'payment',
      amountMinor: 2500,
      currency: 'SYP',
      description: 'دفعة تجريبية',
    );

    final totals = await db.totalsByCurrency();
    final syp = totals.firstWhere((row) => row['currency'] == 'SYP');
    expect(syp['debts'], greaterThanOrEqualTo(12550));
    expect(syp['payments'], greaterThanOrEqualTo(2500));

    final customers = await db.customers(search: 'عميل اختبار');
    expect(customers.any((row) => row['id'] == customerId), isTrue);
    final customer = customers.firstWhere((row) => row['id'] == customerId);
    expect(customer['balance_summary'], contains('SYP:10050'));
  });

  testWidgets('renders the Arabic Dinati dashboard', (tester) async {
    await tester.pumpWidget(const DinatiApp());
    // SQLite work must run outside the widget test's fake-async zone. Let the
    // dashboard's three initial queries complete before checking its content.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(find.text('دِيناتي'), findsOneWidget);
    expect(find.text('لوحة التحكم'), findsOneWidget);
    // ListView lazily builds off-screen children; scroll the dashboard section
    // into view before asserting that it is rendered.
    await tester.scrollUntilVisible(
      find.text('أحدث الحركات'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('أحدث الحركات'), findsOneWidget);
  });
}
