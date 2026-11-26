import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

enum _PlayerTournamentBucket {
  upcoming('Upcoming'),
  active('Active'),
  completed('Completed'),
  cancelled('Cancelled');

  const _PlayerTournamentBucket(this.label);
  final String label;
}

class PlayerTournamentsScreen extends ConsumerStatefulWidget {
  const PlayerTournamentsScreen({super.key});

  @override
  ConsumerState<PlayerTournamentsScreen> createState() =>
      _PlayerTournamentsScreenState();
}

class _PlayerTournamentsScreenState
    extends ConsumerState<PlayerTournamentsScreen> {
  _PlayerTournamentBucket? _selectedBucket;

  _PlayerTournamentBucket _bucketFor(
    Registration reg,
    Tournament tournament,
  ) {
    if (reg.status == RegistrationStatus.cancelled) {
      return _PlayerTournamentBucket.cancelled;
    }
    switch (tournament.status) {
      case TournamentStatus.ongoing:
        return _PlayerTournamentBucket.active;
      case TournamentStatus.completed:
        return _PlayerTournamentBucket.completed;
      case TournamentStatus.upcoming:
      case TournamentStatus.registrationOpen:
        return _PlayerTournamentBucket.upcoming;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final regsAsync = ref.watch(registrationsProvider);
    final playerMember = ref.watch(currentPlayerMemberProvider);
    final myRegs = ref.watch(currentPlayerRegistrationsProvider);
    final teamSummaries = ref.watch(teamSummariesProvider).value ?? const [];

    if (tournamentsAsync.isLoading || regsAsync.isLoading) {
      return const LoadingStateView(message: 'Loading your tournaments...');
    }

    final tournaments = tournamentsAsync.value ?? const <Tournament>[];
    final tournamentById = {for (final t in tournaments) t.id: t};

    // Derive auction team assignment if the player was sold in the auction
    String? auctionTeamForPlayer(String? name) {
      if (name == null) return null;
      for (final summary in teamSummaries) {
        for (final p in summary.squad) {
          if (p.status == AuctionPlayerStatus.sold &&
              p.name.toLowerCase() == name.toLowerCase()) {
            return summary.team.name;
          }
        }
      }
      return null;
    }

    final items = <({
      Registration reg,
      Tournament tournament,
      _PlayerTournamentBucket bucket,
      String? teamName,
    })>[];

    for (final reg in myRegs) {
      final trn = tournamentById[reg.tournamentId];
      if (trn == null) continue;
      final teamName = reg.assignedTeamName ??
          (trn.hasAuction ? auctionTeamForPlayer(playerMember?.fullName) : null);
      items.add((
        reg: reg,
        tournament: trn,
        bucket: _bucketFor(reg, trn),
        teamName: teamName,
      ));
    }

    final counts = {
      for (final b in _PlayerTournamentBucket.values)
        b: items.where((e) => e.bucket == b).length,
    };

    final visibleItems = _selectedBucket == null
        ? items
        : items.where((e) => e.bucket == _selectedBucket).toList();

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'My Tournaments',
                subtitle: playerMember != null
                    ? 'Showing registrations linked to ${playerMember.fullName} (${playerMember.memberCode}).'
                    : 'Your personal tournament registrations.',
                trailing: FilledButton.icon(
                  onPressed: () => context.go('/register'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Register for Event'),
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('All (${items.length})'),
                    selected: _selectedBucket == null,
                    selectedColor: AppColors.navy,
                    labelStyle: TextStyle(
                      color: _selectedBucket == null
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedBucket = null),
                  ),
                  for (final bucket in _PlayerTournamentBucket.values)
                    ChoiceChip(
                      label: Text('${bucket.label} (${counts[bucket] ?? 0})'),
                      selected: _selectedBucket == bucket,
                      selectedColor: AppColors.navy,
                      labelStyle: TextStyle(
                        color: _selectedBucket == bucket
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedBucket = bucket),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              if (items.isEmpty)
                EmptyStateView(
                  icon: Icons.emoji_events_outlined,
                  title: 'No tournament registrations yet',
                  description:
                      'You have not registered for any tournaments yet. Browse open events to submit an entry.',
                  action: FilledButton.icon(
                    onPressed: () => context.go('/register'),
                    icon: const Icon(Icons.how_to_reg_rounded, size: 18),
                    label: const Text('Register for a Tournament'),
                  ),
                )
              else if (visibleItems.isEmpty)
                EmptyStateView(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No ${_selectedBucket?.label.toLowerCase()} tournaments',
                  description:
                      'You currently have no registrations in this category.',
                  action: OutlinedButton(
                    onPressed: () => setState(() => _selectedBucket = null),
                    child: const Text('Show All Registrations'),
                  ),
                )
              else
                Column(
                  children: visibleItems.map((entry) {
                    final reg = entry.reg;
                    final trn = entry.tournament;
                    final isCancelled =
                        reg.status == RegistrationStatus.cancelled;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Card(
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
                                  SportBadge(sport: trn.sport),
                                  StatusBadge(
                                    label: entry.bucket.label,
                                    foreground: isCancelled
                                        ? AppColors.danger
                                        : entry.bucket ==
                                                _PlayerTournamentBucket.active
                                            ? AppColors.green
                                            : AppColors.info,
                                    background: isCancelled
                                        ? AppColors.dangerSoft
                                        : entry.bucket ==
                                                _PlayerTournamentBucket.active
                                            ? AppColors.greenSoft
                                            : AppColors.infoSoft,
                                  ),
                                  StatusBadge(
                                    label: 'Reg: ${reg.status.label}',
                                    foreground: isCancelled
                                        ? AppColors.danger
                                        : AppColors.green,
                                    background: isCancelled
                                        ? AppColors.dangerSoft
                                        : AppColors.greenSoft,
                                    showDot: false,
                                  ),
                                  StatusBadge(
                                    label: 'Payment: ${reg.paymentStatus.label}',
                                    foreground:
                                        reg.paymentStatus == PaymentStatus.paid
                                            ? AppColors.green
                                            : AppColors.amberDark,
                                    background:
                                        reg.paymentStatus == PaymentStatus.paid
                                            ? AppColors.greenSoft
                                            : AppColors.amberSoft,
                                    showDot: false,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                trn.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 20,
                                runSpacing: 8,
                                children: [
                                  _DetailBit('Dates',
                                      Formatters.dateRange(trn.startDate, trn.endDate)),
                                  _DetailBit('Venue', trn.venue),
                                  _DetailBit('Ref ID', reg.effectiveReference),
                                  _DetailBit('Playing Preference',
                                      reg.playingPreference),
                                  _DetailBit(
                                    'Assigned Team',
                                    entry.teamName ?? 'Pending Draw / Auction',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Divider(),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => context
                                        .go('/player/tournaments/${trn.id}'),
                                    icon: const Icon(
                                        Icons.scoreboard_outlined,
                                        size: 17),
                                    label: const Text(
                                        'View Details & Match Fixtures'),
                                  ),
                                ],
                              ),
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

class _DetailBit extends StatelessWidget {
  const _DetailBit(this.label, this.value);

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
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
