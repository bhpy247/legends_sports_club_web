import 'package:flutter/material.dart';

/// Supported sports at Legends Sports Club.
enum SportType {
  groundCricket(
    id: 'ground_cricket',
    label: 'Ground Cricket',
    shortLabel: 'Ground Cricket',
    icon: Icons.sports_cricket_rounded,
    color: Color(0xFF15803D),
    softColor: Color(0xFFDCFCE7),
    defaultPreferences: [
      'Opening Batsman',
      'Middle Order Batsman',
      'Fast Bowler',
      'Spin Bowler',
      'All-Rounder',
      'Wicketkeeper-Batsman',
    ],
  ),
  boxCricket(
    id: 'box_cricket',
    label: 'Box Cricket',
    shortLabel: 'Box Cricket',
    icon: Icons.sports_baseball_rounded,
    color: Color(0xFF0D9488),
    softColor: Color(0xFFCCFBF1),
    defaultPreferences: [
      'Power Hitter',
      'Underarm Specialist',
      'All-Rounder',
      'Wicketkeeper',
    ],
  ),
  badminton(
    id: 'badminton',
    label: 'Badminton',
    shortLabel: 'Badminton',
    icon: Icons.sports_tennis_rounded,
    color: Color(0xFF0284C7),
    softColor: Color(0xFFE0F2FE),
    defaultPreferences: [
      'Men\'s Singles',
      'Women\'s Singles',
      'Men\'s Doubles',
      'Mixed Doubles',
    ],
  ),
  tableTennis(
    id: 'table_tennis',
    label: 'Table Tennis',
    shortLabel: 'Table Tennis',
    icon: Icons.sports_rounded,
    color: Color(0xFF7C3AED),
    softColor: Color(0xFFEDE9FE),
    defaultPreferences: [
      'Singles',
      'Doubles',
      'Mixed Doubles',
    ],
  ),
  volleyball(
    id: 'volleyball',
    label: 'Volleyball',
    shortLabel: 'Volleyball',
    icon: Icons.sports_volleyball_rounded,
    color: Color(0xFFD97706),
    softColor: Color(0xFFFEF3C7),
    defaultPreferences: [
      'Setter',
      'Outside Hitter',
      'Middle Blocker',
      'Libero',
    ],
  ),
  pickleball(
    id: 'pickleball',
    label: 'Pickleball',
    shortLabel: 'Pickleball',
    icon: Icons.sports_score_rounded,
    color: Color(0xFFE11D48),
    softColor: Color(0xFFFFE4E6),
    defaultPreferences: [
      'Singles',
      'Men\'s Doubles',
      'Women\'s Doubles',
      'Mixed Doubles',
    ],
  );

  const SportType({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.defaultPreferences,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color color;
  final Color softColor;
  final List<String> defaultPreferences;

  static SportType fromId(String id) {
    return SportType.values.firstWhere(
      (s) => s.id == id || s.name == id,
      orElse: () => SportType.groundCricket,
    );
  }
}
