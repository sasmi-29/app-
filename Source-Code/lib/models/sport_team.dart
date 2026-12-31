import 'package:material_ui/material_ui.dart';

enum SkillLevel {
  allLevels('All levels'),
  beginner('Beginner'),
  intermediate('Intermediate'),
  competitive('Competitive');

  const SkillLevel(this.label);

  final String label;
}

enum SportCategory {
  football('Football', Icons.sports_soccer_rounded),
  basketball('Basketball', Icons.sports_basketball_rounded),
  badminton('Badminton', Icons.sports_tennis_rounded),
  cricket('Cricket', Icons.sports_cricket_rounded),
  running('Running', Icons.directions_run_rounded),
  volleyball('Volleyball', Icons.sports_volleyball_rounded),
  tennis('Tennis', Icons.sports_tennis_outlined),
  cycling('Cycling', Icons.pedal_bike_rounded);

  const SportCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class SportTeam {
  const SportTeam({
    required this.id,
    required this.name,
    required this.sport,
    required this.location,
    required this.neighbourhood,
    required this.skillLevel,
    required this.schedule,
    required this.captainName,
    required this.memberCount,
    required this.maxMembers,
    required this.description,
    this.isOpenForNewPlayers = true,
  });

  final String id;
  final String name;
  final SportCategory sport;
  final String location;
  final String neighbourhood;
  final SkillLevel skillLevel;
  final String schedule;
  final String captainName;
  final int memberCount;
  final int maxMembers;
  final String description;
  final bool isOpenForNewPlayers;

  int get spotsLeft => (maxMembers - memberCount).clamp(0, maxMembers);
}
