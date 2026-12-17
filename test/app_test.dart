import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/app.dart';

void main() {
  testWidgets('Bosh sahifa ochiladi va tablar almashadi', (tester) async {
    await tester.pumpWidget(const HidayatApp());
    await tester.pump();

    expect(find.text('KEYINGI NAMOZ'), findsOneWidget);

    await tester.tap(find.text('Duolar').last);
    await tester.pump();
    expect(find.text('Duolar'), findsWidgets);

    await tester.tap(find.text('Ko\'proq').last);
    await tester.pump();
    expect(find.text('Zikr'), findsWidgets);
  });
}
