import 'package:flutter_test/flutter_test.dart';
import 'package:zuma_radiant_quest/main.dart';

void main() {
  testWidgets('App renders main menu screen with title', (WidgetTester tester) async {
    await tester.pumpWidget(const ZumaRadiantQuestApp());
    await tester.pump();

    expect(find.text('ZUMA RADIANT QUEST'), findsOneWidget);
    expect(find.text('OYNA'), findsOneWidget);
    expect(find.text('MƏRHƏLƏ SEÇİMİ'), findsOneWidget);
  });
}
