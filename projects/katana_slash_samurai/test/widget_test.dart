import 'package:flutter_test/flutter_test.dart';
import 'package:katana_slash_samurai/main.dart';

void main() {
  testWidgets('App renders main menu screen with title, modes, and navigation buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KatanaSlashApp());
    await tester.pump();

    // Verify Title & Game Modes exist on screen
    expect(find.text('KATANA SLASH'), findsOneWidget);
    expect(find.text('KLASSİK REJİM'), findsOneWidget);
    expect(find.text('ZEN REJİMİ'), findsOneWidget);
    expect(find.text('ARKADA REJİMİ'), findsOneWidget);
    expect(find.text('Dojo Mağazası'), findsOneWidget);
    expect(find.text('Tapşırıqlar'), findsOneWidget);
    expect(find.text('Təlimat'), findsOneWidget);
  });
}
