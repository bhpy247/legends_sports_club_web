enum ParticipantType {
  member('Club Member'),
  guest('External Guest');

  const ParticipantType(this.label);
  final String label;

  static ParticipantType fromName(String value) {
    return ParticipantType.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => ParticipantType.member,
    );
  }
}

enum RegistrationStatus {
  confirmed('Confirmed'),
  waitlisted('Waitlisted'),
  cancelled('Cancelled');

  const RegistrationStatus(this.label);
  final String label;

  static RegistrationStatus fromName(String value) {
    return RegistrationStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => RegistrationStatus.confirmed,
    );
  }
}

enum PaymentStatus {
  paid('Paid'),
  pending('Pay at Desk'),
  waived('Club Covered');

  const PaymentStatus(this.label);
  final String label;

  static PaymentStatus fromName(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

class Registration {
  const Registration({
    required this.id,
    required this.tournamentId,
    required this.fullName,
    required this.mobileNumber,
    required this.participantType,
    required this.playingPreference,
    required this.notes,
    required this.registeredAt,
    required this.status,
    this.memberId,
    this.referenceCode = '',
    this.paymentStatus = PaymentStatus.pending,
    this.assignedTeamName,
  });

  final String id;
  final String tournamentId;
  final String fullName;
  final String mobileNumber;
  final ParticipantType participantType;
  final String? memberId;
  final String playingPreference;
  final String notes;
  final DateTime registeredAt;
  final RegistrationStatus status;
  final String referenceCode;
  final PaymentStatus paymentStatus;
  final String? assignedTeamName;

  String get effectiveReference =>
      referenceCode.isNotEmpty ? referenceCode : id.toUpperCase();

  Registration copyWith({
    String? id,
    String? tournamentId,
    String? fullName,
    String? mobileNumber,
    ParticipantType? participantType,
    String? memberId,
    bool clearMemberId = false,
    String? playingPreference,
    String? notes,
    DateTime? registeredAt,
    RegistrationStatus? status,
    String? referenceCode,
    PaymentStatus? paymentStatus,
    String? assignedTeamName,
    bool clearAssignedTeam = false,
  }) {
    return Registration(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      participantType: participantType ?? this.participantType,
      memberId: clearMemberId ? null : (memberId ?? this.memberId),
      playingPreference: playingPreference ?? this.playingPreference,
      notes: notes ?? this.notes,
      registeredAt: registeredAt ?? this.registeredAt,
      status: status ?? this.status,
      referenceCode: referenceCode ?? this.referenceCode,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      assignedTeamName: clearAssignedTeam
          ? null
          : (assignedTeamName ?? this.assignedTeamName),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tournamentId': tournamentId,
        'fullName': fullName,
        'mobileNumber': mobileNumber,
        'participantType': participantType.name,
        'memberId': memberId,
        'playingPreference': playingPreference,
        'notes': notes,
        'registeredAt': registeredAt.toIso8601String(),
        'status': status.name,
        'referenceCode': referenceCode,
        'paymentStatus': paymentStatus.name,
        'assignedTeamName': assignedTeamName,
      };

  factory Registration.fromJson(Map<String, dynamic> json) => Registration(
        id: json['id'] as String,
        tournamentId: json['tournamentId'] as String,
        fullName: json['fullName'] as String,
        mobileNumber: json['mobileNumber'] as String,
        participantType:
            ParticipantType.fromName(json['participantType'] as String),
        memberId: json['memberId'] as String?,
        playingPreference: json['playingPreference'] as String,
        notes: (json['notes'] as String?) ?? '',
        registeredAt: DateTime.parse(json['registeredAt'] as String),
        status: RegistrationStatus.fromName(json['status'] as String),
        referenceCode: (json['referenceCode'] as String?) ?? '',
        paymentStatus: json['paymentStatus'] != null
            ? PaymentStatus.fromName(json['paymentStatus'] as String)
            : PaymentStatus.pending,
        assignedTeamName: json['assignedTeamName'] as String?,
      );
}
