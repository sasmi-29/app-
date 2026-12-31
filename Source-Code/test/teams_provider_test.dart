import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/models/sport_team.dart';
import 'package:tevora/providers/teams_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('filters teams by sport, skill level, location, and search query', () {
    final provider = TeamsProvider();
    expect(provider.filteredTeams.length, provider.allTeams.length);

    provider.setSport(SportCategory.football);
    expect(provider.filteredTeams.length, 2);

    provider.setSkillLevel(SkillLevel.allLevels);
    expect(provider.filteredTeams.length, 1);
    expect(provider.filteredTeams.first.name, 'Oakridge Weekend Kickers');

    provider.clearFilters();
    provider.setLocation('Maple Bend');
    expect(provider.filteredTeams.length, 1);
    expect(provider.filteredTeams.first.sport, SportCategory.running);

    provider.clearFilters();
    provider.setSearchQuery('badminton');
    expect(provider.filteredTeams.length, 1);
    expect(provider.filteredTeams.first.skillLevel, SkillLevel.beginner);

    provider.clearFilters();
    provider.setOnlyOpenTeams(true);
    expect(
      provider.filteredTeams.every((t) => t.isOpenForNewPlayers),
      isTrue,
    );
  });

  test('toggles and persists joined teams locally', () async {
    final provider = TeamsProvider();
    const teamId = 'tm_oakridge_kickers';

    await provider.toggleJoin(teamId);
    expect(provider.isJoined(teamId), isTrue);
    expect(provider.joinedCount, 1);

    final reloaded = TeamsProvider();
    await reloaded.loadJoinedTeams();
    expect(reloaded.isJoined(teamId), isTrue);
    expect(reloaded.joinedCount, 1);

    await reloaded.toggleJoin(teamId);
    expect(reloaded.isJoined(teamId), isFalse);
  });
}
