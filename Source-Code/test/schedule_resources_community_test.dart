import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/models/community_need.dart';
import 'package:tevora/models/sport_team.dart';
import 'package:tevora/models/team_event.dart';
import 'package:tevora/models/team_resource.dart';
import 'package:tevora/models/user_account.dart';
import 'package:tevora/providers/auth_provider.dart';
import 'package:tevora/providers/community_needs_provider.dart';
import 'package:tevora/providers/events_provider.dart';
import 'package:tevora/providers/resources_provider.dart';
import 'package:tevora/screens/community/post_need_screen.dart';
import 'package:tevora/screens/schedule/schedule_screen.dart';
import 'package:tevora/providers/teams_provider.dart';

void main() {
  late UserAccount organizer;
  late UserAccount member;
  late SportTeam team;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    organizer = UserAccount(
      id: 'usr_org',
      fullName: 'Maya Patel',
      email: 'maya@tevora.local',
      neighbourhood: 'Oakridge',
      createdAt: DateTime(2026, 1, 1),
      passwordHash: 'hash',
      salt: 'salt',
    );
    member = UserAccount(
      id: 'usr_mem',
      fullName: 'Sam Lee',
      email: 'sam@tevora.local',
      neighbourhood: 'Oakridge',
      createdAt: DateTime(2026, 1, 2),
      passwordHash: 'hash',
      salt: 'salt',
    );
    team = SportTeam(
      id: 'tm_test',
      name: 'Oakridge Test Squad',
      sport: SportCategory.football,
      location: 'Oakridge Pitch',
      neighbourhood: 'Oakridge',
      skillLevel: SkillLevel.allLevels,
      schedule: 'Saturdays · 8 AM',
      captainName: organizer.fullName,
      organizerId: organizer.id,
      memberCount: 1,
      maxMembers: 16,
      description: 'Friendly test football team in Oakridge.',
    );
  });

  test('EventsProvider handles create, edit, cancel, RSVP, and organizer guards',
      () async {
    final provider = EventsProvider(
      seedEvents: const [],
      seedAttendance: const {},
    );

    final created = await provider.createEvent(
      team: team,
      organizer: organizer,
      title: 'Morning Drills',
      type: EventType.practice,
      date: DateTime(2027, 1, 10),
      timeRange: '08:00 AM – 09:00 AM',
      venue: 'Oakridge Pitch',
    );
    expect(provider.attendanceSummary(created.id).going, 1);

    await expectLater(
      provider.updateEvent(
        eventId: created.id,
        actorUserId: member.id,
        title: 'Unauthorized edit',
        type: EventType.game,
        date: DateTime(2027, 1, 11),
        timeRange: '09:00 AM – 10:00 AM',
        venue: 'Elsewhere',
      ),
      throwsA(isA<StateError>()),
    );

    final updated = await provider.updateEvent(
      eventId: created.id,
      actorUserId: organizer.id,
      title: 'Saturday Match',
      type: EventType.game,
      date: DateTime(2027, 1, 11),
      timeRange: '09:00 AM – 10:30 AM',
      venue: 'Oakridge Main Pitch',
    );
    expect(updated.title, 'Saturday Match');

    await provider.respondToEvent(
      eventId: created.id,
      userId: member.id,
      status: AttendanceStatus.maybe,
    );
    expect(provider.attendanceSummary(created.id).maybe, 1);

    await provider.cancelEvent(
      eventId: created.id,
      actorUserId: organizer.id,
    );
    expect(provider.eventById(created.id)?.isCancelled, isTrue);

    await expectLater(
      provider.respondToEvent(
        eventId: created.id,
        userId: member.id,
        status: AttendanceStatus.cantAttend,
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('ResourcesProvider adds, updates availability, persists, and removes items',
      () async {
    final provider = ResourcesProvider(seedResources: const []);
    final item = await provider.addResource(
      teamId: team.id,
      itemName: 'Size 5 Footballs',
      details: '4 match balls with pump',
      availability: ResourceAvailability.available,
      sharedBy: organizer.fullName,
      notes: 'Return after Saturday play.',
    );
    expect(provider.resourcesForTeam(team.id).length, 1);

    await provider.updateAvailability(item.id, ResourceAvailability.inUse);
    expect(
      provider.resourcesForTeam(team.id).first.availability,
      ResourceAvailability.inUse,
    );

    final reloaded = ResourcesProvider(seedResources: const []);
    await reloaded.loadAll();
    expect(reloaded.resourcesForTeam(team.id).first.itemName, 'Size 5 Footballs');

    await provider.removeResource(item.id);
    expect(provider.resourcesForTeam(team.id), isEmpty);
  });

  test('CommunityNeedsProvider posts, filters, resolves, and persists needs',
      () async {
    final provider = CommunityNeedsProvider(seedNeeds: const []);
    final need = await provider.postNeed(
      title: 'Need volunteer referee',
      category: NeedCategory.volunteers,
      area: 'Oakridge',
      description: 'Looking for a friendly volunteer for Sunday morning games.',
      postedBy: organizer.fullName,
    );
    provider.setCategory(NeedCategory.equipment);
    expect(provider.filteredNeeds, isEmpty);
    provider.setCategory(NeedCategory.volunteers);
    expect(provider.filteredNeeds.length, 1);

    await provider.toggleResolved(need.id);
    expect(provider.allNeeds.first.isOpen, isFalse);

    final reloaded = CommunityNeedsProvider(seedNeeds: const []);
    await reloaded.loadAll();
    expect(reloaded.allNeeds.first.title, 'Need volunteer referee');
  });

  testWidgets('PostNeedScreen validates required fields', (tester) async {
    final auth = AuthProvider();
    final needs = CommunityNeedsProvider(seedNeeds: const []);

    await tester.pumpWidget(
      MaterialApp(
        home: PostNeedScreen(needsProvider: needs, authProvider: auth),
      ),
    );
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, 'Post need');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title.'), findsOneWidget);
    expect(find.text('Please select a category.'), findsOneWidget);
    expect(find.text('Please enter a neighbourhood or location.'),
        findsOneWidget);
    expect(find.text('Please add a description.'), findsOneWidget);
  });

  testWidgets('ScheduleScreen displays events and attendance summary',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider();
    final teams = TeamsProvider();
    final events = EventsProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleScreen(
            eventsProvider: events,
            teamsProvider: teams,
            authProvider: auth,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Saturday Morning 7-a-Side Practice'), findsOneWidget);
    expect(find.text('2 going'), findsOneWidget);
    expect(find.text('1 maybe'), findsOneWidget);
  });
}
