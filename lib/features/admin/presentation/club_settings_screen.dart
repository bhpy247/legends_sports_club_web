import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/club_settings.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';

class ClubSettingsScreen extends ConsumerStatefulWidget {
  const ClubSettingsScreen({super.key});

  @override
  ConsumerState<ClubSettingsScreen> createState() => _ClubSettingsScreenState();
}

class _ClubSettingsScreenState extends ConsumerState<ClubSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clubNameCtrl = TextEditingController();
  final _seasonCtrl = TextEditingController();
  final _purseCtrl = TextEditingController();

  bool _allowGuests = true;
  bool _preventDuplicates = true;
  bool _enableWhatsApp = true;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _clubNameCtrl.dispose();
    _seasonCtrl.dispose();
    _purseCtrl.dispose();
    super.dispose();
  }

  void _sync(ClubSettings s) {
    if (_initialized) return;
    _initialized = true;
    _clubNameCtrl.text = s.clubName;
    _seasonCtrl.text = s.seasonLabel;
    _purseCtrl.text = s.defaultTeamPurse.toString();
    _allowGuests = s.allowGuestRegistrations;
    _preventDuplicates = s.preventDuplicateRegistrations;
    _enableWhatsApp = s.enableWhatsAppBroadcasts;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(clubSettingsProvider.notifier).updateSettings(
            ClubSettings(
              clubName: _clubNameCtrl.text.trim(),
              seasonLabel: _seasonCtrl.text.trim(),
              allowGuestRegistrations: _allowGuests,
              preventDuplicateRegistrations: _preventDuplicates,
              enableWhatsAppBroadcasts: _enableWhatsApp,
              defaultTeamPurse: int.parse(_purseCtrl.text.trim()),
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Club settings saved locally.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(clubSettingsProvider);

    return settingsAsync.when(
      loading: () => const LoadingStateView(message: 'Loading club settings...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(clubSettingsProvider),
      ),
      data: (settings) {
        _sync(settings);
        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Club Settings (Admin Only)',
                    subtitle:
                        'Configure portal rules, guest registration permissions, and season metadata.',
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _clubNameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Club Display Name',
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _seasonCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Active Season Label',
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Required'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: TextFormField(
                                    controller: _purseCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Default Auction Purse (₹)',
                                    ),
                                    validator: (v) {
                                      final n = int.tryParse(v ?? '');
                                      if (n == null || n < 10000) {
                                        return 'Enter >= 10000';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Allow External Guest Registrations'),
                              subtitle: const Text(
                                  'Non-members can submit public tournament registrations'),
                              value: _allowGuests,
                              activeThumbColor: AppColors.green,
                              onChanged: (v) =>
                                  setState(() => _allowGuests = v),
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Prevent Duplicate Registrations'),
                              subtitle: const Text(
                                  'Block repeated active entries for the same player ID and tournament'),
                              value: _preventDuplicates,
                              activeThumbColor: AppColors.green,
                              onChanged: (v) =>
                                  setState(() => _preventDuplicates = v),
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Enable WhatsApp Broadcast Formatter'),
                              subtitle: const Text(
                                  'Allow organizers to copy formatted notices for club groups'),
                              value: _enableWhatsApp,
                              activeThumbColor: AppColors.green,
                              onChanged: (v) =>
                                  setState(() => _enableWhatsApp = v),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: Text(
                                  _saving ? 'Saving...' : 'Save Club Settings'),
                            ),
                          ],
                        ),
                      ),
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
