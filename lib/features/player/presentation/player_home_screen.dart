import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class PlayerHomeScreen extends ConsumerWidget {
  const PlayerHomeScreen({super.key});

  Color _avatarColorFor(String preset) {
    return switch (preset) {
      'green' => AppColors.green,
      'amber' => AppColors.amberDark,
      'info' => AppColors.info,
      'purple' => AppColors.purple,
      _ => AppColors.navy,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final playerMember = ref.watch(currentPlayerMemberProvider);
    final myRegs = ref.watch(currentPlayerRegistrationsProvider);
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final matchesAsync = ref.watch(matchesProvider);

    if (tournamentsAsync.isLoading || matchesAsync.isLoading) {
      return const LoadingStateView(message: 'Loading your home page...');
    }

    final tournaments = tournamentsAsync.value ?? const <Tournament>[];
    final tournamentById = {for (final t in tournaments) t.id: t};
    final activeRegs = myRegs
        .where((r) => r.status != RegistrationStatus.cancelled)
        .toList();

    final matches = matchesAsync.value ?? const <MatchItem>[];
    final upcomingMatches = matches
        .where((m) =>
            m.status == MatchStatus.live || m.status == MatchStatus.scheduled)
        .toList();
    final nextMatch = upcomingMatches.isNotEmpty ? upcomingMatches.first : null;

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome + Single Primary Action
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
                        'Hello, ${playerMember?.fullName ?? auth.user?.displayName ?? "Player"}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Here are your tournaments, next match, and club profile.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => context.go('/register'),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('Join a Tournament'),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // 1. Enrolled Tournaments
              _SimpleSectionHeader(
                title: '1. Enrolled Tournaments',
                actionLabel: 'View all (${myRegs.length})',
                onAction: () => context.go('/player/tournaments'),
              ),
              const SizedBox(height: 10),
              if (activeRegs.isEmpty)
                EmptyStateView(
                  icon: Icons.emoji_events_outlined,
                  title: 'No tournaments yet',
                  description: 'Join an upcoming tournament to see it here.',
                  action: OutlinedButton(
                    onPressed: () => context.go('/register'),
                    child: const Text('Browse & Register'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < activeRegs.take(3).length; i++) ...[
                        if (i > 0) const Divider(),
                        Builder(
                          builder: (context) {
                            final reg = activeRegs[i];
                            final trn = tournamentById[reg.tournamentId];
                            if (trn == null) return const SizedBox.shrink();
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 8),
                              onTap: () =>
                                  context.go('/player/tournaments/${trn.id}'),
                              leading: CircleAvatar(
                                backgroundColor: trn.sport.softColor,
                                child:
                                    Icon(trn.sport.icon, color: trn.sport.color),
                              ),
                              title: Text(
                                trn.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${Formatters.dateRange(trn.startDate, trn.endDate)} • ${reg.assignedTeamName ?? reg.playingPreference}',
                              ),
                              trailing: StatusBadge(
                                label: trn.status.label,
                                foreground: AppColors.green,
                                background: AppColors.greenSoft,
                                showDot: false,
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 26),

              // 2. Next Match
              _SimpleSectionHeader(
                title: '2. Next Match',
                actionLabel: 'All matches',
                onAction: () => context.go('/matches'),
              ),
              const SizedBox(height: 10),
              if (nextMatch == null)
                const EmptyStateView(
                  icon: Icons.scoreboard_outlined,
                  title: 'No upcoming matches',
                  description: 'Scheduled fixtures will appear here.',
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SportBadge(sport: nextMatch.sport, compact: true),
                            StatusBadge(
                              label: nextMatch.status == MatchStatus.live
                                  ? 'LIVE NOW'
                                  : 'Scheduled',
                              foreground: nextMatch.status == MatchStatus.live
                                  ? AppColors.danger
                                  : AppColors.info,
                              background: nextMatch.status == MatchStatus.live
                                  ? AppColors.dangerSoft
                                  : AppColors.infoSoft,
                            ),
                            Text(
                              nextMatch.roundName,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${nextMatch.teamAName}  vs  ${nextMatch.teamBName}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${Formatters.dateTime(nextMatch.scheduledAt)} • ${nextMatch.venue}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 26),

              // 3. Profile Summary
              _SimpleSectionHeader(
                title: '3. My Profile',
                actionLabel: 'Edit profile',
                onAction: () => context.go('/player/profile'),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: playerMember != null
                            ? _avatarColorFor(playerMember.avatarPreset)
                            : AppColors.navy,
                        child: Text(
                          playerMember?.initials ??
                              auth.user?.initials ??
                              'P',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playerMember?.fullName ??
                                  auth.user?.displayName ??
                                  'Player',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              playerMember != null
                                  ? '${playerMember.memberCode} • ${playerMember.membershipTier.label} • ${playerMember.primarySport.label}'
                                  : auth.user?.email ?? '',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => context.go('/player/profile'),
                        child: const Text('Open'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimpleSectionHeader extends StatelessWidget {
  const _SimpleSectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onAction,
          child: Text('$actionLabel →'),
        ),
      ],
    );
  }
}
