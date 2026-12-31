import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/models/community_need.dart';
import 'package:tevora/models/sport_team.dart';
import 'package:tevora/models/team_event.dart';
import 'package:tevora/models/user_account.dart';
import 'package:tevora/providers/auth_provider.dart';
import 'package:tevora/providers/community_needs_provider.dart';
import 'package:tevora/providers/events_provider.dart';
import 'package:tevora/providers/teams_provider.dart';
import 'package:tevora/screens/discover/team_detail_page.dart';
import 'package:tevora/utils/privacy_guard.dart';
import 'package:tevora/widgets/empty_state_view.dart';
import 'package:tevora/widgets/feedback_banner.dart';
import 'package:tevora/widgets/loading_state_view.dart';

void main() {
  late UserAccount organizer;
  late UserAccount resident;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    organizer = UserAccount(
      id: 'usr_org_kf',
      fullName: 'Priya Nair',
      email: 'priya.private@tevora.local',
      neighbourhood: 'Oakridge',
      createdAt: DateTime(2026, 1, 1),
      passwordHash: 'hash',
      salt: 'salt',
    );
    resident = UserAccount(
      id: 'usr_res_kf',
      fullName: 'Arjun Menon',
      email: 'arjun.private@tevora.local',
      neighbourhood: 'Oakridge',
      createdAt: DateTime(2026, 1, 2),
      passwordHash: 'hash',
      salt: 'salt',
    );
  });

  test('Team discovery filters, empty results, and clear filters', () {
    final teams = TeamsProvider();
    expect(teams.filteredTeams.length, 10);

    teams.setSport(SportCategory.badminton);
    expect(teams.filteredTeams.length, 1);

    teams.setLocation('Nonexistent Area');
    expect(teams.filteredTeams, isEmpty);
    expect(teams.activeFilterCount, 2);

    teams.clearFilters();
    expect(teams.hasActiveFilters, isFalse);
    expect(teams.filteredTeams.length, 10);
  });

  test('End-to-end team creation, membership request, and privacy visibility',
      () async {
    final teams = TeamsProvider(seedTeams: const []);
    final created = await teams.createTeam(
      organizer: organizer,
      name: 'Oakridge Evening Shuttles',
      sport: SportCategory.badminton,
      neighbourhood: 'Oakridge',
      location: 'Civic Hall',
      skillLevel: SkillLevel.beginner,
      schedule: 'Fridays · 7:00 PM',
      maxMembers: 12,
      description: 'Friendly Friday badminton sessions open to all neighbours.',
    );

    // Privacy: guest and pending residents cannot see organizer email.
    expect(
      PrivacyGuard.canViewOrganizerEmail(
        team: created,
        viewerUserId: null,
      ),
      isFalse,
    );
    expect(
      PrivacyGuard.canViewApplicantEmail(
        team: created,
        viewerUserId: resident.id,
      ),
      isFalse,
    );

    final req = await teams.requestMembership(
      teamId: created.id,
      user: resident,
      message: 'Looking forward to joining!',
    );
    expect(
      PrivacyGuard.canViewOrganizerEmail(
        team: created,
        viewerUserId: resident.id,
        viewerRequest: req,
      ),
      isFalse,
    );

    // Once approved by organizer, approved member can view organizer contact.
    await teams.approveRequest(
      requestId: req.id,
      actorUserId: organizer.id,
    );
    final approvedReq = teams.userRequestForTeam(created.id, resident.id);
    expect(approvedReq?.isApproved, isTrue);
    expect(
      PrivacyGuard.canViewOrganizerEmail(
        team: created,
        viewerUserId: resident.id,
        viewerRequest: approvedReq,
      ),
      isTrue,
    );
    expect(
      PrivacyGuard.canViewApplicantEmail(
        team: created,
        viewerUserId: organizer.id,
      ),
      isTrue,
    );
  });

  test('Event responses update summary and block responses when cancelled',
      () async {
    final teams = TeamsProvider(seedTeams: const []);
    final team = await teams.createTeam(
      organizer: organizer,
      name: 'Oakridge Runners',
      sport: SportCategory.running,
      neighbourhood: 'Oakridge',
      location: 'Oakridge Trailhead',
      skillLevel: SkillLevel.allLevels,
      schedule: 'Sundays · 6:30 AM',
      maxMembers: 20,
      description: 'Easy weekend social jog around the park loop.',
    );
    final events = EventsProvider(
      seedEvents: const [],
      seedAttendance: const {},
    );
    final event = await events.createEvent(
      team: team,
      organizer: organizer,
      title: 'Sunday 5K Loop',
      type: EventType.practice,
      date: DateTime(2027, 2, 1),
      timeRange: '06:30 AM – 07:30 AM',
      venue: 'Oakridge Trailhead',
    );

    await events.respondToEvent(
      eventId: event.id,
      userId: resident.id,
      status: AttendanceStatus.going,
    );
    expect(events.attendanceSummary(event.id).going, 2);

    await events.respondToEvent(
      eventId: event.id,
      userId: resident.id,
      status: AttendanceStatus.cantAttend,
    );
    expect(events.attendanceSummary(event.id).going, 1);
    expect(events.attendanceSummary(event.id).cantAttend, 1);

    await events.cancelEvent(eventId: event.id, actorUserId: organizer.id);
    await expectLater(
      events.respondToEvent(
        eventId: event.id,
        userId: resident.id,
        status: AttendanceStatus.maybe,
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('Community needs flow: post, offer help, track progress, resolve',
      () async {
    final needs = CommunityNeedsProvider(seedNeeds: const []);
    final need = await needs.postNeed(
      title: 'Extra badminton nets',
      category: NeedCategory.equipment,
      area: 'Oakridge',
      whatIsNeeded: '2 portable indoor nets',
      description: 'Need two nets for our Saturday neighbourhood open session.',
      postedBy: organizer.fullName,
      ownerId: organizer.id,
    );

    await needs.offerHelp(
      needId: need.id,
      user: resident,
      message: 'I can bring one spare net.',
    );
    expect(needs.needById(need.id)?.status, NeedStatus.inProgress);
    expect(needs.needById(need.id)?.helpers.first.userName, resident.fullName);

    await needs.postProgressUpdate(
      needId: need.id,
      owner: organizer,
      message: 'Both nets secured — ready for Saturday!',
      status: NeedStatus.resolved,
    );
    expect(needs.needById(need.id)?.isResolved, isTrue);
  });

  testWidgets('TeamDetailPage hides organizer email from guests',
      (tester) async {
    final auth = AuthProvider();
    final teams = TeamsProvider(seedTeams: const []);
    final team = await teams.createTeam(
      organizer: organizer,
      name: 'Private Email Test Club',
      sport: SportCategory.tennis,
      neighbourhood: 'Oakridge',
      location: 'Oakridge Court 1',
      skillLevel: SkillLevel.allLevels,
      schedule: 'Saturdays · 9 AM',
      maxMembers: 8,
      description: 'Friendly local tennis sessions open to neighbours.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeamDetailPage(
          teamId: team.id,
          teamsProvider: teams,
          authProvider: auth,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('priya.private@tevora.local'), findsNothing);
    expect(find.textContaining('Contact hidden until approved'), findsOneWidget);
  });

  testWidgets('LoadingStateView, FeedbackBanner, and error EmptyStateView render',
      (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const LoadingStateView(
                title: 'Loading squads...',
                message: 'Please wait.',
              ),
              FeedbackBanner(
                message: 'Could not load data.',
                tone: FeedbackTone.error,
                actionLabel: 'Retry',
                onAction: () => retried = true,
              ),
              const EmptyStateView(
                icon: Icons.error_outline,
                title: 'Nothing here',
                message: 'Try again later.',
                isError: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Loading squads...'), findsOneWidget);
    expect(find.text('Could not load data.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
    expect(find.text('Nothing here'), findsOneWidget);
  });
}
