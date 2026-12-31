import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/app.dart';
import 'package:tevora/models/sport_team.dart';
import 'package:tevora/providers/auth_provider.dart';
import 'package:tevora/providers/teams_provider.dart';
import 'package:tevora/screens/discover/team_detail_page.dart';
import 'package:tevora/screens/teams/create_team_screen.dart';
import 'package:tevora/screens/teams/edit_team_screen.dart';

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

  testWidgets('Discover active filter chips clear filters cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TevoraApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Football'));
    await tester.pumpAndSettle();

    expect(find.text('2 teams found (1 active)'), findsOneWidget);
    expect(find.text('Sport: Football'), findsOneWidget);
    expect(find.text('Clear all filters'), findsOneWidget);

    await tester.tap(find.text('Clear all filters'));
    await tester.pumpAndSettle();
    expect(find.text('10 teams found'), findsOneWidget);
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

  testWidgets('CreateTeamScreen validates required fields for signed-in user',
      (tester) async {
    final auth = AuthProvider();
    await auth.signUp(
      fullName: 'Maya Patel',
      email: 'maya@example.com',
      neighbourhood: '',
      password: 'Password1',
    );
    final teams = TeamsProvider(seedTeams: const []);

    await tester.pumpWidget(
      MaterialApp(
        home: CreateTeamScreen(
          teamsProvider: teams,
          authProvider: auth,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, 'Create team');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Please enter a team name.'), findsOneWidget);
    expect(find.text('Please select a sport.'), findsOneWidget);
    expect(find.text('Please enter a neighbourhood.'), findsOneWidget);
    expect(find.text('Please add a short team description.'), findsOneWidget);
  });

  testWidgets('EditTeamScreen restricts access for unauthorized users',
      (tester) async {
    final auth = AuthProvider();
    await auth.signUp(
      fullName: 'Organizer One',
      email: 'org@example.com',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    final teams = TeamsProvider(seedTeams: const []);
    final team = await teams.createTeam(
      organizer: auth.currentUser!,
      name: 'Oakridge Cyclists',
      sport: SportCategory.cycling,
      neighbourhood: 'Oakridge',
      location: 'Town Square',
      skillLevel: SkillLevel.allLevels,
      schedule: 'Sundays · 7 AM',
      maxMembers: 15,
      description: 'Easy weekend cycling club around Oakridge.',
    );

    await auth.signOut();
    await auth.signUp(
      fullName: 'Other Resident',
      email: 'other@example.com',
      neighbourhood: 'Maple Bend',
      password: 'Password1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EditTeamScreen(
          teamId: team.id,
          teamsProvider: teams,
          authProvider: auth,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('Save changes'), findsNothing);
  });

  testWidgets('TeamDetailPage shows schedule, venue, organizer, and request CTA',
      (tester) async {
    final auth = AuthProvider();
    await auth.signUp(
      fullName: 'Resident Sam',
      email: 'sam@example.com',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    final teams = TeamsProvider();
    final first = teams.allTeams.first;

    await tester.pumpWidget(
      MaterialApp(
        home: TeamDetailPage(
          teamId: first.id,
          teamsProvider: teams,
          authProvider: auth,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About this team'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Organizer'), findsOneWidget);
    expect(find.text(first.captainName), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Request membership'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Request membership'), findsOneWidget);
  });
}
