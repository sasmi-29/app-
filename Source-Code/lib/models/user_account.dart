class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.neighbourhood,
    required this.createdAt,
    required this.passwordHash,
    required this.salt,
    this.bio = '',
  });

  final String id;
  final String fullName;
  final String email;
  final String neighbourhood;
  final DateTime createdAt;
  final String passwordHash;
  final String salt;
  final String bio;

  UserAccount copyWith({
    String? fullName,
    String? neighbourhood,
    String? bio,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      createdAt: createdAt,
      passwordHash: passwordHash,
      salt: salt,
      bio: bio ?? this.bio,
    );
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'T';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'neighbourhood': neighbourhood,
      'createdAt': createdAt.toIso8601String(),
      'passwordHash': passwordHash,
      'salt': salt,
      'bio': bio,
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      neighbourhood: (json['neighbourhood'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      passwordHash: json['passwordHash'] as String,
      salt: json['salt'] as String,
      bio: (json['bio'] as String?) ?? '',
    );
  }
}
