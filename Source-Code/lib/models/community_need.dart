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

class CommunityNeed {
  const CommunityNeed({
    required this.id,
    required this.title,
    required this.category,
    required this.area,
    required this.description,
    required this.postedBy,
    required this.createdAt,
    this.isOpen = true,
  });

  final String id;
  final String title;
  final NeedCategory category;
  final String area;
  final String description;
  final String postedBy;
  final DateTime createdAt;
  final bool isOpen;

  CommunityNeed copyWith({bool? isOpen}) {
    return CommunityNeed(
      id: id,
      title: title,
      category: category,
      area: area,
      description: description,
      postedBy: postedBy,
      createdAt: createdAt,
      isOpen: isOpen ?? this.isOpen,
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
      'isOpen': isOpen,
    };
  }

  factory CommunityNeed.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String?;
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
      isOpen: (json['isOpen'] as bool?) ?? true,
    );
  }
}
