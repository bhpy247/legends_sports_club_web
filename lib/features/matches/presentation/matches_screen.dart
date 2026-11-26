import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  SportType? _sportFilter;
  MatchStatus? _statusFilter;

  Future<void> _openUpdateResultDialog(MatchItem match) async {
    final scoreACtrl = TextEditingController(text: match.scoreA);
    final scoreBCtrl = TextEditingController(text: match.scoreB);
    final summaryCtrl = TextEditingController(text: match.resultSummary ?? '');
    var status = match.status;
    String? winner = match.winnerName;

    final scoreHint = switch (match.sport) {
      SportType.groundCricket => 'e.g. 164/5 (20.0)',
      SportType.boxCricket => 'e.g. 74/3 (6.0)',
      SportType.badminton => 'e.g. 21-17, 18-21, 21-15',
      SportType.tableTennis => 'e.g. 11-9, 8-11, 11-7, 11-9',
      SportType.volleyball => 'e.g. 25-21, 25-19',
      SportType.pickleball => 'e.g. 11-8, 11-6',
    };

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Update Match: ${match.teamAName} vs ${match.teamBName}'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SportBadge(sport: match.sport),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<MatchStatus>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Match Status'),
                    items: MatchStatus.values
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => status = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: scoreACtrl,
                    decoration: InputDecoration(
                      labelText: '${match.teamAName} Score',
                      hintText: scoreHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: scoreBCtrl,
                    decoration: InputDecoration(
                      labelText: '${match.teamBName} Score',
                      hintText: scoreHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: winner == match.teamAName ||
                            winner == match.teamBName
                        ? winner
                        : null,
                    decoration: const InputDecoration(labelText: 'Select Winner'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('No winner yet / Draw'),
                      ),
                      DropdownMenuItem<String?>(
                        value: match.teamAName,
                        child: Text(match.teamAName),
                      ),
                      DropdownMenuItem<String?>(
                        value: match.teamBName,
                        child: Text(match.teamBName),
                      ),
                    ],
                    onChanged: (v) {
                      setDialogState(() {
                        winner = v;
                        if (v != null && summaryCtrl.text.trim().isEmpty) {
                          summaryCtrl.text = '$v won the match';
                        }
                        if (v != null && status == MatchStatus.scheduled) {
                          status = MatchStatus.completed;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: summaryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Result Summary',
                      hintText: 'e.g., Legends Strikers won by 14 runs',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await ref.read(matchesProvider.notifier).updateResult(
                      matchId: match.id,
                      scoreA: scoreACtrl.text.trim(),
                      scoreB: scoreBCtrl.text.trim(),
                      status: status,
                      winnerName: winner,
                      resultSummary: summaryCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Match scoreboard and result updated.'),
                    ),
                  );
                }
              },
              child: const Text('Save Result'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matchesAsync = ref.watch(matchesProvider);
    final isManager =
        ref.watch(authStateProvider).role?.isOrganizerOrAdmin ?? false;

    return matchesAsync.when(
      loading: () => const LoadingStateView(message: 'Loading match schedule...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(matchesProvider),
      ),
      data: (matches) {
        final filtered = matches.where((m) {
          if (_sportFilter != null && m.sport != _sportFilter) return false;
          if (_statusFilter != null && m.status != _statusFilter) return false;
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
                  const SectionHeader(
                    title: 'Match Schedule & Scoreboard',
                    subtitle:
                        'Sport-wise fixtures, live scores, and instant winner updates across all 6 club sports.',
                  ),
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: Text('All (${matches.length})'),
                                selected: _statusFilter == null,
                                selectedColor: AppColors.navy,
                                labelStyle: TextStyle(
                                  color: _statusFilter == null
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) =>
                                    setState(() => _statusFilter = null),
                              ),
                              for (final st in MatchStatus.values)
                                ChoiceChip(
                                  label: Text(
                                      '${st.label} (${matches.where((m) => m.status == st).length})'),
                                  selected: _statusFilter == st,
                                  selectedColor: AppColors.navy,
                                  labelStyle: TextStyle(
                                    color: _statusFilter == st
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = st),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('All Sports'),
                                    selected: _sportFilter == null,
                                    selectedColor: AppColors.green,
                                    labelStyle: TextStyle(
                                      color: _sportFilter == null
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) =>
                                        setState(() => _sportFilter = null),
                                  ),
                                ),
                                for (final sport in SportType.values)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      avatar: Icon(
                                        sport.icon,
                                        size: 16,
                                        color: _sportFilter == sport
                                            ? Colors.white
                                            : sport.color,
                                      ),
                                      label: Text(sport.label),
                                      selected: _sportFilter == sport,
                                      selectedColor: AppColors.green,
                                      labelStyle: TextStyle(
                                        color: _sportFilter == sport
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      onSelected: (_) =>
                                          setState(() => _sportFilter = sport),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.scoreboard_outlined,
                      title: 'No matches match this filter',
                      description:
                          'Select a different sport or match status filter.',
                      action: OutlinedButton(
                        onPressed: () => setState(() {
                          _sportFilter = null;
                          _statusFilter = null;
                        }),
                        child: const Text('Show All Matches'),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final twoCols = constraints.maxWidth >= 900;
                        if (!twoCols) {
                          return Column(
                            children: filtered
                                .map((m) => Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: _MatchCard(
                                        match: m,
                                        onUpdate: isManager
                                            ? () => _openUpdateResultDialog(m)
                                            : null,
                                      ),
                                    ))
                                .toList(),
                          );
                        }
                        final rows = <Widget>[];
                        for (var i = 0; i < filtered.length; i += 2) {
                          final a = filtered[i];
                          final b =
                              i + 1 < filtered.length ? filtered[i + 1] : null;
                          rows.add(
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _MatchCard(
                                      match: a,
                                      onUpdate: isManager
                                          ? () => _openUpdateResultDialog(a)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: b != null
                                        ? _MatchCard(
                                            match: b,
                                            onUpdate: isManager
                                                ? () =>
                                                    _openUpdateResultDialog(b)
                                                : null,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return Column(children: rows);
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

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, required this.onUpdate});

  final MatchItem match;
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == MatchStatus.live;
    final isDone = match.status == MatchStatus.completed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                SportBadge(sport: match.sport, compact: true),
                StatusBadge(
                  label: isLive ? 'LIVE' : match.status.label,
                  foreground: isLive
                      ? AppColors.danger
                      : isDone
                          ? AppColors.green
                          : AppColors.navy,
                  background: isLive
                      ? AppColors.dangerSoft
                      : isDone
                          ? AppColors.greenSoft
                          : AppColors.surfaceMuted,
                ),
                Text(
                  match.roundName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _TeamScoreRow(
              name: match.teamAName,
              score: match.scoreA,
              isWinner: match.winnerName == match.teamAName,
            ),
            const SizedBox(height: 8),
            _TeamScoreRow(
              name: match.teamBName,
              score: match.scoreB,
              isWinner: match.winnerName == match.teamBName,
            ),
            const SizedBox(height: 12),
            if (match.resultSummary != null && match.resultSummary!.isNotEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        size: 16, color: AppColors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        match.resultSummary!,
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${Formatters.dateTime(match.scheduledAt)} • ${match.venue}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (onUpdate != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: onUpdate,
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Update Result'),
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

class _TeamScoreRow extends StatelessWidget {
  const _TeamScoreRow({
    required this.name,
    required this.score,
    required this.isWinner,
  });

  final String name;
  final String score;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isWinner ? AppColors.offWhite : AppColors.surfaceMuted.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isWinner ? AppColors.green : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          if (isWinner) ...[
            const Icon(Icons.check_circle_rounded,
                size: 17, color: AppColors.green),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isWinner ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              score,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: isWinner ? AppColors.green : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
