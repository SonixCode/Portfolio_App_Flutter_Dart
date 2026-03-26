import '../../config/constants.dart';

class User {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final String? avatar;
  final List<String> teamIds;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.avatar,
    this.teamIds = const [],
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    String? uid,
    String? email,
    String? displayName,
    UserRole? role,
    String? avatar,
    List<String>? teamIds,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      User(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        role: role ?? this.role,
        avatar: avatar ?? this.avatar,
        teamIds: teamIds ?? this.teamIds,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  String toString() =>
      'User(uid: $uid, email: $email, role: ${role.label}, displayName: $displayName)';
}
