import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/auction_log.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/stat_card.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class AuctionScreen extends ConsumerStatefulWidget {
  const AuctionScreen({super.key});

  @override
  ConsumerState<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends ConsumerState<AuctionScreen> {
  String? _selectedPlayerId;
  String? _selectedTeamId;
  final _bidCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  AuctionPlayerStatus? _poolFilter = AuctionPlayerStatus.available;
  PlayerRole? _roleFilter;
  String _search = '';
  bool _busy = false;

  @override
  void dispose() {
    _bidCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _selectPlayerForDesk(
    AuctionPlayer player,
    List<TeamBudgetSummary> teams,
  ) {
    setState(() {
      _selectedPlayerId = player.id;
      _bidCtrl.text = player.basePrice.toString();
      _noteCtrl.clear();
      if (_selectedTeamId == null && teams.isNotEmpty) {
        _selectedTeamId = teams.first.team.id;
      }
    });
  }

  Future<void> _recordSale(AuctionPlayer player) async {
    if (_selectedTeamId == null) {
      _showError('Select a franchise team first.');
      return;
    }
    final price = int.tryParse(_bidCtrl.text.trim());
    if (price == null || price <= 0) {
      _showError('Enter a valid numeric hammer price.');
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(auctionPlayersProvider.notifier).recordSale(
            playerId: player.id,
            teamId: _selectedTeamId!,
            salePrice: price,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          );
      if (mounted) {
        _selectedPlayerId = null;
        _noteCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sold ${player.name} for ${Formatters.currency(price)}! Team purse updated.',
            ),
          ),
        );
      }
    } catch (err) {
      _showError(err.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markUnsold(AuctionPlayer player) async {
    setState(() => _busy = true);
    try {
      await ref.read(auctionPlayersProvider.notifier).markUnsold(
            playerId: player.id,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          );
      if (mounted) {
        _selectedPlayerId = null;
        _noteCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${player.name} marked as Unsold.')),
        );
      }
    } catch (err) {
      _showError(err.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _returnToPool(AuctionPlayer player) async {
    setState(() => _busy = true);
    try {
      await ref.read(auctionPlayersProvider.notifier).returnToPool(player.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${player.name} returned to pool. Any previous spend was refunded.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: AppColors.danger, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playersAsync = ref.watch(auctionPlayersProvider);
    final teamsAsync = ref.watch(teamSummariesProvider);
    final logsAsync = ref.watch(auctionLogsProvider);

    if (playersAsync.isLoading || teamsAsync.isLoading) {
      return const LoadingStateView(message: 'Loading cricket player auction...');
    }

    if (playersAsync.hasError) {
      return ErrorStateView(
        error: playersAsync.error!,
        onRetry: () => ref.invalidate(auctionPlayersProvider),
      );
    }

    final players = playersAsync.value ?? const [];
    final teamSummaries = teamsAsync.value ?? const [];
    final logs = logsAsync.value ?? const [];
    final teamById = {for (final t in teamSummaries) t.team.id: t};

    final availablePlayers =
        players.where((p) => p.status == AuctionPlayerStatus.available).toList();
    final soldPlayers =
        players.where((p) => p.status == AuctionPlayerStatus.sold).toList();
    final unsoldPlayers =
        players.where((p) => p.status == AuctionPlayerStatus.unsold).toList();
    final totalRemainingPurse = teamSummaries.fold<int>(
      0,
      (sum, t) => sum + t.remainingPurse,
    );

    // Pick active player on auction desk
    AuctionPlayer? deskPlayer;
    if (_selectedPlayerId != null) {
      deskPlayer = players.cast<AuctionPlayer?>().firstWhere(
            (p) => p?.id == _selectedPlayerId,
            orElse: () => null,
          );
    }
    deskPlayer ??= availablePlayers.isNotEmpty ? availablePlayers.first : null;

    if (deskPlayer != null && _bidCtrl.text.isEmpty) {
      _bidCtrl.text = deskPlayer.basePrice.toString();
    }
    if (_selectedTeamId == null && teamSummaries.isNotEmpty) {
      _selectedTeamId = teamSummaries.first.team.id;
    }

    final filteredPool = players.where((p) {
      if (_poolFilter != null && p.status != _poolFilter) return false;
      if (_roleFilter != null && p.role != _roleFilter) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        if (!p.name.toLowerCase().contains(q) &&
            !p.role.label.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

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
                title: 'Ground Cricket Player Auction',
                subtitle:
                    'Manual organizer auction desk — record hammer prices, assign players to teams, and track franchise purses.',
                trailing: OutlinedButton.icon(
                  onPressed: () => context.go('/teams'),
                  icon: const Icon(Icons.shield_outlined, size: 18),
                  label: const Text('View Team Squads'),
                ),
              ),
              const SizedBox(height: 16),

              // Overview KPIs
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900 ? 4 : 2;
                  return GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 138,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      StatCard(
                        label: 'Player Pool',
                        value: '${availablePlayers.length}',
                        subtitle: 'Ready out of ${players.length} total',
                        icon: Icons.person_search_rounded,
                        accentColor: AppColors.info,
                        softColor: AppColors.infoSoft,
                      ),
                      StatCard(
                        label: 'Players Sold',
                        value: '${soldPlayers.length}',
                        subtitle: 'Assigned across 4 teams',
                        icon: Icons.gavel_rounded,
                        accentColor: AppColors.green,
                        softColor: AppColors.greenSoft,
                      ),
                      StatCard(
                        label: 'Unsold Players',
                        value: '${unsoldPlayers.length}',
                        subtitle: 'Eligible for re-auction',
                        icon: Icons.pause_circle_outline_rounded,
                        accentColor: AppColors.amberDark,
                        softColor: AppColors.amberSoft,
                      ),
                      StatCard(
                        label: 'Remaining League Purse',
                        value: Formatters.compactCurrency(totalRemainingPurse),
                        subtitle: 'Across 4 franchise owners',
                        icon: Icons.account_balance_wallet_outlined,
                        accentColor: AppColors.navy,
                        softColor: AppColors.surfaceMuted,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Team Budgets Strip
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 960
                      ? 4
                      : constraints.maxWidth >= 600
                          ? 2
                          : 1;
                  return GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 158,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: teamSummaries.map((summary) {
                      return _TeamBudgetMiniCard(summary: summary);
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 22),

              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          _AuctionDeskPanel(
                            player: deskPlayer,
                            teamSummaries: teamSummaries,
                            selectedTeamId: _selectedTeamId,
                            bidCtrl: _bidCtrl,
                            noteCtrl: _noteCtrl,
                            busy: _busy,
                            onTeamChanged: (id) =>
                                setState(() => _selectedTeamId = id),
                            onRecordSale: () => _recordSale(deskPlayer!),
                            onMarkUnsold: () => _markUnsold(deskPlayer!),
                          ),
                          const SizedBox(height: 18),
                          _AuctionHistoryCard(logs: logs),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 7,
                      child: _PlayerPoolCard(
                        players: filteredPool,
                        totalCounts: (
                          available: availablePlayers.length,
                          sold: soldPlayers.length,
                          unsold: unsoldPlayers.length,
                          all: players.length,
                        ),
                        poolFilter: _poolFilter,
                        roleFilter: _roleFilter,
                        selectedPlayerId: deskPlayer?.id,
                        teamById: teamById,
                        onPoolFilterChanged: (f) =>
                            setState(() => _poolFilter = f),
                        onRoleFilterChanged: (r) =>
                            setState(() => _roleFilter = r),
                        onSearchChanged: (s) => setState(() => _search = s),
                        onSelectForDesk: (p) =>
                            _selectPlayerForDesk(p, teamSummaries),
                        onReturnToPool: _returnToPool,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _AuctionDeskPanel(
                      player: deskPlayer,
                      teamSummaries: teamSummaries,
                      selectedTeamId: _selectedTeamId,
                      bidCtrl: _bidCtrl,
                      noteCtrl: _noteCtrl,
                      busy: _busy,
                      onTeamChanged: (id) =>
                          setState(() => _selectedTeamId = id),
                      onRecordSale: () => _recordSale(deskPlayer!),
                      onMarkUnsold: () => _markUnsold(deskPlayer!),
                    ),
                    const SizedBox(height: 18),
                    _PlayerPoolCard(
                      players: filteredPool,
                      totalCounts: (
                        available: availablePlayers.length,
                        sold: soldPlayers.length,
                        unsold: unsoldPlayers.length,
                        all: players.length,
                      ),
                      poolFilter: _poolFilter,
                      roleFilter: _roleFilter,
                      selectedPlayerId: deskPlayer?.id,
                      teamById: teamById,
                      onPoolFilterChanged: (f) =>
                          setState(() => _poolFilter = f),
                      onRoleFilterChanged: (r) =>
                          setState(() => _roleFilter = r),
                      onSearchChanged: (s) => setState(() => _search = s),
                      onSelectForDesk: (p) =>
                          _selectPlayerForDesk(p, teamSummaries),
                      onReturnToPool: _returnToPool,
                    ),
                    const SizedBox(height: 18),
                    _AuctionHistoryCard(logs: logs),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamBudgetMiniCard extends StatelessWidget {
  const _TeamBudgetMiniCard({required this.summary});

  final TeamBudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final team = summary.team;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 28,
                  decoration: BoxDecoration(
                    color: team.color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Owner: ${team.ownerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: '${summary.squad.length}/${AppConstants.maxTeamSquadLimit}',
                  foreground: team.color,
                  background: team.color.withValues(alpha: 0.12),
                  showDot: false,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Remaining Purse',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      Text(
                        Formatters.currency(summary.remainingPurse),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Spent',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      Text(
                        Formatters.currency(summary.spentAmount),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: summary.purseUsedRatio.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.surfaceMuted,
                color: team.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuctionDeskPanel extends StatelessWidget {
  const _AuctionDeskPanel({
    required this.player,
    required this.teamSummaries,
    required this.selectedTeamId,
    required this.bidCtrl,
    required this.noteCtrl,
    required this.busy,
    required this.onTeamChanged,
    required this.onRecordSale,
    required this.onMarkUnsold,
  });

  final AuctionPlayer? player;
  final List<TeamBudgetSummary> teamSummaries;
  final String? selectedTeamId;
  final TextEditingController bidCtrl;
  final TextEditingController noteCtrl;
  final bool busy;
  final ValueChanged<String?> onTeamChanged;
  final VoidCallback onRecordSale;
  final VoidCallback onMarkUnsold;

  void _bumpBid(int delta) {
    final current = int.tryParse(bidCtrl.text.trim()) ?? (player?.basePrice ?? 0);
    bidCtrl.text = (current + delta).toString();
  }

  @override
  Widget build(BuildContext context) {
    if (player == null) {
      return const EmptyStateView(
        icon: Icons.gavel_rounded,
        title: 'No player selected on block',
        description:
            'Select any player from the Player Pool to record a sale or mark them unsold.',
      );
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.amber,
                  child: Text(
                    player!.initials,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ON THE AUCTION BLOCK',
                        style: TextStyle(
                          color: AppColors.amber,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        player!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${player!.role.label} • Age ${player!.age} • ${player!.isClubMember ? "Club Member" : "External"}',
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Base Price',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                    Text(
                      Formatters.currency(player!.basePrice),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _TagChip('Bat: ${player!.battingStyle}'),
                    _TagChip('Bowl: ${player!.bowlingStyle}'),
                    _TagChip('Rating: ${player!.rating.toStringAsFixed(1)} ★'),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedTeamId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Winning Franchise Team',
                  ),
                  items: teamSummaries.map((s) {
                    return DropdownMenuItem(
                      value: s.team.id,
                      child: Text(
                        '${s.team.name} — Rem: ${Formatters.currency(s.remainingPurse)} (${s.squad.length}/${AppConstants.maxTeamSquadLimit})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: onTeamChanged,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: bidCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Hammer Sale Price (₹)',
                    prefixIcon: Icon(Icons.currency_rupee_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: Text('Base (${Formatters.compactCurrency(player!.basePrice)})'),
                      onPressed: () =>
                          bidCtrl.text = player!.basePrice.toString(),
                    ),
                    ActionChip(
                      label: const Text('+₹1,000'),
                      onPressed: () => _bumpBid(1000),
                    ),
                    ActionChip(
                      label: const Text('+₹2,000'),
                      onPressed: () => _bumpBid(2000),
                    ),
                    ActionChip(
                      label: const Text('+₹5,000'),
                      onPressed: () => _bumpBid(5000),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Auction Note (Optional)',
                    hintText: 'e.g., Acquired after bidding war',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: busy ? null : onRecordSale,
                        icon: const Icon(Icons.gavel_rounded, size: 18),
                        label: const Text('Record Sale'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.amberDark,
                        ),
                        onPressed: busy ? null : onMarkUnsold,
                        child: const Text('Mark Unsold'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _PlayerPoolCard extends StatelessWidget {
  const _PlayerPoolCard({
    required this.players,
    required this.totalCounts,
    required this.poolFilter,
    required this.roleFilter,
    required this.selectedPlayerId,
    required this.teamById,
    required this.onPoolFilterChanged,
    required this.onRoleFilterChanged,
    required this.onSearchChanged,
    required this.onSelectForDesk,
    required this.onReturnToPool,
  });

  final List<AuctionPlayer> players;
  final ({int available, int sold, int unsold, int all}) totalCounts;
  final AuctionPlayerStatus? poolFilter;
  final PlayerRole? roleFilter;
  final String? selectedPlayerId;
  final Map<String, TeamBudgetSummary> teamById;
  final ValueChanged<AuctionPlayerStatus?> onPoolFilterChanged;
  final ValueChanged<PlayerRole?> onRoleFilterChanged;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<AuctionPlayer> onSelectForDesk;
  final ValueChanged<AuctionPlayer> onReturnToPool;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Player Auction Pool (25 Players)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text('In Pool (${totalCounts.available})'),
                  selected: poolFilter == AuctionPlayerStatus.available,
                  selectedColor: AppColors.navy,
                  labelStyle: TextStyle(
                    color: poolFilter == AuctionPlayerStatus.available
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) =>
                      onPoolFilterChanged(AuctionPlayerStatus.available),
                ),
                ChoiceChip(
                  label: Text('Sold (${totalCounts.sold})'),
                  selected: poolFilter == AuctionPlayerStatus.sold,
                  selectedColor: AppColors.navy,
                  labelStyle: TextStyle(
                    color: poolFilter == AuctionPlayerStatus.sold
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) =>
                      onPoolFilterChanged(AuctionPlayerStatus.sold),
                ),
                ChoiceChip(
                  label: Text('Unsold (${totalCounts.unsold})'),
                  selected: poolFilter == AuctionPlayerStatus.unsold,
                  selectedColor: AppColors.navy,
                  labelStyle: TextStyle(
                    color: poolFilter == AuctionPlayerStatus.unsold
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) =>
                      onPoolFilterChanged(AuctionPlayerStatus.unsold),
                ),
                ChoiceChip(
                  label: Text('All (${totalCounts.all})'),
                  selected: poolFilter == null,
                  selectedColor: AppColors.navy,
                  labelStyle: TextStyle(
                    color: poolFilter == null
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => onPoolFilterChanged(null),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search player...',
                      prefixIcon: Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                    onChanged: onSearchChanged,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 155,
                  child: DropdownButtonFormField<PlayerRole?>(
                    initialValue: roleFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<PlayerRole?>(
                        value: null,
                        child: Text('All Roles'),
                      ),
                      ...PlayerRole.values.map(
                        (r) => DropdownMenuItem<PlayerRole?>(
                          value: r,
                          child: Text(r.label),
                        ),
                      ),
                    ],
                    onChanged: onRoleFilterChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (players.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: Text('No players in this filter.')),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < players.length; i++) ...[
                    if (i > 0) const Divider(height: 14),
                    _PlayerPoolRow(
                      player: players[i],
                      isSelected: players[i].id == selectedPlayerId,
                      assignedTeam: players[i].teamId != null
                          ? teamById[players[i].teamId]
                          : null,
                      onSelect: () => onSelectForDesk(players[i]),
                      onReturnToPool: () => onReturnToPool(players[i]),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PlayerPoolRow extends StatelessWidget {
  const _PlayerPoolRow({
    required this.player,
    required this.isSelected,
    required this.assignedTeam,
    required this.onSelect,
    required this.onReturnToPool,
  });

  final AuctionPlayer player;
  final bool isSelected;
  final TeamBudgetSummary? assignedTeam;
  final VoidCallback onSelect;
  final VoidCallback onReturnToPool;

  @override
  Widget build(BuildContext context) {
    final isSold = player.status == AuctionPlayerStatus.sold;
    final isUnsold = player.status == AuctionPlayerStatus.unsold;
    final isMobile = Responsive.isMobile(context);

    final actionButton = (isSold || isUnsold)
        ? TextButton(
            onPressed: onReturnToPool,
            child: const Text('Return to Pool'),
          )
        : FilledButton.tonal(
            onPressed: onSelect,
            child: Text(isSelected ? 'On Block' : 'Auction'),
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.greenSoft.withValues(alpha: 0.45) : null,
        borderRadius: BorderRadius.circular(10),
        border: isSelected ? Border.all(color: AppColors.green) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    assignedTeam?.team.color ?? AppColors.surfaceMuted,
                child: Text(
                  player.initials,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: assignedTeam != null ? Colors.white : AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          player.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        StatusBadge(
                          label: player.role.label,
                          foreground: AppColors.navy,
                          background: AppColors.surfaceMuted,
                          showDot: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isSold && assignedTeam != null
                          ? 'Sold to ${assignedTeam!.team.name} • ${Formatters.currency(player.soldPrice ?? 0)}'
                          : 'Base ${Formatters.currency(player.basePrice)} • ${player.battingStyle} • ${player.rating.toStringAsFixed(1)}★',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                actionButton,
              ],
            ],
          ),
          if (isMobile) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: actionButton,
            ),
          ],
        ],
      ),
    );
  }
}

class _AuctionHistoryCard extends StatelessWidget {
  const _AuctionHistoryCard({required this.logs});

  final List<AuctionLog> logs;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Auction History Log',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              const Text('No auction transactions yet.')
            else
              for (var i = 0; i < logs.take(8).length; i++) ...[
                if (i > 0) const Divider(height: 16),
                Row(
                  children: [
                    Icon(
                      logs[i].action == AuctionActionType.sold
                          ? Icons.gavel_rounded
                          : logs[i].action == AuctionActionType.unsold
                              ? Icons.pause_circle_outline_rounded
                              : Icons.undo_rounded,
                      size: 18,
                      color: logs[i].action == AuctionActionType.sold
                          ? AppColors.green
                          : AppColors.amberDark,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            logs[i].action == AuctionActionType.sold
                                ? '${logs[i].playerName} → ${logs[i].teamName}'
                                : '${logs[i].playerName} (${logs[i].action.label})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          if (logs[i].note != null)
                            Text(
                              logs[i].note!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.currency(logs[i].amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          Formatters.relativeTime(logs[i].timestamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );
  }
}
