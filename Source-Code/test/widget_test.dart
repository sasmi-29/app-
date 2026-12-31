import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Tevora renders five bottom tabs on phone and team discovery',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Needs'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Find your local team on Tevora'), findsOneWidget);
    expect(find.text('10 teams found'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Oakridge Weekend Kickers'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Oakridge Weekend Kickers'), findsOneWidget);
    expect(
      find.text('Oakridge Community Pitch · Oakridge'),
      findsOneWidget,
    );
  });

  testWidgets('Tevora renders extended navigation rail on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    await tester.pumpAndSettle();

    expect(find.text('Community Needs'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Profile sign-in shows validation errors when submitted empty',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });
}
