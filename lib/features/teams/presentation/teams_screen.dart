import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/confirm_dialog.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class TeamsScreen extends ConsumerStatefulWidget {
  const TeamsScreen({super.key});

  @override
  ConsumerState<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends ConsumerState<TeamsScreen> {
  String? _selectedTeamId;

  Future<void> _releasePlayer(AuctionPlayer player, String teamName) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Release Player to Auction Pool?',
      message:
          'Remove ${player.name} from $teamName and refund ${Formatters.currency(player.soldPrice ?? 0)} back to their remaining budget?',
      confirmLabel: 'Release Player',
      confirmColor: AppColors.amberDark,
    );
    if (!ok) return;
    await ref.read(auctionPlayersProvider.notifier).returnToPool(player.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${player.name} returned to auction pool.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final summariesAsync = ref.watch(teamSummariesProvider);

    return summariesAsync.when(
      loading: () => const LoadingStateView(message: 'Loading franchise teams...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(auctionTeamsProvider),
      ),
      data: (summaries) {
        if (summaries.isEmpty) {
          return const EmptyStateView(
            icon: Icons.shield_outlined,
            title: 'No teams configured',
            description: 'Auction teams will appear here.',
          );
        }

        final selected = summaries.firstWhere(
          (s) => s.team.id == _selectedTeamId,
          orElse: () => summaries.first,
        );

        final roleCounts = <PlayerRole, int>{
          for (final r in PlayerRole.values) r: 0,
        };
        for (final p in selected.squad) {
          roleCounts[p.role] = (roleCounts[p.role] ?? 0) + 1;
        }

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Franchise Teams & Squads',
                    subtitle:
                        'Inspect team owners, auction expenditure, remaining purse, and active player rosters.',
                    trailing: FilledButton.icon(
                      onPressed: () => context.go('/auction'),
                      icon: const Icon(Icons.gavel_rounded, size: 18),
                      label: const Text('Go to Auction Desk'),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Team selector grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 980
                          ? 4
                          : constraints.maxWidth >= 600
                              ? 2
                              : 1;
                      return GridView(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 162,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: summaries.map((s) {
                          final isSelected = s.team.id == selected.team.id;
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isSelected
                                    ? s.team.color
                                    : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () =>
                                  setState(() => _selectedTeamId = s.team.id),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: s.team.color,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            s.team.shortName,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            s.team.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Owner: ${s.team.ownerName}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Rem: ${Formatters.currency(s.remainingPurse)}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${s.squad.length}/${AppConstants.maxTeamSquadLimit} players',
                                          style: TextStyle(
                                            color: s.team.color,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: s.purseUsedRatio.clamp(0.0, 1.0),
                                        minHeight: 6,
                                        backgroundColor: AppColors.surfaceMuted,
                                        color: s.team.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 22),

                  // Selected Team Detail Card
                  Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: selected.team.color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                          ),
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selected.team.tagline.toUpperCase(),
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    selected.team.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Owner: ${selected.team.ownerName} (${selected.team.ownerPhone}) • Captain: ${selected.team.captainName ?? "TBD"}',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 18,
                                runSpacing: 10,
                                children: [
                                  _DarkStat('Total Purse',
                                      Formatters.currency(selected.team.totalPurse)),
                                  _DarkStat('Spent',
                                      Formatters.currency(selected.spentAmount)),
                                  _DarkStat('Remaining',
                                      Formatters.currency(selected.remainingPurse)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  for (final entry in roleCounts.entries)
                                    StatusBadge(
                                      label:
                                          '${entry.key.label}: ${entry.value}',
                                      foreground: AppColors.navy,
                                      background: AppColors.surfaceMuted,
                                      showDot: false,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Squad Roster (${selected.squad.length} players)',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 10),
                              if (selected.squad.isEmpty)
                                EmptyStateView(
                                  icon: Icons.group_add_outlined,
                                  title: 'No players signed yet',
                                  description:
                                      'Assign players to ${selected.team.name} from the Auction Room.',
                                  action: FilledButton(
                                    onPressed: () => context.go('/auction'),
                                    child: const Text('Open Auction Room'),
                                  ),
                                )
                              else
                                Column(
                                  children: [
                                    for (var i = 0;
                                        i < selected.squad.length;
                                        i++) ...[
                                      if (i > 0) const Divider(),
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: CircleAvatar(
                                          backgroundColor: selected.team.color
                                              .withValues(alpha: 0.14),
                                          child: Text(
                                            selected.squad[i].initials,
                                            style: TextStyle(
                                              color: selected.team.color,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        title: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                selected.squad[i].name,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            StatusBadge(
                                              label:
                                                  selected.squad[i].role.label,
                                              foreground: AppColors.navy,
                                              background:
                                                  AppColors.surfaceMuted,
                                              showDot: false,
                                            ),
                                          ],
                                        ),
                                        subtitle: Text(
                                          '${selected.squad[i].battingStyle} • ${selected.squad[i].bowlingStyle} • Base ${Formatters.currency(selected.squad[i].basePrice)}',
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  Formatters.currency(
                                                      selected.squad[i]
                                                              .soldPrice ??
                                                          0),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    color: AppColors.green,
                                                  ),
                                                ),
                                                const Text(
                                                  'Hammer Price',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.textMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 10),
                                            IconButton(
                                              tooltip: 'Release to Pool',
                                              onPressed: () => _releasePlayer(
                                                selected.squad[i],
                                                selected.team.name,
                                              ),
                                              icon: const Icon(
                                                Icons.undo_rounded,
                                                size: 19,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                            ],
                          ),
                        ),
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

class _DarkStat extends StatelessWidget {
  const _DarkStat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
