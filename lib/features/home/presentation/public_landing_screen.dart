import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/announcement.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';

class PublicLandingScreen extends ConsumerWidget {
  const PublicLandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = (ref.watch(announcementsProvider).value ??
            const <Announcement>[])
        .where((a) => a.isPublished)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final auth = ref.watch(authStateProvider);
    final isMobile = Responsive.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: isMobile ? 28 : 56,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (auth.isAuthenticated) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_user_outlined,
                          size: 16, color: AppColors.green),
                      const SizedBox(width: 8),
                      Text(
                        'Signed in as ${auth.user!.displayName} (${auth.role!.label})',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => context.go(auth.role!.homeRoute),
                        child: const Text('Open Portal →'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Clean Club Hero
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navy, AppColors.navyLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.amber,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppConstants.clubName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                      fontSize: isMobile ? 28 : 38,
                    ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Text(
                  'Community tournaments, match schedules, and club updates in one simple place.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        height: 1.5,
                      ),
                ),
              ),
              const SizedBox(height: 34),

              // Only three clear primary actions
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 210,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: () => context.go('/tournaments'),
                      icon: const Icon(Icons.emoji_events_rounded, size: 20),
                      label: const Text('View Tournaments'),
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 195,
                    height: 54,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.go('/login?tab=player'),
                      icon: const Icon(Icons.person_rounded, size: 20),
                      label: const Text('Player Login'),
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 195,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () => context.go('/login?tab=admin'),
                      icon: const Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 20,
                      ),
                      label: const Text('Admin Login'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Subtle registration link (no login required)
              TextButton(
                onPressed: () => context.go('/register'),
                child: const Text(
                  'Want to join an upcoming tournament? Register without logging in →',
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 44),

              // Secondary Announcements section
              if (announcements.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Club Announcements',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/announcements'),
                            child: const Text('View all'),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      for (var i = 0; i < announcements.take(2).length; i++) ...[
                        if (i > 0) const Divider(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.campaign_outlined,
                                size: 17,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    announcements[i].title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Formatters.relativeTime(
                                        announcements[i].createdAt),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
