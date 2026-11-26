import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  String _search = '';
  SportType? _sportFilter;
  MembershipTier? _tierFilter;
  bool? _activeFilter;

  void _openMemberProfile(
    BuildContext context,
    Member member,
    List<Registration> registrations,
    List<Tournament> tournaments,
  ) {
    final tournamentById = {for (final t in tournaments) t.id: t};
    final currentRegs = registrations
        .where((r) =>
            r.memberId == member.id ||
            r.fullName.toLowerCase() == member.fullName.toLowerCase())
        .toList();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
        title: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.navy,
              child: Text(
                member.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${member.memberCode} • ${member.area}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SportBadge(sport: member.primarySport),
                    StatusBadge(
                      label: member.membershipTier.label,
                      foreground: AppColors.navy,
                      background: AppColors.surfaceMuted,
                      showDot: false,
                    ),
                    StatusBadge(
                      label: member.skillLevel.label,
                      foreground: AppColors.info,
                      background: AppColors.infoSoft,
                      showDot: false,
                    ),
                    StatusBadge(
                      label: member.isActive ? 'Active' : 'Inactive',
                      foreground:
                          member.isActive ? AppColors.green : AppColors.danger,
                      background: member.isActive
                          ? AppColors.greenSoft
                          : AppColors.dangerSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    children: [
                      _ProfileInfo('Phone', member.phone),
                      _ProfileInfo('Email', member.email),
                      _ProfileInfo('Age Group', member.ageGroup),
                      _ProfileInfo(
                          'Member Since', Formatters.shortDate(member.joinedDate)),
                      _ProfileInfo(
                          'Tournaments Played', '${member.tournamentsPlayed}'),
                      _ProfileInfo('Matches Won', '${member.matchesWon}'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Secondary Sports',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: member.secondarySports
                      .map((s) => SportBadge(sport: s, compact: true))
                      .toList(),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Participation History',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                if (currentRegs.isNotEmpty) ...[
                  for (final r in currentRegs)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.emoji_events_rounded,
                          color: AppColors.green, size: 18),
                      title: Text(
                        tournamentById[r.tournamentId]?.title ??
                            '2026 Club Tournament',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Registered (${r.playingPreference}) • ${Formatters.shortDate(r.registeredAt)}',
                      ),
                      trailing: const StatusBadge(
                        label: '2026 Entry',
                        foreground: AppColors.green,
                        background: AppColors.greenSoft,
                        showDot: false,
                      ),
                    ),
                ],
                for (final past in member.pastTournaments)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded,
                        color: AppColors.textMuted, size: 18),
                    title: Text(past),
                    subtitle: const Text('Completed Club Event'),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider);
    final registrations = ref.watch(registrationsProvider).value ?? const [];
    final tournaments = ref.watch(tournamentsProvider).value ?? const [];

    return membersAsync.when(
      loading: () => const LoadingStateView(message: 'Loading 120 club members...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(membersProvider),
      ),
      data: (members) {
        final filtered = members.where((m) {
          if (_sportFilter != null &&
              m.primarySport != _sportFilter &&
              !m.secondarySports.contains(_sportFilter)) {
            return false;
          }
          if (_tierFilter != null && m.membershipTier != _tierFilter) {
            return false;
          }
          if (_activeFilter != null && m.isActive != _activeFilter) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final q = _search.toLowerCase();
            if (!m.fullName.toLowerCase().contains(q) &&
                !m.memberCode.toLowerCase().contains(q) &&
                !m.phone.toLowerCase().contains(q) &&
                !m.area.toLowerCase().contains(q)) {
              return false;
            }
          }
          return true;
        }).toList();

        final activeCount = members.where((m) => m.isActive).length;
        final isDesktop = Responsive.isDesktop(context);

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Club Members Directory',
                    subtitle:
                        '${members.length} registered members ($activeCount active) across 6 sports.',
                    trailing: StatusBadge(
                      label: 'Showing ${filtered.length} of ${members.length}',
                      foreground: AppColors.navy,
                      background: AppColors.surface,
                      showDot: false,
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
                                : 280,
                            child: TextField(
                              decoration: const InputDecoration(
                                hintText: 'Search name, ID (LSC-001), area...',
                                prefixIcon: Icon(Icons.search_rounded),
                                isDense: true,
                              ),
                              onChanged: (v) => setState(() => _search = v),
                            ),
                          ),
                          SizedBox(
                            width: 190,
                            child: DropdownButtonFormField<SportType?>(
                              initialValue: _sportFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Sport',
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem<SportType?>(
                                  value: null,
                                  child: Text('All Sports'),
                                ),
                                ...SportType.values.map(
                                  (s) => DropdownMenuItem<SportType?>(
                                    value: s,
                                    child: Text(s.label),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _sportFilter = v),
                            ),
                          ),
                          SizedBox(
                            width: 170,
                            child: DropdownButtonFormField<MembershipTier?>(
                              initialValue: _tierFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Membership',
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem<MembershipTier?>(
                                  value: null,
                                  child: Text('All Tiers'),
                                ),
                                ...MembershipTier.values.map(
                                  (t) => DropdownMenuItem<MembershipTier?>(
                                    value: t,
                                    child: Text(t.label),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _tierFilter = v),
                            ),
                          ),
                          SizedBox(
                            width: 150,
                            child: DropdownButtonFormField<bool?>(
                              initialValue: _activeFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                                isDense: true,
                              ),
                              items: const [
                                DropdownMenuItem<bool?>(
                                  value: null,
                                  child: Text('All'),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: true,
                                  child: Text('Active'),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: false,
                                  child: Text('Inactive'),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _activeFilter = v),
                            ),
                          ),
                          if (_search.isNotEmpty ||
                              _sportFilter != null ||
                              _tierFilter != null ||
                              _activeFilter != null)
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _search = '';
                                _sportFilter = null;
                                _tierFilter = null;
                                _activeFilter = null;
                              }),
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              label: const Text('Clear'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    const EmptyStateView(
                      icon: Icons.groups_outlined,
                      title: 'No members match your filters',
                      description:
                          'Try clearing the search query or selecting a different sport/tier.',
                    )
                  else if (isDesktop)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 1080),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              AppColors.surfaceMuted,
                            ),
                            columns: const [
                              DataColumn(label: Text('Member')),
                              DataColumn(label: Text('ID')),
                              DataColumn(label: Text('Primary Sport')),
                              DataColumn(label: Text('Tier & Skill')),
                              DataColumn(label: Text('Tournaments')),
                              DataColumn(label: Text('Status')),
                              DataColumn(label: Text('Action')),
                            ],
                            rows: filtered.map((m) {
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: AppColors.navy,
                                          child: Text(
                                            m.initials,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              m.fullName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '${m.area} • ${m.phone}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(
                                    m.memberCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                                  DataCell(SportBadge(
                                      sport: m.primarySport, compact: true)),
                                  DataCell(Text(
                                      '${m.membershipTier.label} • ${m.skillLevel.label}')),
                                  DataCell(Text(
                                      '${m.tournamentsPlayed} events (${m.matchesWon} wins)')),
                                  DataCell(
                                    StatusBadge(
                                      label: m.isActive ? 'Active' : 'Inactive',
                                      foreground: m.isActive
                                          ? AppColors.green
                                          : AppColors.danger,
                                      background: m.isActive
                                          ? AppColors.greenSoft
                                          : AppColors.dangerSoft,
                                    ),
                                  ),
                                  DataCell(
                                    TextButton(
                                      onPressed: () => _openMemberProfile(
                                        context,
                                        m,
                                        registrations,
                                        tournaments,
                                      ),
                                      child: const Text('View Profile'),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: filtered.map((m) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              onTap: () => _openMemberProfile(
                                context,
                                m,
                                registrations,
                                tournaments,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.navy,
                                child: Text(
                                  m.initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      m.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Text(
                                    m.memberCode,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    SportBadge(
                                        sport: m.primarySport, compact: true),
                                    StatusBadge(
                                      label: m.membershipTier.label,
                                      foreground: AppColors.navy,
                                      background: AppColors.surfaceMuted,
                                      showDot: false,
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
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
      },
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  const _ProfileInfo(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 155,
      child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}
