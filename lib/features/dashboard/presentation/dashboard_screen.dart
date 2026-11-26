import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/features/tournaments/presentation/tournament_form_dialog.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersProvider);
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final registrationsAsync = ref.watch(registrationsProvider);
    final matchesAsync = ref.watch(matchesProvider);
    final auth = ref.watch(authStateProvider);
    final isAdmin = auth.role?.isAdmin ?? false;

    if (membersAsync.isLoading ||
        tournamentsAsync.isLoading ||
        registrationsAsync.isLoading ||
        matchesAsync.isLoading) {
      return const LoadingStateView(message: 'Loading dashboard...');
    }

    if (tournamentsAsync.hasError) {
      return ErrorStateView(
        error: tournamentsAsync.error!,
        onRetry: () => ref.invalidate(tournamentsProvider),
      );
    }

    final members = membersAsync.value ?? const [];
    final tournaments = tournamentsAsync.value ?? const [];
    final registrations = registrationsAsync.value ?? const [];
    final matches = matchesAsync.value ?? const [];

    final liveOrScheduledMatches = matches
        .where((m) =>
            m.status == MatchStatus.live || m.status == MatchStatus.scheduled)
        .length;
    final openTournaments =
        tournaments.where((t) => t.registrationOpen).length;

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Header + One Primary Action
              Wrap(
                spacing: 16,
                runSpacing: 14,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAdmin ? 'Admin Dashboard' : 'Organizer Dashboard',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose one of the four core management tasks below.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => showTournamentFormDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('Create Tournament'),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // 4 Main Actions Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth >= 640;
                  return GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: twoCols ? 2 : 1,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      mainAxisExtent: 156,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _MainActionCard(
                        title: 'Manage Tournaments',
                        metric: '${tournaments.length} tournaments',
                        subtitle: '$openTournaments open for registration',
                        icon: Icons.emoji_events_rounded,
                        color: AppColors.green,
                        softColor: AppColors.greenSoft,
                        onTap: () => context.go('/tournaments'),
                      ),
                      _MainActionCard(
                        title: 'Registrations',
                        metric: '${Formatters.number(registrations.length)} entries',
                        subtitle: 'Review participants, payments & guest links',
                        icon: Icons.assignment_turned_in_rounded,
                        color: AppColors.info,
                        softColor: AppColors.infoSoft,
                        onTap: () => context.go('/registrations'),
                      ),
                      _MainActionCard(
                        title: 'Matches',
                        metric: '${matches.length} fixtures',
                        subtitle: '$liveOrScheduledMatches live or upcoming',
                        icon: Icons.scoreboard_rounded,
                        color: AppColors.purple,
                        softColor: AppColors.purpleSoft,
                        onTap: () => context.go('/matches'),
                      ),
                      _MainActionCard(
                        title: 'Club Members',
                        metric: '${Formatters.number(members.length)} members',
                        subtitle: 'Search profiles & participation history',
                        icon: Icons.groups_rounded,
                        color: AppColors.amberDark,
                        softColor: AppColors.amberSoft,
                        onTap: () => context.go('/members'),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),

              // Secondary Tools strip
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
                    const Text(
                      'Secondary Tools',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => context.go('/auction'),
                          icon: const Icon(Icons.gavel_rounded, size: 17),
                          label: const Text('Auction & Teams'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/announcements'),
                          icon: const Icon(Icons.campaign_outlined, size: 17),
                          label: const Text('Announcements'),
                        ),
                        if (isAdmin)
                          OutlinedButton.icon(
                            onPressed: () => context.go('/admin/settings'),
                            icon:
                                const Icon(Icons.settings_outlined, size: 17),
                            label: const Text('Settings & Users'),
                          ),
                      ],
                    ),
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

class _MainActionCard extends StatelessWidget {
  const _MainActionCard({
    required this.title,
    required this.metric,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String title;
  final String metric;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: softColor,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, size: 22, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metric,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
