import 'package:flutter/material.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';

class SportBadge extends StatelessWidget {
  const SportBadge({
    super.key,
    required this.sport,
    this.compact = false,
  });

  final SportType sport;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: sport.softColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            sport.icon,
            size: compact ? 13 : 15,
            color: sport.color,
          ),
          const SizedBox(width: 5),
          Text(
            sport.label,
            style: TextStyle(
              color: sport.color,
              fontSize: compact ? 11.5 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
