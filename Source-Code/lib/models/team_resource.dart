import 'package:material_ui/material_ui.dart';

enum ResourceAvailability {
  available('Available', Icons.check_circle_outline_rounded),
  inUse('In use', Icons.hourglass_bottom_rounded),
  needed('Needed', Icons.priority_high_rounded);

  const ResourceAvailability(this.label, this.icon);

  final String label;
  final IconData icon;
}

class TeamResource {
  const TeamResource({
    required this.id,
    required this.teamId,
    required this.itemName,
    required this.details,
    required this.availability,
    required this.sharedBy,
    required this.updatedAt,
    this.notes = '',
  });

  final String id;
  final String teamId;
  final String itemName;
  final String details;
  final ResourceAvailability availability;
  final String sharedBy;
  final DateTime updatedAt;
  final String notes;

  TeamResource copyWith({
    String? itemName,
    String? details,
    ResourceAvailability? availability,
    String? notes,
    DateTime? updatedAt,
  }) {
    return TeamResource(
      id: id,
      teamId: teamId,
      itemName: itemName ?? this.itemName,
      details: details ?? this.details,
      availability: availability ?? this.availability,
      sharedBy: sharedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teamId': teamId,
      'itemName': itemName,
      'details': details,
      'availability': availability.name,
      'sharedBy': sharedBy,
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory TeamResource.fromJson(Map<String, dynamic> json) {
    final availName = json['availability'] as String?;
    return TeamResource(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      itemName: json['itemName'] as String,
      details: json['details'] as String,
      availability: ResourceAvailability.values.firstWhere(
        (a) => a.name == availName,
        orElse: () => ResourceAvailability.available,
      ),
      sharedBy: (json['sharedBy'] as String?) ?? 'Team member',
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      notes: (json['notes'] as String?) ?? '',
    );
  }
}
