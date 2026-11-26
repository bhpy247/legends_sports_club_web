import 'package:flutter/material.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';

class DemoModeBadge extends StatelessWidget {
  const DemoModeBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppConstants.demoDisclaimer,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.amber.withValues(alpha: 0.65)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: AppColors.amberDark,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              AppConstants.demoBadgeLabel,
              style: TextStyle(
                color: AppColors.amberDark,
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
