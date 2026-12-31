enum RequestStatus {
  pending('Pending'),
  approved('Approved'),
  declined('Declined');

  const RequestStatus(this.label);

  final String label;
}

class MembershipRequest {
  const MembershipRequest({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String teamId;
  final String userId;
  final String userName;
  final String userEmail;
  final String message;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPending => status == RequestStatus.pending;
  bool get isApproved => status == RequestStatus.approved;
  bool get isDeclined => status == RequestStatus.declined;

  MembershipRequest copyWith({
    String? message,
    RequestStatus? status,
    DateTime? updatedAt,
  }) {
    return MembershipRequest(
      id: id,
      teamId: teamId,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teamId': teamId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'message': message,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MembershipRequest.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String?;
    return MembershipRequest(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userEmail: json['userEmail'] as String,
      message: (json['message'] as String?) ?? '',
      status: RequestStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => RequestStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
