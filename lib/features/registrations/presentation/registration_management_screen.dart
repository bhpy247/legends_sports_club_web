import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class RegistrationManagementScreen extends ConsumerStatefulWidget {
  const RegistrationManagementScreen({super.key});

  @override
  ConsumerState<RegistrationManagementScreen> createState() =>
      _RegistrationManagementScreenState();
}

class _RegistrationManagementScreenState
    extends ConsumerState<RegistrationManagementScreen> {
  String? _tournamentFilter;
  ParticipantType? _typeFilter;
  String _search = '';

  Future<void> _openLinkMemberDialog(
    Registration reg,
    List<Member> clubMembers,
  ) async {
    String? selectedMemberId = clubMembers.isNotEmpty ? clubMembers.first.id : null;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Link Guest Entry to Member'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Organizer Simulation: Link guest registration ${reg.effectiveReference} (${reg.fullName} • ${reg.mobileNumber}) to an existing club member account.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedMemberId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Club Member',
                  ),
                  items: clubMembers
                      .map((m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(
                              '${m.memberCode} — ${m.fullName} (${m.phone})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedMemberId = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedMemberId == null
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(registrationsProvider.notifier)
                            .linkGuestToMember(
                              registrationId: reg.id,
                              memberId: selectedMemberId!,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Guest registration linked to club member.'),
                            ),
                          );
                        }
                      } catch (err) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.danger,
                              content: Text(
                                err.toString().replaceFirst('Bad state: ', ''),
                              ),
                            ),
                          );
                        }
                      }
                    },
              child: const Text('Link Registration'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final regsAsync = ref.watch(registrationsProvider);
    final tournaments =
        ref.watch(tournamentsProvider).value ?? const <Tournament>[];
    final clubMembers = ref.watch(membersProvider).value ?? const <Member>[];

    return regsAsync.when(
      loading: () => const LoadingStateView(message: 'Loading registrations...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(registrationsProvider),
      ),
      data: (regs) {
        final tournamentById = {for (final t in tournaments) t.id: t};
        final filtered = regs.where((r) {
          if (_tournamentFilter != null && r.tournamentId != _tournamentFilter) {
            return false;
          }
          if (_typeFilter != null && r.participantType != _typeFilter) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final q = _search.toLowerCase();
            if (!r.fullName.toLowerCase().contains(q) &&
                !r.mobileNumber.toLowerCase().contains(q) &&
                !r.effectiveReference.toLowerCase().contains(q)) {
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
                    title: 'Registration Management',
                    subtitle:
                        'Review all member and guest entries, update payment statuses, or link guest entries to member accounts.',
                    trailing: FilledButton.icon(
                      onPressed: () => context.go('/register'),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Entry'),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: Responsive.isMobile(context)
                                ? double.infinity
                                : 260,
                            child: TextField(
                              decoration: const InputDecoration(
                                hintText: 'Search name, mobile, ref...',
                                prefixIcon: Icon(Icons.search_rounded),
                                isDense: true,
                              ),
                              onChanged: (v) => setState(() => _search = v),
                            ),
                          ),
                          SizedBox(
                            width: 260,
                            child: DropdownButtonFormField<String?>(
                              initialValue: _tournamentFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Tournament',
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('All Tournaments'),
                                ),
                                ...tournaments.map(
                                  (t) => DropdownMenuItem<String?>(
                                    value: t.id,
                                    child: Text(
                                      t.title,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _tournamentFilter = v),
                            ),
                          ),
                          SizedBox(
                            width: 180,
                            child: DropdownButtonFormField<ParticipantType?>(
                              initialValue: _typeFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Participant Type',
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem<ParticipantType?>(
                                  value: null,
                                  child: Text('All Types'),
                                ),
                                ...ParticipantType.values.map(
                                  (p) => DropdownMenuItem<ParticipantType?>(
                                    value: p,
                                    child: Text(p.label),
                                  ),
                                ),
                              ],
                              onChanged: (v) => setState(() => _typeFilter = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    const EmptyStateView(
                      icon: Icons.assignment_outlined,
                      title: 'No registrations match filters',
                      description: 'Try clearing filters to see all entries.',
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < filtered.length; i++) ...[
                            if (i > 0) const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        filtered[i].fullName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: filtered[i].effectiveReference,
                                        foreground: AppColors.navy,
                                        background: AppColors.surfaceMuted,
                                        showDot: false,
                                      ),
                                      StatusBadge(
                                        label:
                                            filtered[i].participantType.label,
                                        foreground: filtered[i].participantType ==
                                                ParticipantType.member
                                            ? AppColors.green
                                            : AppColors.amberDark,
                                        background: filtered[i].participantType ==
                                                ParticipantType.member
                                            ? AppColors.greenSoft
                                            : AppColors.amberSoft,
                                        showDot: false,
                                      ),
                                      StatusBadge(
                                        label: filtered[i].status.label,
                                        foreground: filtered[i].status ==
                                                RegistrationStatus.cancelled
                                            ? AppColors.danger
                                            : AppColors.info,
                                        background: filtered[i].status ==
                                                RegistrationStatus.cancelled
                                            ? AppColors.dangerSoft
                                            : AppColors.infoSoft,
                                      ),
                                      StatusBadge(
                                        label: filtered[i].paymentStatus.label,
                                        foreground: filtered[i].paymentStatus ==
                                                PaymentStatus.paid
                                            ? AppColors.green
                                            : AppColors.amberDark,
                                        background: filtered[i].paymentStatus ==
                                                PaymentStatus.paid
                                            ? AppColors.greenSoft
                                            : AppColors.amberSoft,
                                        showDot: false,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${tournamentById[filtered[i].tournamentId]?.title ?? "Tournament"} • ${filtered[i].playingPreference} • ${filtered[i].mobileNumber} • ${Formatters.relativeTime(filtered[i].registeredAt)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      if (filtered[i].paymentStatus !=
                                          PaymentStatus.paid)
                                        OutlinedButton.icon(
                                          onPressed: () => ref
                                              .read(registrationsProvider
                                                  .notifier)
                                              .updateStatus(
                                                registrationId: filtered[i].id,
                                                status: filtered[i].status,
                                                paymentStatus:
                                                    PaymentStatus.paid,
                                              ),
                                          icon: const Icon(
                                              Icons.payments_outlined,
                                              size: 16),
                                          label: const Text('Mark Paid'),
                                        ),
                                      if (filtered[i].status !=
                                          RegistrationStatus.cancelled)
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.danger,
                                          ),
                                          onPressed: () => ref
                                              .read(registrationsProvider
                                                  .notifier)
                                              .updateStatus(
                                                registrationId: filtered[i].id,
                                                status: RegistrationStatus
                                                    .cancelled,
                                              ),
                                          child: const Text('Cancel Entry'),
                                        ),
                                      if (filtered[i].participantType ==
                                          ParticipantType.guest)
                                        FilledButton.tonalIcon(
                                          onPressed: () =>
                                              _openLinkMemberDialog(
                                            filtered[i],
                                            clubMembers,
                                          ),
                                          icon: const Icon(Icons.link_rounded,
                                              size: 16),
                                          label: const Text(
                                              'Link to Member Account'),
                                        ),
                                    ],
                                  ),
                                ],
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
      },
    );
  }
}
