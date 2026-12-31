import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tevora/app.dart';

void main() {
  testWidgets('Tevora renders five bottom tabs on phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Needs'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Tevora renders extended navigation rail on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    expect(find.text('Community Needs'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
