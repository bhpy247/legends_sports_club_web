import 'package:legends_sports_club/data/models/user_role.dart';

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.role,
    required this.loggedInAt,
  });

  final String userId;
  final UserRole role;
  final DateTime loggedInAt;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'role': role.name,
        'loggedInAt': loggedInAt.toIso8601String(),
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        userId: json['userId'] as String,
        role: UserRole.fromName(json['role'] as String),
        loggedInAt: DateTime.parse(json['loggedInAt'] as String),
      );
}
