import 'package:flutter_test/flutter_test.dart';

import 'package:findmybt/app/app.dart';

void main() {
  testWidgets('App renders scan screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FindMyBTApp());
    await tester.pump();

    expect(find.text('FINDMYBT'), findsOneWidget);
    expect(find.textContaining('INICIAR SCAN'), findsOneWidget);
  });
}
