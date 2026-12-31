import 'package:flutter_test/flutter_test.dart';
import 'package:tevora/app.dart';

void main() {
  testWidgets('Tevora app renders bootstrap shell', (tester) async {
    await tester.pumpWidget(const TevoraApp());
    expect(find.text('Tevora'), findsOneWidget);
    expect(
      find.text('Your neighbourhood sports & community hub'),
      findsOneWidget,
    );
  });
}
