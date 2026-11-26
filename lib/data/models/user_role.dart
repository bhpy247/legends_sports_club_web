import 'package:flutter/material.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';

/// Simulated demo roles for Legends Sports Club.
enum UserRole {
  admin('ADMIN', 'Club Admin', '/admin/home'),
  organizer('ORGANIZER', 'Organizer', '/admin/home'),
  player('PLAYER', 'Player', '/player/home');

  const UserRole(this.code, this.label, this.homeRoute);

  final String code;
  final String label;
  final String homeRoute;

  bool get isAdmin => this == UserRole.admin;
  bool get isOrganizerOrAdmin =>
      this == UserRole.admin || this == UserRole.organizer;
  bool get isPlayer => this == UserRole.player;

  Color get badgeColor => switch (this) {
        UserRole.admin => AppColors.purple,
        UserRole.organizer => AppColors.green,
        UserRole.player => AppColors.info,
      };

  Color get badgeSoftColor => switch (this) {
        UserRole.admin => AppColors.purpleSoft,
        UserRole.organizer => AppColors.greenSoft,
        UserRole.player => AppColors.infoSoft,
      };

  static UserRole fromName(String value) {
    return UserRole.values.firstWhere(
      (e) =>
          e.name == value ||
          e.code.toLowerCase() == value.toLowerCase() ||
          e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => UserRole.player,
    );
  }
}
