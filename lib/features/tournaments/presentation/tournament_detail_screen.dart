import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/features/tournaments/presentation/tournament_form_dialog.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class TournamentDetailScreen extends ConsumerWidget {
  const TournamentDetailScreen({super.key, required this.tournamentId});

  final String tournamentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final registrationsAsync = ref.watch(registrationsProvider);

    if (tournamentsAsync.isLoading || registrationsAsync.isLoading) {
      return const LoadingStateView(message: 'Loading tournament details...');
    }

    final tournaments = tournamentsAsync.value ?? const [];
    final tournament = tournaments.cast<Tournament?>().firstWhere(
          (t) => t?.id == tournamentId,
          orElse: () => null,
        );

    if (tournament == null) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Tournament not found',
        description: 'The requested tournament could not be found.',
        action: FilledButton(
          onPressed: () => context.go('/tournaments'),
          child: const Text('Back to Tournaments'),
        ),
      );
    }

    final allRegs = registrationsAsync.value ?? const [];
    final regs =
        allRegs.where((r) => r.tournamentId == tournament.id).toList();
    final memberRegs =
        regs.where((r) => r.participantType == ParticipantType.member).length;
    final guestRegs =
        regs.where((r) => r.participantType == ParticipantType.guest).length;
    final spotsLeft =
        (tournament.maxParticipants - regs.length).clamp(0, 999);

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/tournaments'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('All Tournaments'),
                  ),
                ],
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
                        runSpacing: 8,
                        children: [
                          SportBadge(sport: tournament.sport),
                          StatusBadge(
                            label: tournament.status.label,
                            foreground: AppColors.info,
                            background: AppColors.infoSoft,
                          ),
                          StatusBadge(
                            label: tournament.isPublished
                                ? 'Published'
                                : 'Unpublished Draft',
                            foreground: tournament.isPublished
                                ? AppColors.green
                                : AppColors.textMuted,
                            background: tournament.isPublished
                                ? AppColors.greenSoft
                                : AppColors.surfaceMuted,
                          ),
                          StatusBadge(
                            label: tournament.registrationOpen
                                ? 'Registration Open'
                                : 'Registration Closed',
                            foreground: tournament.registrationOpen
                                ? AppColors.green
                                : AppColors.danger,
                            background: tournament.registrationOpen
                                ? AppColors.greenSoft
                                : AppColors.dangerSoft,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tournament.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tournament.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        children: [
                          _MetaItem('Dates',
                              Formatters.dateRange(tournament.startDate, tournament.endDate)),
                          _MetaItem('Registration Cutoff',
                              Formatters.shortDate(tournament.registrationDeadline)),
                          _MetaItem('Venue', tournament.venue),
                          _MetaItem('Format', tournament.format),
                          _MetaItem('Entry Fee',
                              Formatters.currency(tournament.entryFee)),
                          _MetaItem('Prize Pool', tournament.prizePool),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (tournament.registrationOpen)
                            FilledButton.icon(
                              onPressed: () => context.go(
                                  '/register?tournamentId=${tournament.id}'),
                              icon: const Icon(Icons.how_to_reg_rounded,
                                  size: 18),
                              label: const Text('Register for Tournament'),
                            ),
                          if (ref
                                  .watch(authStateProvider)
                                  .role
                                  ?.isOrganizerOrAdmin ??
                              false) ...[
                            OutlinedButton.icon(
                              onPressed: () => showTournamentFormDialog(
                                context,
                                existing: tournament,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Edit Details'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => ref
                                  .read(tournamentsProvider.notifier)
                                  .togglePublished(tournament.id),
                              icon: Icon(
                                tournament.isPublished
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                              ),
                              label: Text(tournament.isPublished
                                  ? 'Unpublish'
                                  : 'Publish'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => ref
                                  .read(tournamentsProvider.notifier)
                                  .toggleRegistrationOpen(tournament.id),
                              icon: Icon(
                                tournament.registrationOpen
                                    ? Icons.lock_outline_rounded
                                    : Icons.lock_open_rounded,
                                size: 18,
                              ),
                              label: Text(tournament.registrationOpen
                                  ? 'Close Registration'
                                  : 'Reopen Registration'),
                            ),
                            if (tournament.hasAuction)
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.amber,
                                  foregroundColor: AppColors.navy,
                                ),
                                onPressed: () => context.go('/auction'),
                                icon: const Icon(Icons.gavel_rounded, size: 18),
                                label: const Text('Open Auction Room'),
                              ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MiniKpi(
                      label: 'Total Registered',
                      value: '${regs.length} / ${tournament.maxParticipants}'),
                  _MiniKpi(label: 'Club Members', value: '$memberRegs'),
                  _MiniKpi(label: 'External Guests', value: '$guestRegs'),
                  _MiniKpi(label: 'Spots Remaining', value: '$spotsLeft'),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Registered Participants (${regs.length})',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              if (regs.isEmpty)
                EmptyStateView(
                  icon: Icons.people_outline_rounded,
                  title: 'No participants yet',
                  description:
                      'Be the first to register via the public tournament registration form.',
                  action: FilledButton(
                    onPressed: () =>
                        context.go('/register?tournamentId=${tournament.id}'),
                    child: const Text('Register Participant'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < regs.length; i++) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                regs[i].participantType == ParticipantType.member
                                    ? AppColors.greenSoft
                                    : AppColors.amberSoft,
                            child: Text(
                              regs[i].fullName.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: regs[i].participantType ==
                                        ParticipantType.member
                                    ? AppColors.green
                                    : AppColors.amberDark,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  regs[i].fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(
                                label: regs[i].participantType.label,
                                foreground: regs[i].participantType ==
                                        ParticipantType.member
                                    ? AppColors.green
                                    : AppColors.amberDark,
                                background: regs[i].participantType ==
                                        ParticipantType.member
                                    ? AppColors.greenSoft
                                    : AppColors.amberSoft,
                                showDot: false,
                              ),
                            ],
                          ),
                          subtitle: Text(
                            '${regs[i].playingPreference} • ${regs[i].mobileNumber}${regs[i].notes.isNotEmpty ? " • ${regs[i].notes}" : ""}',
                          ),
                          trailing: Text(
                            Formatters.relativeTime(regs[i].registeredAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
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

class _MetaItem extends StatelessWidget {
  const _MetaItem(this.label, this.value);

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
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
