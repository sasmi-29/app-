import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/models/app_notification.dart';
import 'package:tevora/models/community_need.dart';
import 'package:tevora/providers/auth_provider.dart';
import 'package:tevora/providers/community_needs_provider.dart';
import 'package:tevora/providers/notifications_provider.dart';
import 'package:tevora/providers/teams_provider.dart';
import 'package:tevora/screens/community/community_need_detail_page.dart';
import 'package:tevora/screens/notifications/notifications_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CommunityNeedsProvider supports help offers, owner updates, and follow',
      () async {
    final auth = AuthProvider();
    await auth.signUp(
      fullName: 'Owner Maya',
      email: 'owner@tevora.local',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    final owner = auth.currentUser!;

    await auth.signOut();
    await auth.signUp(
      fullName: 'Helper Sam',
      email: 'sam@tevora.local',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    final helper = auth.currentUser!;

    final needs = CommunityNeedsProvider(seedNeeds: const []);
    final need = await needs.postNeed(
      title: 'Need 12 football cones',
      category: NeedCategory.equipment,
      area: 'Oakridge',
      whatIsNeeded: '12 marker cones for Saturday training',
      description: 'Youth team needs cones for passing drills.',
      postedBy: owner.fullName,
      ownerId: owner.id,
    );
    expect(need.status, NeedStatus.open);

    await needs.offerHelp(
      needId: need.id,
      user: helper,
      message: 'Bringing 6 cones this weekend.',
    );
    expect(needs.needById(need.id)?.helpers.length, 1);
    expect(needs.needById(need.id)?.status, NeedStatus.inProgress);

    await expectLater(
      needs.postProgressUpdate(
        needId: need.id,
        owner: helper,
        message: 'Unauthorized update',
        status: NeedStatus.resolved,
      ),
      throwsA(isA<StateError>()),
    );

    await needs.postProgressUpdate(
      needId: need.id,
      owner: owner,
      message: 'All cones collected, thank you neighbours!',
      status: NeedStatus.resolved,
    );
    expect(needs.needById(need.id)?.status, NeedStatus.resolved);
    expect(needs.needById(need.id)?.updates.length, 1);

    await needs.toggleFollowNeed(need.id);
    expect(needs.isFollowing(need.id), isTrue);

    final reloaded = CommunityNeedsProvider(seedNeeds: const []);
    await reloaded.loadAll();
    expect(reloaded.isFollowing(need.id), isTrue);
    expect(reloaded.needById(need.id)?.isResolved, isTrue);
  });

  test('AuthProvider updateProfile persists name, neighbourhood, and bio',
      () async {
    final auth = AuthProvider();
    await auth.signUp(
      fullName: 'Maya Patel',
      email: 'maya@tevora.local',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    final ok = await auth.updateProfile(
      fullName: 'Maya K. Patel',
      neighbourhood: 'Maple Bend',
      bio: 'Weekend runner and badminton enthusiast.',
    );
    expect(ok, isTrue);
    expect(auth.currentUser?.fullName, 'Maya K. Patel');
    expect(auth.currentUser?.bio, 'Weekend runner and badminton enthusiast.');

    final reloaded = AuthProvider();
    await reloaded.loadSession();
    expect(reloaded.currentUser?.neighbourhood, 'Maple Bend');
    expect(reloaded.currentUser?.bio, contains('badminton'));
  });

  test('TeamsProvider persists saved teams', () async {
    final teams = TeamsProvider();
    final id = teams.allTeams.first.id;
    await teams.toggleSaveTeam(id);
    expect(teams.isSaved(id), isTrue);
    expect(teams.savedCount, 1);

    final reloaded = TeamsProvider();
    await reloaded.loadAll();
    expect(reloaded.isSaved(id), isTrue);
  });

  test('NotificationsProvider respects preferences and read state', () async {
    final provider = NotificationsProvider(seedNotifications: const []);
    await provider.notify(
      title: 'Team approved',
      body: 'You joined Oakridge Kickers.',
      category: NotificationCategory.teamRequests,
    );
    expect(provider.unreadCount, 1);

    await provider.updatePreferences(
      const NotificationPreferences(eventChanges: false),
    );
    final suppressed = await provider.notify(
      title: 'Event moved',
      body: 'Moved to Court 3.',
      category: NotificationCategory.eventChanges,
    );
    expect(suppressed, isNull);
    expect(provider.allNotifications.length, 1);

    await provider.markAllRead();
    expect(provider.unreadCount, 0);

    await provider.clearAll();
    expect(provider.allNotifications, isEmpty);
  });

  testWidgets('CommunityNeedDetailPage displays what is needed and helpers',
      (tester) async {
    final auth = AuthProvider();
    final needs = CommunityNeedsProvider();
    final first = needs.allNeeds.first;

    await tester.pumpWidget(
      MaterialApp(
        home: CommunityNeedDetailPage(
          needId: first.id,
          needsProvider: needs,
          authProvider: auth,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What is needed'), findsOneWidget);
    expect(find.text(first.displayWhatIsNeeded), findsOneWidget);
    expect(find.text('Who is helping (1)'), findsOneWidget);
    expect(find.text('Priya Nair'), findsOneWidget);
  });

  testWidgets('NotificationsScreen opens preferences sheet', (tester) async {
    final provider = NotificationsProvider();
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsScreen(notificationsProvider: provider),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications (2)'), findsOneWidget);
    await tester.tap(find.byTooltip('Notification preferences'));
    await tester.pumpAndSettle();

    expect(find.text('Notification preferences'), findsOneWidget);
    expect(find.text('Team requests'), findsWidgets);
    expect(find.text('Event changes'), findsWidgets);
    expect(find.text('Community updates'), findsWidgets);
  });
}
