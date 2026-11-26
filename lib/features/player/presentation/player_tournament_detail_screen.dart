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

class PlayerTournamentDetailScreen extends ConsumerWidget {
  const PlayerTournamentDetailScreen({super.key, required this.tournamentId});

  final String tournamentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final matchesAsync = ref.watch(matchesProvider);
    final myRegs = ref.watch(currentPlayerRegistrationsProvider);

    if (tournamentsAsync.isLoading || matchesAsync.isLoading) {
      return const LoadingStateView(message: 'Loading tournament fixtures...');
    }

    final tournaments = tournamentsAsync.value ?? const <Tournament>[];
    final tournament = tournaments.cast<Tournament?>().firstWhere(
          (t) => t?.id == tournamentId,
          orElse: () => null,
        );

    if (tournament == null) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Tournament not found',
        description: 'This tournament could not be found.',
        action: FilledButton(
          onPressed: () => context.go('/player/tournaments'),
          child: const Text('Back to My Tournaments'),
        ),
      );
    }

    final myReg = myRegs.cast<Registration?>().firstWhere(
          (r) => r?.tournamentId == tournament.id,
          orElse: () => null,
        );

    final fixtures = (matchesAsync.value ?? const <MatchItem>[])
        .where((m) => m.tournamentId == tournament.id)
        .toList();

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/player/tournaments'),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to My Tournaments'),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          SportBadge(sport: tournament.sport),
                          StatusBadge(
                            label: tournament.status.label,
                            foreground: AppColors.info,
                            background: AppColors.infoSoft,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tournament.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tournament.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 24,
                        runSpacing: 10,
                        children: [
                          _InfoPair(
                              'Schedule',
                              Formatters.dateRange(
                                  tournament.startDate, tournament.endDate)),
                          _InfoPair('Venue', tournament.venue),
                          _InfoPair('Format', tournament.format),
                          _InfoPair('Prize Pool', tournament.prizePool),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (myReg != null)
                Card(
                  color: AppColors.navy,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MY REGISTRATION SUMMARY',
                          style: TextStyle(
                            color: AppColors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 24,
                          runSpacing: 12,
                          children: [
                            _DarkInfoPair(
                                'Reference', myReg.effectiveReference),
                            _DarkInfoPair('Status', myReg.status.label),
                            _DarkInfoPair(
                                'Payment', myReg.paymentStatus.label),
                            _DarkInfoPair(
                                'Preference', myReg.playingPreference),
                            _DarkInfoPair('Team',
                                myReg.assignedTeamName ?? 'Pending Assignment'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              Text(
                'Tournament Fixtures & Results (${fixtures.length})',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              if (fixtures.isEmpty)
                const EmptyStateView(
                  icon: Icons.scoreboard_outlined,
                  title: 'No fixtures published yet',
                  description:
                      'Match schedules and live results for this tournament will appear here once published by organizers.',
                )
              else
                Column(
                  children: fixtures.map((m) {
                    final isLive = m.status == MatchStatus.live;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  StatusBadge(
                                    label: isLive ? 'LIVE' : m.status.label,
                                    foreground: isLive
                                        ? AppColors.danger
                                        : m.status == MatchStatus.completed
                                            ? AppColors.green
                                            : AppColors.navy,
                                    background: isLive
                                        ? AppColors.dangerSoft
                                        : m.status == MatchStatus.completed
                                            ? AppColors.greenSoft
                                            : AppColors.surfaceMuted,
                                  ),
                                  Text(
                                    '${m.roundName} • ${Formatters.dateTime(m.scheduledAt)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${m.teamAName} (${m.scoreA})  vs  ${m.teamBName} (${m.scoreB})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              if (m.resultSummary != null &&
                                  m.resultSummary!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  m.resultSummary!,
                                  style: const TextStyle(
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPair extends StatelessWidget {
  const _InfoPair(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DarkInfoPair extends StatelessWidget {
  const _DarkInfoPair(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
