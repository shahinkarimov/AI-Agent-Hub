import 'package:flutter_test/flutter_test.dart';
import 'package:zuma_radiant_quest/main.dart';

void main() {
  testWidgets('App renders main menu screen with shop and quests buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const ZumaRadiantQuestApp());
    await tester.pump();

    expect(find.text('ZUMA RADIANT QUEST'), findsOneWidget);
    expect(find.text('OYNA'), findsOneWidget);
    expect(find.text('MƏBƏD MAĞAZASI'), findsOneWidget);
    expect(find.text('MƏBƏD TAPŞIRIQLARI'), findsOneWidget);
  });
}
