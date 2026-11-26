import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/demo_mode_banner.dart';
import 'package:legends_sports_club/shared/widgets/sport_badge.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';

class PublicRegistrationScreen extends ConsumerStatefulWidget {
  const PublicRegistrationScreen({super.key, this.initialTournamentId});

  final String? initialTournamentId;

  @override
  ConsumerState<PublicRegistrationScreen> createState() =>
      _PublicRegistrationScreenState();
}

class _PublicRegistrationScreenState
    extends ConsumerState<PublicRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedTournamentId;
  ParticipantType _participantType = ParticipantType.member;
  Member? _selectedMember;
  String? _playingPreference;
  String? _prefilledForMemberId;
  bool _submitting = false;
  Registration? _confirmedRegistration;
  Tournament? _confirmedTournament;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncLoggedInPlayer(Member? loggedInMember) {
    if (loggedInMember == null) {
      _prefilledForMemberId = null;
      return;
    }
    if (_prefilledForMemberId != loggedInMember.id) {
      _prefilledForMemberId = loggedInMember.id;
      _participantType = ParticipantType.member;
      _selectedMember = loggedInMember;
      _nameCtrl.text = loggedInMember.fullName;
      _phoneCtrl.text = loggedInMember.phone;
    }
  }

  void _syncDefaults(List<Tournament> openTournaments) {
    if (openTournaments.isEmpty) return;

    final hasSelected =
        openTournaments.any((t) => t.id == _selectedTournamentId);
    if (!hasSelected) {
      final preferred = widget.initialTournamentId;
      if (preferred != null &&
          openTournaments.any((t) => t.id == preferred)) {
        _selectedTournamentId = preferred;
      } else {
        _selectedTournamentId = openTournaments.first.id;
      }
      final t = openTournaments.firstWhere((e) => e.id == _selectedTournamentId);
      _playingPreference = t.sport.defaultPreferences.first;
    }
  }

  Future<void> _submit(Tournament tournament, Member? loggedInPlayer) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final isLoggedInPlayer = loggedInPlayer != null;
      final registration = Registration(
        id: 'reg_${DateTime.now().microsecondsSinceEpoch}',
        tournamentId: tournament.id,
        fullName: _nameCtrl.text.trim(),
        mobileNumber: _phoneCtrl.text.trim(),
        participantType: isLoggedInPlayer
            ? ParticipantType.member
            : _participantType,
        memberId: isLoggedInPlayer
            ? loggedInPlayer.id
            : (_participantType == ParticipantType.member
                ? _selectedMember?.id
                : null),
        playingPreference:
            _playingPreference ?? tournament.sport.defaultPreferences.first,
        notes: _notesCtrl.text.trim(),
        registeredAt: DateTime.now(),
        status: RegistrationStatus.confirmed,
      );

      final saved = await ref
          .read(registrationsProvider.notifier)
          .submitRegistration(registration);

      if (mounted) {
        setState(() {
          _confirmedRegistration = saved;
          _confirmedTournament = tournament;
        });
      }
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.danger,
            content: Text(err.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _resetForm(Tournament? currentTournament) {
    setState(() {
      _confirmedRegistration = null;
      _confirmedTournament = null;
      _selectedMember = null;
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _notesCtrl.clear();
      if (currentTournament != null) {
        _playingPreference = currentTournament.sport.defaultPreferences.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    final membersAsync = ref.watch(membersProvider);
    final regCounts = ref.watch(tournamentRegistrationCountsProvider);
    final auth = ref.watch(authStateProvider);
    final loggedInPlayer = auth.role == UserRole.player
        ? ref.watch(currentPlayerMemberProvider)
        : null;
    final myRegs = ref.watch(currentPlayerRegistrationsProvider);
    final settings = ref.watch(clubSettingsProvider).value;
    final allowGuests = settings?.allowGuestRegistrations ?? true;

    if (tournamentsAsync.isLoading || membersAsync.isLoading) {
      return const LoadingStateView(message: 'Loading open tournaments...');
    }

    final tournaments = tournamentsAsync.value ?? const [];
    final openTournaments = tournaments
        .where((t) => t.isPublished && t.registrationOpen)
        .toList();
    final members = membersAsync.value ?? const [];

    _syncDefaults(openTournaments);
    _syncLoggedInPlayer(loggedInPlayer);

    final selectedTournament = openTournaments.isEmpty
        ? null
        : openTournaments.firstWhere(
            (t) => t.id == _selectedTournamentId,
            orElse: () => openTournaments.first,
          );

    if (_confirmedRegistration != null && _confirmedTournament != null) {
      final reg = _confirmedRegistration!;
      final trn = _confirmedTournament!;
      final updatedCount = regCounts[trn.id] ?? 0;

      return SingleChildScrollView(
        padding: Responsive.pagePadding(context),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.greenSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.green,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const DemoModeBadge(compact: true),
                    const SizedBox(height: 12),
                    Text(
                      'Registration Confirmed!',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Saved locally in demo repository. Tournament participant count updated to $updatedCount / ${trn.maxParticipants}.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow('Tournament', trn.title),
                          _SummaryRow('Participant', reg.fullName),
                          _SummaryRow('Mobile', reg.mobileNumber),
                          _SummaryRow(
                              'Category', reg.participantType.label),
                          _SummaryRow('Playing Preference',
                              reg.playingPreference),
                          _SummaryRow('Entry Fee (Pay at Desk)',
                              Formatters.currency(trn.entryFee)),
                          if (reg.notes.isNotEmpty)
                            _SummaryRow('Notes', reg.notes),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _resetForm(selectedTournament),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Register Another'),
                        ),
                        if (loggedInPlayer != null)
                          OutlinedButton.icon(
                            onPressed: () => context.go('/player/tournaments'),
                            icon: const Icon(Icons.emoji_events_outlined,
                                size: 18),
                            label: const Text('View My Tournaments'),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.go('/tournaments/${trn.id}'),
                            icon: const Icon(Icons.people_outline_rounded,
                                size: 18),
                            label: const Text('View Tournament Roster'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (selectedTournament == null) {
      return Padding(
        padding: Responsive.pagePadding(context),
        child: EmptyStateView(
          icon: Icons.event_busy_rounded,
          title: 'No open tournaments right now',
          description:
              'Enable registration on any tournament from Tournament Management to test public signups.',
          action: FilledButton(
            onPressed: () => context.go('/tournaments'),
            child: const Text('Go to Tournaments'),
          ),
        ),
      );
    }

    final currentCount = regCounts[selectedTournament.id] ?? 0;
    final preferences = selectedTournament.sport.defaultPreferences;
    final effectivePref = preferences.contains(_playingPreference)
        ? _playingPreference
        : preferences.first;

    final alreadyRegistered = loggedInPlayer != null &&
        myRegs.any((r) =>
            r.tournamentId == selectedTournament.id &&
            r.status != RegistrationStatus.cancelled);

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/tournaments'),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to Tournaments'),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(
                      Responsive.isMobile(context) ? 18 : 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tournament Registration',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select a tournament, enter your details, and confirm — no login required.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 22),

                        const Text(
                          '1. Select Tournament',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedTournament.id,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Tournament',
                          ),
                          items: openTournaments.map((t) {
                            final count = regCounts[t.id] ?? 0;
                            return DropdownMenuItem(
                              value: t.id,
                              child: Text(
                                '${t.title} ($count/${t.maxParticipants})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            final t =
                                openTournaments.firstWhere((e) => e.id == v);
                            setState(() {
                              _selectedTournamentId = v;
                              _playingPreference =
                                  t.sport.defaultPreferences.first;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.offWhite,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SportBadge(
                                  sport: selectedTournament.sport,
                                  compact: true),
                              Text(
                                '${Formatters.dateRange(selectedTournament.startDate, selectedTournament.endDate)} • ${selectedTournament.venue} • Entry ${Formatters.currency(selectedTournament.entryFee)} • ${selectedTournament.maxParticipants - currentCount} spots left',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        const Text(
                          '2. Enter Your Details',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 10),

                        if (loggedInPlayer != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.infoSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user_outlined,
                                    size: 18, color: AppColors.info),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Signed in as ${loggedInPlayer.fullName} (${loggedInPlayer.memberCode}).',
                                    style: const TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (alreadyRegistered) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.amberSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded,
                                      size: 18, color: AppColors.amberDark),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'You are already registered for this tournament.',
                                      style: TextStyle(
                                        color: AppColors.amberDark,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        context.go('/player/tournaments'),
                                    child: const Text('My Tournaments'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        ] else ...[
                          SegmentedButton<ParticipantType>(
                            segments: [
                              const ButtonSegment(
                                value: ParticipantType.member,
                                icon: Icon(Icons.badge_outlined, size: 18),
                                label: Text('Club Member'),
                              ),
                              ButtonSegment(
                                value: ParticipantType.guest,
                                enabled: allowGuests,
                                icon: const Icon(
                                    Icons.person_add_alt_1_outlined,
                                    size: 18),
                                label: const Text('External Guest'),
                              ),
                            ],
                            selected: {_participantType},
                            onSelectionChanged: (set) {
                              setState(() {
                                _participantType = set.first;
                                if (_participantType ==
                                    ParticipantType.guest) {
                                  _selectedMember = null;
                                }
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          if (_participantType == ParticipantType.member) ...[
                            DropdownButtonFormField<Member?>(
                              initialValue: _selectedMember,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Quick-Fill Club Member (Optional)',
                              ),
                              items: [
                                const DropdownMenuItem<Member?>(
                                  value: null,
                                  child: Text('Enter details manually'),
                                ),
                                ...members.take(40).map(
                                      (m) => DropdownMenuItem<Member?>(
                                        value: m,
                                        child: Text(
                                          '${m.fullName} (${m.memberCode})',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                              ],
                              onChanged: (m) {
                                setState(() {
                                  _selectedMember = m;
                                  if (m != null) {
                                    _nameCtrl.text = m.fullName;
                                    _phoneCtrl.text = m.phone;
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 14),
                          ],
                        ],

                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            hintText: 'e.g., Siddharth Kulkarni',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => v == null || v.trim().length < 2
                              ? 'Please enter full name'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Mobile Number *',
                            hintText: 'e.g., +91 98450 12345',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) {
                            final digits =
                                (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (digits.length < 10) {
                              return 'Enter a valid 10-digit mobile number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          initialValue: effectivePref,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Playing Preference *',
                            prefixIcon: Icon(Icons.sports_handball_outlined),
                          ),
                          items: preferences
                              .map((p) =>
                                  DropdownMenuItem(value: p, child: Text(p)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _playingPreference = v),
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Optional Notes',
                            hintText: 'Availability or preferred partner...',
                          ),
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          '3. Confirm',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton.icon(
                            onPressed: (_submitting || alreadyRegistered)
                                ? null
                                : () =>
                                    _submit(selectedTournament, loggedInPlayer),
                            icon:
                                const Icon(Icons.check_circle_outline_rounded),
                            label: Text(
                              alreadyRegistered
                                  ? 'Already Registered'
                                  : _submitting
                                      ? 'Submitting...'
                                      : 'Confirm Registration',
                            ),
                          ),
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
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
