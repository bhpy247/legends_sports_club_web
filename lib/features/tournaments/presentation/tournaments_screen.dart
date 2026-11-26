import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/features/tournaments/presentation/tournament_form_dialog.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class TournamentsScreen extends ConsumerStatefulWidget {
  const TournamentsScreen({super.key});

  @override
  ConsumerState<TournamentsScreen> createState() => _TournamentsScreenState();
}

class _TournamentsScreenState extends ConsumerState<TournamentsScreen> {
  SportType? _selectedSport;
  TournamentStatus? _selectedStatus;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final regCounts = ref.watch(tournamentRegistrationCountsProvider);

    return tournamentsAsync.when(
      loading: () => const LoadingStateView(message: 'Loading tournaments...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(tournamentsProvider),
      ),
      data: (tournaments) {
        final isManager =
            ref.watch(authStateProvider).role?.isOrganizerOrAdmin ?? false;
        final filtered = tournaments.where((t) {
          if (!isManager && !t.isPublished) return false;
          if (_selectedSport != null && t.sport != _selectedSport) return false;
          if (_selectedStatus != null && t.status != _selectedStatus) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final q = _search.toLowerCase();
            if (!t.title.toLowerCase().contains(q) &&
                !t.venue.toLowerCase().contains(q) &&
                !t.sport.label.toLowerCase().contains(q)) {
              return false;
            }
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: isManager
                        ? 'Tournament Management'
                        : 'Club Tournaments',
                    subtitle: isManager
                        ? 'Organize club championships, toggle public visibility, and monitor participant caps.'
                        : 'Browse upcoming & active tournaments and register online.',
                    trailing: isManager
                        ? FilledButton.icon(
                            onPressed: () => showTournamentFormDialog(context),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Create Tournament'),
                          )
                        : FilledButton.icon(
                            onPressed: () => context.go('/register'),
                            icon: const Icon(Icons.how_to_reg_rounded, size: 18),
                            label: const Text('Register Now'),
                          ),
                  ),
                  const SizedBox(height: 18),

                  // Search & Filter Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: Responsive.isMobile(context)
                                    ? double.infinity
                                    : 320,
                                child: TextField(
                                  decoration: const InputDecoration(
                                    hintText: 'Search tournament or venue...',
                                    prefixIcon: Icon(Icons.search_rounded),
                                    isDense: true,
                                  ),
                                  onChanged: (v) => setState(() => _search = v),
                                ),
                              ),
                              SizedBox(
                                width: Responsive.isMobile(context) ? 200 : 210,
                                child: DropdownButtonFormField<TournamentStatus?>(
                                  initialValue: _selectedStatus,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Status Filter',
                                    isDense: true,
                                  ),
                                  items: [
                                    const DropdownMenuItem<TournamentStatus?>(
                                      value: null,
                                      child: Text('All Statuses'),
                                    ),
                                    ...TournamentStatus.values.map(
                                      (s) => DropdownMenuItem<TournamentStatus?>(
                                        value: s,
                                        child: Text(s.label),
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _selectedStatus = v),
                                ),
                              ),
                              if (_selectedSport != null ||
                                  _selectedStatus != null ||
                                  _search.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () => setState(() {
                                    _selectedSport = null;
                                    _selectedStatus = null;
                                    _search = '';
                                  }),
                                  icon: const Icon(Icons.clear_rounded, size: 16),
                                  label: const Text('Reset Filters'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('All Sports'),
                                    selected: _selectedSport == null,
                                    onSelected: (_) =>
                                        setState(() => _selectedSport = null),
                                    selectedColor: AppColors.navy,
                                    labelStyle: TextStyle(
                                      color: _selectedSport == null
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                for (final sport in SportType.values)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      avatar: Icon(
                                        sport.icon,
                                        size: 16,
                                        color: _selectedSport == sport
                                            ? Colors.white
                                            : sport.color,
                                      ),
                                      label: Text(sport.label),
                                      selected: _selectedSport == sport,
                                      selectedColor: AppColors.navy,
                                      labelStyle: TextStyle(
                                        color: _selectedSport == sport
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      onSelected: (_) => setState(
                                          () => _selectedSport = sport),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.emoji_events_outlined,
                      title: 'No matching tournaments',
                      description:
                          'Try clearing the sport or status filters, or create a new tournament.',
                      action: OutlinedButton(
                        onPressed: () => setState(() {
                          _selectedSport = null;
                          _selectedStatus = null;
                          _search = '';
                        }),
                        child: const Text('Show All Tournaments'),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 900 ? 2 : 1;
                        if (cols == 1) {
                          return Column(
                            children: filtered
                                .map((t) => Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: _TournamentCard(
                                        tournament: t,
                                        participantCount: regCounts[t.id] ?? 0,
                                      ),
                                    ))
                                .toList(),
                          );
                        }

                        final cards = <Widget>[];
                        for (var i = 0; i < filtered.length; i += 2) {
                          final first = filtered[i];
                          final second =
                              (i + 1 < filtered.length) ? filtered[i + 1] : null;
                          cards.add(
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _TournamentCard(
                                      tournament: first,
                                      participantCount:
                                          regCounts[first.id] ?? 0,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: second != null
                                        ? _TournamentCard(
                                            tournament: second,
                                            participantCount:
                                                regCounts[second.id] ?? 0,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return Column(children: cards);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TournamentCard extends ConsumerWidget {
  const _TournamentCard({
    required this.tournament,
    required this.participantCount,
  });

  final Tournament tournament;
  final int participantCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratio =
        (participantCount / tournament.maxParticipants).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              children: [
                SportBadge(sport: tournament.sport),
                StatusBadge(
                  label: tournament.isPublished ? 'Published' : 'Draft',
                  foreground: tournament.isPublished
                      ? AppColors.green
                      : AppColors.textMuted,
                  background: tournament.isPublished
                      ? AppColors.greenSoft
                      : AppColors.surfaceMuted,
                ),
                StatusBadge(
                  label: tournament.registrationOpen
                      ? 'Reg. Open'
                      : 'Reg. Closed',
                  foreground: tournament.registrationOpen
                      ? AppColors.info
                      : AppColors.danger,
                  background: tournament.registrationOpen
                      ? AppColors.infoSoft
                      : AppColors.dangerSoft,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              tournament.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              tournament.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.calendar_month_rounded,
                  label: Formatters.dateRange(
                      tournament.startDate, tournament.endDate),
                ),
                _InfoChip(
                  icon: Icons.location_on_outlined,
                  label: tournament.venue,
                ),
                _InfoChip(
                  icon: Icons.payments_outlined,
                  label: 'Entry ${Formatters.currency(tournament.entryFee)}',
                ),
                _InfoChip(
                  icon: Icons.workspace_premium_outlined,
                  label: tournament.prizePool,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '$participantCount / ${tournament.maxParticipants} Participants',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tournament.status.label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AppColors.surfaceMuted,
                color: ratio >= 0.9 ? AppColors.amberDark : AppColors.green,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () =>
                      context.go('/tournaments/${tournament.id}'),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('Details'),
                ),
                if (ref.watch(authStateProvider).role?.isOrganizerOrAdmin ??
                    false) ...[
                  OutlinedButton.icon(
                    onPressed: () =>
                        showTournamentFormDialog(context, existing: tournament),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit'),
                  ),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(tournamentsProvider.notifier)
                        .togglePublished(tournament.id),
                    child: Text(
                        tournament.isPublished ? 'Unpublish' : 'Publish'),
                  ),
                ],
                if (tournament.registrationOpen)
                  TextButton.icon(
                    onPressed: () =>
                        context.go('/register?tournamentId=${tournament.id}'),
                    icon: const Icon(Icons.how_to_reg_rounded, size: 17),
                    label: const Text('Register'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
