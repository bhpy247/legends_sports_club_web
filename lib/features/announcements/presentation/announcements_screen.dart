import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/announcement.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class AnnouncementsScreen extends ConsumerStatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  ConsumerState<AnnouncementsScreen> createState() =>
      _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends ConsumerState<AnnouncementsScreen> {
  AnnouncementCategory? _categoryFilter;

  Future<void> _openCreateDialog() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final authorCtrl = TextEditingController(text: 'Club Secretary');
    var category = AnnouncementCategory.tournament;
    SportType? sport;
    var publishNow = true;
    var pinned = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Club Announcement'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Announcement Headline',
                        hintText: 'e.g., Sunday Finals Schedule & Parking Info',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Headline is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<AnnouncementCategory>(
                            initialValue: category,
                            decoration:
                                const InputDecoration(labelText: 'Category'),
                            items: AnnouncementCategory.values
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c.label),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setDialogState(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<SportType?>(
                            initialValue: sport,
                            decoration: const InputDecoration(
                                labelText: 'Sport Tag (Optional)'),
                            items: [
                              const DropdownMenuItem<SportType?>(
                                value: null,
                                child: Text('All Club Sports'),
                              ),
                              ...SportType.values.map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.label),
                                  )),
                            ],
                            onChanged: (v) => setDialogState(() => sport = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: bodyCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message Body',
                        hintText:
                            'Write details for club members and tournament players...',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Message body is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: authorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Posted By',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Publish Immediately'),
                      value: publishNow,
                      activeThumbColor: AppColors.green,
                      onChanged: (v) => setDialogState(() => publishNow = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to Top'),
                      value: pinned,
                      activeThumbColor: AppColors.amberDark,
                      onChanged: (v) => setDialogState(() => pinned = v),
                    ),
                  ],
                ),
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
                if (!formKey.currentState!.validate()) return;
                final announcement = Announcement(
                  id: 'ann_${DateTime.now().microsecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  body: bodyCtrl.text.trim(),
                  category: category,
                  sport: sport,
                  isPublished: publishNow,
                  isPinned: pinned,
                  createdAt: DateTime.now(),
                  authorName: authorCtrl.text.trim().isEmpty
                      ? 'Club Admin'
                      : authorCtrl.text.trim(),
                );
                await ref
                    .read(announcementsProvider.notifier)
                    .createAnnouncement(announcement);
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Announcement saved to club feed.'),
                    ),
                  );
                }
              },
              child: const Text('Save Announcement'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openWhatsAppPreview(Announcement item) async {
    final text = item.toWhatsAppText();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.share_rounded, color: AppColors.green),
            SizedBox(width: 10),
            Text('WhatsApp Share Preview'),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ready-to-paste message for the Legends Sports Club WhatsApp broadcast group:',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.green.withValues(alpha: 0.35)),
                ),
                child: SelectableText(
                  text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('WhatsApp broadcast message copied to clipboard!'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Copy for WhatsApp'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return announcementsAsync.when(
      loading: () => const LoadingStateView(message: 'Loading announcements...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(announcementsProvider),
      ),
      data: (items) {
        final isManager =
            ref.watch(authStateProvider).role?.isOrganizerOrAdmin ?? false;
        final visibleItems =
            isManager ? items : items.where((a) => a.isPublished).toList();
        final filtered = visibleItems
            .where((a) => _categoryFilter == null || a.category == _categoryFilter)
            .toList()
          ..sort((a, b) {
            if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
            return b.createdAt.compareTo(a.createdAt);
          });

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Club Announcements',
                    subtitle: isManager
                        ? 'Publish club notices, tournament updates, and generate formatted WhatsApp group broadcasts.'
                        : 'Latest published club notices and tournament updates.',
                    trailing: isManager
                        ? FilledButton.icon(
                            onPressed: _openCreateDialog,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('New Announcement'),
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text('All (${visibleItems.length})'),
                        selected: _categoryFilter == null,
                        selectedColor: AppColors.navy,
                        labelStyle: TextStyle(
                          color: _categoryFilter == null
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _categoryFilter = null),
                      ),
                      for (final cat in AnnouncementCategory.values)
                        ChoiceChip(
                          label: Text(cat.label),
                          selected: _categoryFilter == cat,
                          selectedColor: AppColors.navy,
                          labelStyle: TextStyle(
                            color: _categoryFilter == cat
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _categoryFilter = cat),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.campaign_outlined,
                      title: 'No announcements in this category',
                      description:
                          'Create a new club notice or switch category filters.',
                      action: isManager
                          ? FilledButton(
                              onPressed: _openCreateDialog,
                              child: const Text('Create Announcement'),
                            )
                          : null,
                    )
                  else
                    Column(
                      children: filtered.map((a) {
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
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (a.isPinned)
                                        const StatusBadge(
                                          label: 'Pinned',
                                          foreground: AppColors.amberDark,
                                          background: AppColors.amberSoft,
                                          showDot: false,
                                        ),
                                      StatusBadge(
                                        label: a.category.label,
                                        foreground: AppColors.navy,
                                        background: AppColors.surfaceMuted,
                                        showDot: false,
                                      ),
                                      if (a.sport != null)
                                        SportBadge(
                                            sport: a.sport!, compact: true),
                                      StatusBadge(
                                        label: a.isPublished
                                            ? 'Published'
                                            : 'Draft',
                                        foreground: a.isPublished
                                            ? AppColors.green
                                            : AppColors.textMuted,
                                        background: a.isPublished
                                            ? AppColors.greenSoft
                                            : AppColors.surfaceMuted,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    a.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 18,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    a.body,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(height: 1.45),
                                  ),
                                  const SizedBox(height: 14),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'By ${a.authorName} • ${Formatters.relativeTime(a.createdAt)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      if (isManager)
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            OutlinedButton(
                                              onPressed: () => ref
                                                  .read(announcementsProvider
                                                      .notifier)
                                                  .togglePublished(a.id),
                                              child: Text(a.isPublished
                                                  ? 'Unpublish'
                                                  : 'Publish'),
                                            ),
                                            FilledButton.icon(
                                              onPressed: () =>
                                                  _openWhatsAppPreview(a),
                                              icon: const Icon(
                                                  Icons.share_rounded,
                                                  size: 17),
                                              label:
                                                  const Text('WhatsApp Share'),
                                            ),
                                          ],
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
      },
    );
  }
}
