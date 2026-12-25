import 'package:flutter_test/flutter_test.dart';
import 'package:dinati_mobile/main.dart';

void main() {
  testWidgets('shows the Dinati Arabic dashboard shell', (tester) async {
    await tester.pumpWidget(const DinatiApp());

    expect(find.text('دِيناتي'), findsOneWidget);
    expect(find.text('لوحة التحكم'), findsOneWidget);
    expect(find.text('إجراءات سريعة'), findsOneWidget);
  });

  testWidgets('switches to customers tab', (tester) async {
    await tester.pumpWidget(const DinatiApp());

    await tester.tap(find.text('العملاء').last);
    await tester.pumpAndSettle();

    expect(find.text('إدارة العملاء والبحث في الحسابات'), findsOneWidget);
    expect(find.text('قيد التطوير'), findsOneWidget);
  });
}
