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
    this.organizerId,
    this.organizerEmail,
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
  final String? organizerId;
  final String? organizerEmail;
  final bool isOpenForNewPlayers;

  int get spotsLeft => (maxMembers - memberCount).clamp(0, maxMembers);

  /// Returns true only when [userId] matches this team's authorized organizer.
  bool isOrganizedBy(String? userId) =>
      userId != null &&
      userId.isNotEmpty &&
      organizerId != null &&
      organizerId == userId;

  SportTeam copyWith({
    String? name,
    SportCategory? sport,
    String? location,
    String? neighbourhood,
    SkillLevel? skillLevel,
    String? schedule,
    String? captainName,
    int? memberCount,
    int? maxMembers,
    String? description,
    String? organizerId,
    String? organizerEmail,
    bool? isOpenForNewPlayers,
  }) {
    return SportTeam(
      id: id,
      name: name ?? this.name,
      sport: sport ?? this.sport,
      location: location ?? this.location,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      skillLevel: skillLevel ?? this.skillLevel,
      schedule: schedule ?? this.schedule,
      captainName: captainName ?? this.captainName,
      memberCount: memberCount ?? this.memberCount,
      maxMembers: maxMembers ?? this.maxMembers,
      description: description ?? this.description,
      organizerId: organizerId ?? this.organizerId,
      organizerEmail: organizerEmail ?? this.organizerEmail,
      isOpenForNewPlayers: isOpenForNewPlayers ?? this.isOpenForNewPlayers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sport': sport.name,
      'location': location,
      'neighbourhood': neighbourhood,
      'skillLevel': skillLevel.name,
      'schedule': schedule,
      'captainName': captainName,
      'memberCount': memberCount,
      'maxMembers': maxMembers,
      'description': description,
      'organizerId': organizerId,
      'organizerEmail': organizerEmail,
      'isOpenForNewPlayers': isOpenForNewPlayers,
    };
  }

  factory SportTeam.fromJson(Map<String, dynamic> json) {
    final sportName = json['sport'] as String?;
    final skillName = json['skillLevel'] as String?;
    return SportTeam(
      id: json['id'] as String,
      name: json['name'] as String,
      sport: SportCategory.values.firstWhere(
        (s) => s.name == sportName,
        orElse: () => SportCategory.football,
      ),
      location: json['location'] as String,
      neighbourhood: json['neighbourhood'] as String,
      skillLevel: SkillLevel.values.firstWhere(
        (l) => l.name == skillName,
        orElse: () => SkillLevel.allLevels,
      ),
      schedule: json['schedule'] as String,
      captainName: json['captainName'] as String,
      memberCount: json['memberCount'] as int,
      maxMembers: json['maxMembers'] as int,
      description: json['description'] as String,
      organizerId: json['organizerId'] as String?,
      organizerEmail: json['organizerEmail'] as String?,
      isOpenForNewPlayers: (json['isOpenForNewPlayers'] as bool?) ?? true,
    );
  }
}
