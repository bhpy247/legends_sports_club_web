import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';

Future<void> showTournamentFormDialog(
  BuildContext context, {
  Tournament? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => TournamentFormDialog(existing: existing),
  );
}

class TournamentFormDialog extends ConsumerStatefulWidget {
  const TournamentFormDialog({super.key, this.existing});

  final Tournament? existing;

  @override
  ConsumerState<TournamentFormDialog> createState() =>
      _TournamentFormDialogState();
}

class _TournamentFormDialogState extends ConsumerState<TournamentFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _venueCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _formatCtrl;
  late final TextEditingController _prizeCtrl;
  late final TextEditingController _maxParticipantsCtrl;
  late final TextEditingController _entryFeeCtrl;

  late SportType _sport;
  late TournamentStatus _status;
  late DateTime _startDate;
  late DateTime _endDate;
  late DateTime _deadline;
  late bool _isPublished;
  late bool _registrationOpen;
  late bool _hasAuction;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _venueCtrl = TextEditingController(
      text: e?.venue ?? 'Legends Main Turf Ground',
    );
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _formatCtrl = TextEditingController(
      text: e?.format ?? 'League + Knockout Playoffs',
    );
    _prizeCtrl = TextEditingController(
      text: e?.prizePool ?? '₹25,000 + Trophy',
    );
    _maxParticipantsCtrl = TextEditingController(
      text: (e?.maxParticipants ?? 48).toString(),
    );
    _entryFeeCtrl = TextEditingController(
      text: (e?.entryFee ?? 500).toString(),
    );

    _sport = e?.sport ?? SportType.groundCricket;
    _status = e?.status ?? TournamentStatus.registrationOpen;
    _startDate = e?.startDate ?? DateTime.now().add(const Duration(days: 14));
    _endDate = e?.endDate ?? DateTime.now().add(const Duration(days: 16));
    _deadline =
        e?.registrationDeadline ?? DateTime.now().add(const Duration(days: 10));
    _isPublished = e?.isPublished ?? true;
    _registrationOpen = e?.registrationOpen ?? true;
    _hasAuction = e?.hasAuction ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _venueCtrl.dispose();
    _descCtrl.dispose();
    _formatCtrl.dispose();
    _prizeCtrl.dispose();
    _maxParticipantsCtrl.dispose();
    _entryFeeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be on or after start date.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final isEdit = widget.existing != null;
      final model = Tournament(
        id: widget.existing?.id ??
            'trn_${DateTime.now().microsecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        sport: _sport,
        description: _descCtrl.text.trim(),
        venue: _venueCtrl.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        registrationDeadline: _deadline,
        status: _status,
        isPublished: _isPublished,
        registrationOpen: _registrationOpen,
        maxParticipants: int.parse(_maxParticipantsCtrl.text.trim()),
        entryFee: int.parse(_entryFeeCtrl.text.trim()),
        format: _formatCtrl.text.trim(),
        prizePool: _prizeCtrl.text.trim(),
        hasAuction: _hasAuction,
      );

      final notifier = ref.read(tournamentsProvider.notifier);
      if (isEdit) {
        await notifier.updateTournament(model);
      } else {
        await notifier.createTournament(model);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEdit
                  ? 'Updated "${model.title}".'
                  : 'Created "${model.title}".',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Tournament' : 'Create New Tournament'),
      content: SizedBox(
        width: 580,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tournament Title',
                    hintText: 'e.g., Legends Monsoon Box Cricket Cup 2026',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<SportType>(
                        initialValue: _sport,
                        decoration: const InputDecoration(labelText: 'Sport'),
                        items: SportType.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _sport = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<TournamentStatus>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: TournamentStatus.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _venueCtrl,
                  decoration: const InputDecoration(labelText: 'Venue'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Venue is required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _formatCtrl,
                        decoration: const InputDecoration(labelText: 'Format'),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Format is required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _prizeCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Prize Pool'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _maxParticipantsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max Participants',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 4) return 'Enter >= 4';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _entryFeeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Entry Fee (₹)',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 0) return 'Enter >= 0';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DateButtonField(
                        label: 'Start Date',
                        date: _startDate,
                        onTap: () => _pickDate(
                          current: _startDate,
                          onPicked: (d) => setState(() => _startDate = d),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DateButtonField(
                        label: 'End Date',
                        date: _endDate,
                        onTap: () => _pickDate(
                          current: _endDate,
                          onPicked: (d) => setState(() => _endDate = d),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DateButtonField(
                        label: 'Reg. Cutoff',
                        date: _deadline,
                        onTap: () => _pickDate(
                          current: _deadline,
                          onPicked: (d) => setState(() => _deadline = d),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Rules, eligibility, shuttle/ball details...',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Description is required'
                      : null,
                ),
                const SizedBox(height: 10),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Published to Club Portal'),
                  subtitle: const Text('Visible to members and guests'),
                  value: _isPublished,
                  activeThumbColor: AppColors.green,
                  onChanged: (v) => setState(() => _isPublished = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Registration Open'),
                  subtitle: const Text('Allow public tournament entries'),
                  value: _registrationOpen,
                  activeThumbColor: AppColors.green,
                  onChanged: (v) => setState(() => _registrationOpen = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Includes Player Auction'),
                  subtitle: const Text('Link franchise auction & squad roster'),
                  value: _hasAuction,
                  activeThumbColor: AppColors.green,
                  onChanged: (v) => setState(() => _hasAuction = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving
              ? 'Saving...'
              : (isEdit ? 'Save Changes' : 'Create Tournament')),
        ),
      ],
    );
  }
}

class _DateButtonField extends StatelessWidget {
  const _DateButtonField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = '${date.day}/${date.month}/${date.year}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const Icon(Icons.calendar_today_rounded, size: 15),
          ],
        ),
      ),
    );
  }
}
