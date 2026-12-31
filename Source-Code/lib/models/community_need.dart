import 'package:material_ui/material_ui.dart';

enum NeedCategory {
  equipment('Equipment', Icons.inventory_2_outlined),
  volunteers('Volunteers', Icons.volunteer_activism_outlined),
  venues('Venues', Icons.location_city_outlined),
  coaching('Coaching', Icons.sports_outlined),
  other('Other', Icons.help_outline_rounded);

  const NeedCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum NeedStatus {
  open('Open'),
  inProgress('In progress'),
  resolved('Resolved');

  const NeedStatus(this.label);

  final String label;
}

class CommunityHelpOffer {
  const CommunityHelpOffer({
    required this.id,
    required this.userId,
    required this.userName,
    required this.message,
    required this.offeredAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String message;
  final DateTime offeredAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'message': message,
      'offeredAt': offeredAt.toIso8601String(),
    };
  }

  factory CommunityHelpOffer.fromJson(Map<String, dynamic> json) {
    return CommunityHelpOffer(
      id: json['id'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      message: (json['message'] as String?) ?? '',
      offeredAt: DateTime.parse(json['offeredAt'] as String),
    );
  }
}

class NeedProgressUpdate {
  const NeedProgressUpdate({
    required this.id,
    required this.authorName,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final String message;
  final NeedStatus status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'message': message,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NeedProgressUpdate.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String?;
    return NeedProgressUpdate(
      id: json['id'] as String,
      authorName: json['authorName'] as String,
      message: json['message'] as String,
      status: NeedStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => NeedStatus.open,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class CommunityNeed {
  const CommunityNeed({
    required this.id,
    required this.title,
    required this.category,
    required this.area,
    required this.description,
    required this.postedBy,
    required this.createdAt,
    this.ownerId,
    this.whatIsNeeded = '',
    this.status = NeedStatus.open,
    this.helpers = const [],
    this.updates = const [],
  });

  final String id;
  final String title;
  final NeedCategory category;
  final String area;
  final String description;
  final String postedBy;
  final DateTime createdAt;
  final String? ownerId;
  final String whatIsNeeded;
  final NeedStatus status;
  final List<CommunityHelpOffer> helpers;
  final List<NeedProgressUpdate> updates;

  bool get isOpen => status == NeedStatus.open;
  bool get isInProgress => status == NeedStatus.inProgress;
  bool get isResolved => status == NeedStatus.resolved;

  String get displayWhatIsNeeded =>
      whatIsNeeded.trim().isNotEmpty ? whatIsNeeded : description;

  bool isOwnedBy(String? userId) =>
      userId != null &&
      userId.isNotEmpty &&
      ownerId != null &&
      ownerId == userId;

  bool isHelpedBy(String? userId) =>
      userId != null &&
      userId.isNotEmpty &&
      helpers.any((h) => h.userId == userId);

  CommunityNeed copyWith({
    NeedStatus? status,
    String? whatIsNeeded,
    List<CommunityHelpOffer>? helpers,
    List<NeedProgressUpdate>? updates,
  }) {
    return CommunityNeed(
      id: id,
      title: title,
      category: category,
      area: area,
      description: description,
      postedBy: postedBy,
      createdAt: createdAt,
      ownerId: ownerId,
      whatIsNeeded: whatIsNeeded ?? this.whatIsNeeded,
      status: status ?? this.status,
      helpers: helpers ?? this.helpers,
      updates: updates ?? this.updates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'area': area,
      'description': description,
      'postedBy': postedBy,
      'createdAt': createdAt.toIso8601String(),
      'ownerId': ownerId,
      'whatIsNeeded': whatIsNeeded,
      'status': status.name,
      'isOpen': isOpen,
      'helpers': helpers.map((h) => h.toJson()).toList(),
      'updates': updates.map((u) => u.toJson()).toList(),
    };
  }

  factory CommunityNeed.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String?;
    final statusName = json['status'] as String?;
    final legacyOpen = json['isOpen'] as bool?;
    final resolvedStatus = statusName != null
        ? NeedStatus.values.firstWhere(
            (s) => s.name == statusName,
            orElse: () => NeedStatus.open,
          )
        : ((legacyOpen ?? true) ? NeedStatus.open : NeedStatus.resolved);

    final helpersRaw = json['helpers'] as List<dynamic>? ?? const [];
    final updatesRaw = json['updates'] as List<dynamic>? ?? const [];

    return CommunityNeed(
      id: json['id'] as String,
      title: json['title'] as String,
      category: NeedCategory.values.firstWhere(
        (c) => c.name == catName,
        orElse: () => NeedCategory.other,
      ),
      area: json['area'] as String,
      description: json['description'] as String,
      postedBy: (json['postedBy'] as String?) ?? 'Local resident',
      createdAt: DateTime.parse(json['createdAt'] as String),
      ownerId: json['ownerId'] as String?,
      whatIsNeeded: (json['whatIsNeeded'] as String?) ?? '',
      status: resolvedStatus,
      helpers: helpersRaw
          .map((e) => CommunityHelpOffer.fromJson(e as Map<String, dynamic>))
          .toList(),
      updates: updatesRaw
          .map((e) => NeedProgressUpdate.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
