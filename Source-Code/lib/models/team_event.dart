import 'package:material_ui/material_ui.dart';

enum EventType {
  practice('Practice', Icons.fitness_center_rounded),
  game('Game', Icons.sports_score_rounded),
  event('Event', Icons.event_available_rounded);

  const EventType(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum EventStatus {
  scheduled('Scheduled'),
  cancelled('Cancelled');

  const EventStatus(this.label);

  final String label;
}

enum AttendanceStatus {
  going('Going', Icons.check_circle_outline_rounded),
  maybe('Maybe', Icons.help_outline_rounded),
  cantAttend('Can\'t attend', Icons.cancel_outlined);

  const AttendanceStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

class AttendanceSummary {
  const AttendanceSummary({
    required this.going,
    required this.maybe,
    required this.cantAttend,
  });

  final int going;
  final int maybe;
  final int cantAttend;

  int get total => going + maybe + cantAttend;
}

class TeamEvent {
  const TeamEvent({
    required this.id,
    required this.teamId,
    required this.teamName,
    required this.title,
    required this.type,
    required this.date,
    required this.timeRange,
    required this.venue,
    required this.neighbourhood,
    required this.organizerName,
    this.organizerId,
    this.notes = '',
    this.status = EventStatus.scheduled,
  });

  final String id;
  final String teamId;
  final String teamName;
  final String title;
  final EventType type;
  final DateTime date;
  final String timeRange;
  final String venue;
  final String neighbourhood;
  final String organizerName;
  final String? organizerId;
  final String notes;
  final EventStatus status;

  bool get isCancelled => status == EventStatus.cancelled;

  bool isOrganizedBy(String? userId) =>
      userId != null &&
      userId.isNotEmpty &&
      organizerId != null &&
      organizerId == userId;

  String get shortMonth => const [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MAY',
        'JUN',
        'JUL',
        'AUG',
        'SEP',
        'OCT',
        'NOV',
        'DEC',
      ][date.month - 1];

  String get dayNumber => date.day.toString().padLeft(2, '0');

  String get shortWeekday => const [
        'MON',
        'TUE',
        'WED',
        'THU',
        'FRI',
        'SAT',
        'SUN',
      ][date.weekday - 1];

  String get formattedDate => '$shortWeekday, ${date.day} $shortMonth ${date.year}';

  TeamEvent copyWith({
    String? teamId,
    String? teamName,
    String? title,
    EventType? type,
    DateTime? date,
    String? timeRange,
    String? venue,
    String? neighbourhood,
    String? notes,
    EventStatus? status,
  }) {
    return TeamEvent(
      id: id,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      title: title ?? this.title,
      type: type ?? this.type,
      date: date ?? this.date,
      timeRange: timeRange ?? this.timeRange,
      venue: venue ?? this.venue,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      organizerName: organizerName,
      organizerId: organizerId,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teamId': teamId,
      'teamName': teamName,
      'title': title,
      'type': type.name,
      'date': date.toIso8601String(),
      'timeRange': timeRange,
      'venue': venue,
      'neighbourhood': neighbourhood,
      'organizerName': organizerName,
      'organizerId': organizerId,
      'notes': notes,
      'status': status.name,
    };
  }

  factory TeamEvent.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final statusName = json['status'] as String?;
    return TeamEvent(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      teamName: json['teamName'] as String,
      title: json['title'] as String,
      type: EventType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => EventType.practice,
      ),
      date: DateTime.parse(json['date'] as String),
      timeRange: json['timeRange'] as String,
      venue: json['venue'] as String,
      neighbourhood: json['neighbourhood'] as String,
      organizerName: json['organizerName'] as String,
      organizerId: json['organizerId'] as String?,
      notes: (json['notes'] as String?) ?? '',
      status: EventStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => EventStatus.scheduled,
      ),
    );
  }
}
