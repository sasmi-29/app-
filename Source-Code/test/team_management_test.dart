import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/models/membership_request.dart';
import 'package:tevora/models/sport_team.dart';
import 'package:tevora/models/user_account.dart';
import 'package:tevora/providers/teams_provider.dart';
import 'package:tevora/utils/team_validators.dart';

void main() {
  late UserAccount organizer;
  late UserAccount resident;
  late UserAccount otherUser;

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
    resident = UserAccount(
      id: 'usr_res',
      fullName: 'Liam Jones',
      email: 'liam@tevora.local',
      neighbourhood: 'Oakridge',
      createdAt: DateTime(2026, 1, 2),
      passwordHash: 'hash',
      salt: 'salt',
    );
    otherUser = UserAccount(
      id: 'usr_other',
      fullName: 'Nina Rao',
      email: 'nina@tevora.local',
      neighbourhood: 'Maple Bend',
      createdAt: DateTime(2026, 1, 3),
      passwordHash: 'hash',
      salt: 'salt',
    );
  });

  group('TeamValidators', () {
    test('validates required team creation fields', () {
      expect(TeamValidators.teamName(''), isNotNull);
      expect(TeamValidators.teamName('FC'), isNotNull);
      expect(TeamValidators.teamName('Oakridge Strikers'), isNull);

      expect(TeamValidators.neighbourhood(''), isNotNull);
      expect(TeamValidators.neighbourhood('Oakridge'), isNull);

      expect(TeamValidators.venue(' '), isNotNull);
      expect(TeamValidators.venue('Oakridge Pitch'), isNull);

      expect(TeamValidators.schedule(''), isNotNull);
      expect(TeamValidators.schedule('Sundays 8 AM'), isNull);

      expect(TeamValidators.description('Too short'), isNotNull);
      expect(
        TeamValidators.description('Friendly weekend games open to neighbours.'),
        isNull,
      );

      expect(TeamValidators.maxMembers('1', minAllowed: 2), isNotNull);
      expect(TeamValidators.maxMembers('abc'), isNotNull);
      expect(TeamValidators.maxMembers('16', minAllowed: 2), isNull);
    });
  });

  test('createTeam persists team and restricts edits to authorized organizer',
      () async {
    final provider = TeamsProvider(seedTeams: const []);
    final created = await provider.createTeam(
      organizer: organizer,
      name: 'Oakridge Morning Runners',
      sport: SportCategory.running,
      neighbourhood: 'Oakridge',
      location: 'Oakridge Trailhead',
      skillLevel: SkillLevel.allLevels,
      schedule: 'Saturdays · 7:00 AM',
      maxMembers: 20,
      description: 'Relaxed weekend social jogs for neighbours of every pace.',
    );

    expect(provider.canEditTeam(created, organizer.id), isTrue);
    expect(provider.canEditTeam(created, resident.id), isFalse);

    await expectLater(
      provider.updateTeam(
        teamId: created.id,
        actorUserId: otherUser.id,
        name: 'Hijacked Name',
        sport: SportCategory.football,
        neighbourhood: 'Other',
        location: 'Other',
        skillLevel: SkillLevel.competitive,
        schedule: 'Never',
        maxMembers: 5,
        description: 'Unauthorized attempt to modify team details.',
        isOpenForNewPlayers: false,
      ),
      throwsA(isA<StateError>()),
    );

    final updated = await provider.updateTeam(
      teamId: created.id,
      actorUserId: organizer.id,
      name: 'Oakridge Sunrise Runners',
      sport: SportCategory.running,
      neighbourhood: 'Oakridge',
      location: 'Oakridge Park Gate',
      skillLevel: SkillLevel.beginner,
      schedule: 'Sundays · 7:30 AM',
      maxMembers: 24,
      description: 'Friendly sunrise jogs welcoming complete beginners.',
      isOpenForNewPlayers: true,
    );
    expect(updated.name, 'Oakridge Sunrise Runners');
    expect(updated.skillLevel, SkillLevel.beginner);

    final reloaded = TeamsProvider(seedTeams: const []);
    await reloaded.loadAll();
    expect(reloaded.teamById(created.id)?.name, 'Oakridge Sunrise Runners');
  });

  test('membership requests support request, approve, decline, and auth guards',
      () async {
    final provider = TeamsProvider(seedTeams: const []);
    final team = await provider.createTeam(
      organizer: organizer,
      name: 'Harbour Badminton Club',
      sport: SportCategory.badminton,
      neighbourhood: 'Harbourfront',
      location: 'Harbour Hall',
      skillLevel: SkillLevel.beginner,
      schedule: 'Wednesdays · 6:30 PM',
      maxMembers: 10,
      description: 'Doubles badminton nights for friendly local players.',
    );

    final req = await provider.requestMembership(
      teamId: team.id,
      user: resident,
      message: 'Happy to bring extra shuttles!',
    );
    expect(req.status, RequestStatus.pending);
    expect(provider.pendingRequestsForOrganizer(organizer.id).length, 1);

    await expectLater(
      provider.approveRequest(requestId: req.id, actorUserId: otherUser.id),
      throwsA(isA<StateError>()),
    );

    await provider.approveRequest(
      requestId: req.id,
      actorUserId: organizer.id,
    );
    expect(provider.userRequestForTeam(team.id, resident.id)?.isApproved,
        isTrue);
    expect(provider.teamById(team.id)?.memberCount, 2);

    final secondReq = await provider.requestMembership(
      teamId: team.id,
      user: otherUser,
      message: 'Interested in trying out.',
    );
    await provider.declineRequest(
      requestId: secondReq.id,
      actorUserId: organizer.id,
    );
    expect(
      provider.userRequestForTeam(team.id, otherUser.id)?.isDeclined,
      isTrue,
    );
    expect(provider.teamById(team.id)?.memberCount, 2);

    final reloaded = TeamsProvider(seedTeams: const []);
    await reloaded.loadAll();
    expect(reloaded.userRequestForTeam(team.id, resident.id)?.isApproved,
        isTrue);
    expect(reloaded.userRequestForTeam(team.id, otherUser.id)?.isDeclined,
        isTrue);
  });
}
