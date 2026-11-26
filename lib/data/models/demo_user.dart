import 'package:legends_sports_club/data/models/user_role.dart';

class DemoUser {
  const DemoUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.email,
    required this.role,
    required this.isActive,
    required this.demoPasscode,
    required this.avatarColorValue,
    this.memberId,
  });

  final String id;
  final String username;
  final String displayName;
  final String email;
  final UserRole role;
  final String? memberId;
  final bool isActive;
  final String demoPasscode;
  final int avatarColorValue;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  DemoUser copyWith({
    String? id,
    String? username,
    String? displayName,
    String? email,
    UserRole? role,
    String? memberId,
    bool clearMemberId = false,
    bool? isActive,
    String? demoPasscode,
    int? avatarColorValue,
  }) {
    return DemoUser(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      role: role ?? this.role,
      memberId: clearMemberId ? null : (memberId ?? this.memberId),
      isActive: isActive ?? this.isActive,
      demoPasscode: demoPasscode ?? this.demoPasscode,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'email': email,
        'role': role.name,
        'memberId': memberId,
        'isActive': isActive,
        'demoPasscode': demoPasscode,
        'avatarColorValue': avatarColorValue,
      };

  factory DemoUser.fromJson(Map<String, dynamic> json) => DemoUser(
        id: json['id'] as String,
        username: json['username'] as String,
        displayName: json['displayName'] as String,
        email: json['email'] as String,
        role: UserRole.fromName(json['role'] as String),
        memberId: json['memberId'] as String?,
        isActive: (json['isActive'] as bool?) ?? true,
        demoPasscode: (json['demoPasscode'] as String?) ?? 'demo123',
        avatarColorValue: (json['avatarColorValue'] as int?) ?? 0xFF15803D,
      );
}

class RoleAuditLog {
  const RoleAuditLog({
    required this.id,
    required this.targetUserId,
    required this.targetUserName,
    required this.actionSummary,
    required this.changedBy,
    required this.timestamp,
    this.previousRole,
    this.newRole,
  });

  final String id;
  final String targetUserId;
  final String targetUserName;
  final UserRole? previousRole;
  final UserRole? newRole;
  final String actionSummary;
  final String changedBy;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'targetUserId': targetUserId,
        'targetUserName': targetUserName,
        'previousRole': previousRole?.name,
        'newRole': newRole?.name,
        'actionSummary': actionSummary,
        'changedBy': changedBy,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RoleAuditLog.fromJson(Map<String, dynamic> json) => RoleAuditLog(
        id: json['id'] as String,
        targetUserId: json['targetUserId'] as String,
        targetUserName: json['targetUserName'] as String,
        previousRole: json['previousRole'] != null
            ? UserRole.fromName(json['previousRole'] as String)
            : null,
        newRole: json['newRole'] != null
            ? UserRole.fromName(json['newRole'] as String)
            : null,
        actionSummary: json['actionSummary'] as String,
        changedBy: json['changedBy'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
