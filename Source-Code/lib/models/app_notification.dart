import 'package:material_ui/material_ui.dart';

enum NotificationCategory {
  teamRequests('Team requests', Icons.groups_outlined),
  eventChanges('Event changes', Icons.event_note_outlined),
  communityUpdates('Community updates', Icons.volunteer_activism_outlined);

  const NotificationCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class NotificationPreferences {
  const NotificationPreferences({
    this.teamRequests = true,
    this.eventChanges = true,
    this.communityUpdates = true,
  });

  final bool teamRequests;
  final bool eventChanges;
  final bool communityUpdates;

  bool isEnabled(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.teamRequests => teamRequests,
      NotificationCategory.eventChanges => eventChanges,
      NotificationCategory.communityUpdates => communityUpdates,
    };
  }

  NotificationPreferences copyWith({
    bool? teamRequests,
    bool? eventChanges,
    bool? communityUpdates,
  }) {
    return NotificationPreferences(
      teamRequests: teamRequests ?? this.teamRequests,
      eventChanges: eventChanges ?? this.eventChanges,
      communityUpdates: communityUpdates ?? this.communityUpdates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teamRequests': teamRequests,
      'eventChanges': eventChanges,
      'communityUpdates': communityUpdates,
    };
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      teamRequests: (json['teamRequests'] as bool?) ?? true,
      eventChanges: (json['eventChanges'] as bool?) ?? true,
      communityUpdates: (json['communityUpdates'] as bool?) ?? true,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime createdAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String?;
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      category: NotificationCategory.values.firstWhere(
        (c) => c.name == catName,
        orElse: () => NotificationCategory.communityUpdates,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: (json['isRead'] as bool?) ?? false,
    );
  }
}
