import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class PlayerProfileScreen extends ConsumerStatefulWidget {
  const PlayerProfileScreen({super.key});

  @override
  ConsumerState<PlayerProfileScreen> createState() =>
      _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends ConsumerState<PlayerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  String? _loadedMemberId;
  String? _playingPreference;
  String _avatarPreset = 'navy';
  bool _saving = false;
  String? _saveMessage;
  String? _errorMessage;

  static const _avatarOptions = [
    (id: 'navy', label: 'Club Navy', color: AppColors.navy),
    (id: 'green', label: 'Sports Green', color: AppColors.green),
    (id: 'amber', label: 'Amber Gold', color: AppColors.amberDark),
    (id: 'info', label: 'Royal Blue', color: AppColors.info),
    (id: 'purple', label: 'Violet', color: AppColors.purple),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _syncFromMember(Member member) {
    if (_loadedMemberId == member.id) return;
    _loadedMemberId = member.id;
    _nameCtrl.text = member.fullName;
    _emailCtrl.text = member.email;
    _phoneCtrl.text = member.phone;
    _playingPreference = member.effectivePlayingPreference;
    _avatarPreset = member.avatarPreset;
  }

  Color _colorForPreset(String preset) {
    return _avatarOptions
        .firstWhere(
          (o) => o.id == preset,
          orElse: () => _avatarOptions.first,
        )
        .color;
  }

  Future<void> _saveProfile(Member member) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveMessage = null;
      _errorMessage = null;
    });

    try {
      final updated = await ref.read(membersProvider.notifier).updateProfile(
            memberId: member.id,
            fullName: _nameCtrl.text,
            email: _emailCtrl.text,
            phone: _phoneCtrl.text,
            playingPreference:
                _playingPreference ?? member.effectivePlayingPreference,
            avatarPreset: _avatarPreset,
          );
      if (mounted) {
        setState(() {
          _saveMessage =
              'Profile updated for ${updated.fullName}. Changes saved locally in Demo Mode.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Player profile updated.')),
        );
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _errorMessage = err.toString().replaceFirst('Bad state: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider);
    final playerMember = ref.watch(currentPlayerMemberProvider);
    final myRegs = ref.watch(currentPlayerRegistrationsProvider);
    final tournaments = ref.watch(tournamentsProvider).value ?? const [];
    final tournamentById = {for (final t in tournaments) t.id: t};

    if (membersAsync.isLoading) {
      return const LoadingStateView(message: 'Loading player profile...');
    }

    if (playerMember == null) {
      return Padding(
        padding: Responsive.pagePadding(context),
        child: EmptyStateView(
          icon: Icons.person_off_outlined,
          title: 'No member profile linked',
          description:
              'Your demo user account is not currently linked to a club member record. Ask a Club Admin to link your profile in User Management.',
          action: FilledButton(
            onPressed: () => context.go('/player/home'),
            child: const Text('Back to Player Home'),
          ),
        ),
      );
    }

    _syncFromMember(playerMember);

    final prefs = playerMember.primarySport.defaultPreferences;
    final currentPref =
        prefs.contains(_playingPreference) ? _playingPreference : prefs.first;
    final isDesktop = Responsive.isDesktop(context);

    final summaryCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: _colorForPreset(_avatarPreset),
                  child: Text(
                    playerMember.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playerMember.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusBadge(
                            label: playerMember.memberCode,
                            foreground: AppColors.navy,
                            background: AppColors.surfaceMuted,
                            showDot: false,
                          ),
                          StatusBadge(
                            label: playerMember.isGuestProfile
                                ? 'Guest'
                                : 'Club Member',
                            foreground: AppColors.green,
                            background: AppColors.greenSoft,
                            showDot: false,
                          ),
                          StatusBadge(
                            label: playerMember.membershipTier.label,
                            foreground: AppColors.info,
                            background: AppColors.infoSoft,
                            showDot: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 14),
            const Text(
              'Club Record (Admin Managed)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: [
                _ReadOnlyField('Member ID', playerMember.memberCode),
                _ReadOnlyField('Role', 'Player'),
                _ReadOnlyField(
                    'Membership Tier', playerMember.membershipTier.label),
                _ReadOnlyField('Skill Level', playerMember.skillLevel.label),
                _ReadOnlyField('Member Since',
                    Formatters.shortDate(playerMember.joinedDate)),
                _ReadOnlyField('Area', playerMember.area),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Primary & Secondary Sports',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SportBadge(sport: playerMember.primarySport),
                ...playerMember.secondarySports
                    .map((s) => SportBadge(sport: s, compact: true)),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 14),
            Text(
              'Participation History (${myRegs.length + playerMember.pastTournaments.length})',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            for (final reg in myRegs)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.emoji_events_rounded,
                    size: 18, color: AppColors.green),
                title: Text(
                  tournamentById[reg.tournamentId]?.title ?? '2026 Tournament',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${reg.playingPreference} • ${reg.status.label}',
                ),
              ),
            for (final past in playerMember.pastTournaments)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded,
                    size: 18, color: AppColors.textMuted),
                title: Text(past),
                subtitle: const Text('Previous Club Season'),
              ),
          ],
        ),
      ),
    );

    final editCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Player Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Update your contact details, playing preference, and avatar style. Role and membership tier are read-only.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),

              if (_saveMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.green, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _saveMessage!,
                          style: const TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),

              const Text(
                'Avatar Placeholder Style',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _avatarOptions.map((opt) {
                  final selected = _avatarPreset == opt.id;
                  return ChoiceChip(
                    avatar: CircleAvatar(
                      radius: 8,
                      backgroundColor: opt.color,
                    ),
                    label: Text(opt.label),
                    selected: selected,
                    selectedColor: AppColors.navy,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _avatarPreset = opt.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => v == null || v.trim().length < 2
                    ? 'Enter your full name'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  final val = (v ?? '').trim();
                  if (!val.contains('@') || !val.contains('.')) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number *',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 10) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: currentPref,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText:
                      'Playing Preference (${playerMember.primarySport.label})',
                  prefixIcon: const Icon(Icons.sports_handball_outlined),
                ),
                items: prefs
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _playingPreference = v),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _saveProfile(playerMember),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(_saving ? 'Saving Profile...' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'My Player Profile',
                subtitle:
                    'Linked directly to your Legends Sports Club member record.',
              ),
              const SizedBox(height: 16),
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: summaryCard),
                    const SizedBox(width: 22),
                    Expanded(flex: 6, child: editCard),
                  ],
                )
              else
                Column(
                  children: [
                    summaryCard,
                    const SizedBox(height: 18),
                    editCard,
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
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
