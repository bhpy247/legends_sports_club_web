import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/data/models/activity_item.dart';
import 'package:legends_sports_club/data/models/announcement.dart';
import 'package:legends_sports_club/data/models/auction_log.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/models/auction_team.dart';
import 'package:legends_sports_club/data/models/club_settings.dart';
import 'package:legends_sports_club/data/models/demo_user.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:legends_sports_club/data/models/user_role.dart';

/// Deterministic seed data generator for the Legends Sports Club interactive demo.
class SeedData {
  const SeedData._();

  static final DateTime _anchorNow = DateTime(2026, 11, 25, 18, 0);

  static List<Member> buildMembers() {
    const featuredClubNames = [
      'Rohan Patel',
      'Aman Sinha',
      'Deepak Yadav',
      'Himanshu Rai',
      'Ravi Chauhan',
      'Rahul Kadam',
      'Shivam',
      'Akash',
      'Amit Patel',
      'Cheena',
      'Chinmay Mehta',
      'Appi',
      'Dhritiman',
      'Ishan',
      'Jay',
      'Kartik',
    ];

    const firstNames = [
      'Aarav', 'Vivaan', 'Aditya', 'Rohan', 'Karthik',
      'Siddharth', 'Arjun', 'Pranav', 'Nikhil', 'Vikram',
      'Rahul', 'Deepak', 'Anirudh', 'Saurabh', 'Harsh',
      'Manish', 'Varun', 'Gaurav', 'Abhishek', 'Tarun',
      'Ananya', 'Diya', 'Kavya', 'Meera', 'Neha',
      'Pooja', 'Priya', 'Riya', 'Shreya', 'Sneha',
    ];

    const lastNames = [
      'Sharma', 'Verma', 'Nair', 'Kulkarni', 'Iyer',
      'Reddy', 'Patel', 'Mehta', 'Rao', 'Joshi',
      'Menon', 'Desai', 'Gupta', 'Bhat', 'Agarwal',
      'Kapoor', 'Malhotra', 'Choudhary', 'Sinha', 'Pillai',
    ];

    const areas = [
      'Indiranagar',
      'Koramangala',
      'Jayanagar',
      'HSR Layout',
      'Whitefield',
      'Malleshwaram',
      'JP Nagar',
      'Sadashivanagar',
    ];

    const ageGroups = ['18–25', '26–35', '36–45', '46+'];
    const pastEventsPool = [
      'Legends Monsoon Box Cricket 2025',
      'Legends Winter Badminton Open 2025',
      'Legends Founders Cricket Shield 2026',
      'Legends Spring Pickleball Slam 2026',
      'Legends Corporate TT Cup 2026',
      'Legends Floodlight Volleyball 2026',
    ];

    final members = <Member>[];
    for (var i = 0; i < 120; i++) {
      late final String fullName;
      late final String emailSlug;
      if (i < featuredClubNames.length) {
        fullName = featuredClubNames[i];
        emailSlug =
            '${fullName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.')}${i + 1}';
      } else {
        final j = i - featuredClubNames.length;
        final first = firstNames[j % firstNames.length];
        final last =
            lastNames[(j * 7 + j ~/ firstNames.length) % lastNames.length];
        fullName = '$first $last';
        emailSlug = '${first.toLowerCase()}.${last.toLowerCase()}${i + 1}';
      }

      final code = 'LSC-${(i + 1).toString().padLeft(3, '0')}';
      final primarySport = SportType.values[i % SportType.values.length];
      final secondarySport = SportType.values[(i + 2) % SportType.values.length];
      final thirdSport = SportType.values[(i + 4) % SportType.values.length];
      final tier = MembershipTier.values[i % MembershipTier.values.length];
      final skill = SkillLevel.values[(i + 1) % SkillLevel.values.length];
      final tournamentsPlayed = 1 + (i % 7);
      final matchesWon = (tournamentsPlayed * 2) + (i % 5);
      final isActive = i % 15 != 14; // 112 active, 8 inactive for realistic filtering
      final joinedDaysAgo = 60 + (i * 11) % 900;

      final historyCount = 1 + (i % 3);
      final history = List<String>.generate(
        historyCount,
        (j) => pastEventsPool[(i + j) % pastEventsPool.length],
      );

      members.add(
        Member(
          id: 'mem_${i + 1}',
          memberCode: code,
          fullName: fullName,
          phone: '+91 98450 ${(10001 + i).toString()}',
          email: '$emailSlug@example.in',
          ageGroup: ageGroups[i % ageGroups.length],
          membershipTier: tier,
          isActive: isActive,
          primarySport: primarySport,
          secondarySports: [secondarySport, thirdSport],
          skillLevel: skill,
          joinedDate: _anchorNow.subtract(Duration(days: joinedDaysAgo)),
          tournamentsPlayed: tournamentsPlayed,
          matchesWon: matchesWon,
          area: areas[i % areas.length],
          pastTournaments: history,
        ),
      );
    }
    return members;
  }

  static List<Tournament> buildTournaments() {
    return [
      Tournament(
        id: 'trn_ground_cricket_2026',
        title: 'Legends Ground Cricket Championship 2026',
        sport: SportType.groundCricket,
        description:
            'Flagship 20-over turf cricket league featuring 4 franchise teams formed through the official Legends Player Auction. Open to club members and invited external players.',
        venue: 'Legends Main Turf Ground, Sector 4',
        startDate: DateTime(2026, 12, 12),
        endDate: DateTime(2026, 12, 20),
        registrationDeadline: DateTime(2026, 12, 5),
        status: TournamentStatus.registrationOpen,
        isPublished: true,
        registrationOpen: true,
        maxParticipants: 64,
        entryFee: 1200,
        format: '4-Team Auction League + Final',
        prizePool: '₹75,000 + Championship Trophy',
        hasAuction: true,
      ),
      Tournament(
        id: 'trn_box_cricket_2026',
        title: 'Legends Box Cricket Cup 2026',
        sport: SportType.boxCricket,
        description:
            'High-energy floodlight 7-a-side box cricket carnival played across weekend evenings with music, dugout commentary, and knockout playoffs.',
        venue: 'Legends Floodlight Arena (Courts A & B)',
        startDate: DateTime(2026, 12, 27),
        endDate: DateTime(2026, 12, 29),
        registrationDeadline: DateTime(2026, 12, 21),
        status: TournamentStatus.upcoming,
        isPublished: true,
        registrationOpen: true,
        maxParticipants: 48,
        entryFee: 600,
        format: '6-Over Group Stage + Knockouts',
        prizePool: '₹30,000 + Medals',
      ),
      Tournament(
        id: 'trn_badminton_2026',
        title: 'Legends Badminton Open 2026',
        sport: SportType.badminton,
        description:
            'Indoor wooden-court championship covering Singles, Men\'s Doubles, Women\'s Doubles, and Mixed Doubles categories with Yonex feather shuttles.',
        venue: 'Legends Indoor Hall — Courts 1 to 4',
        startDate: DateTime(2026, 11, 28),
        endDate: DateTime(2026, 11, 30),
        registrationDeadline: DateTime(2026, 11, 26),
        status: TournamentStatus.ongoing,
        isPublished: true,
        registrationOpen: true,
        maxParticipants: 40,
        entryFee: 500,
        format: 'Best of 3 Sets (21 Points)',
        prizePool: '₹25,000 + Kit Vouchers',
      ),
      Tournament(
        id: 'trn_pickleball_2026',
        title: 'Legends Pickleball Championship 2026',
        sport: SportType.pickleball,
        description:
            'Fast-growing community racket event open to beginners and competitive doubles pairs across 4 dedicated outdoor acrylic courts.',
        venue: 'Legends Terrace Pickleball Courts',
        startDate: DateTime(2027, 1, 9),
        endDate: DateTime(2027, 1, 11),
        registrationDeadline: DateTime(2027, 1, 4),
        status: TournamentStatus.registrationOpen,
        isPublished: true,
        registrationOpen: true,
        maxParticipants: 36,
        entryFee: 450,
        format: 'Round Robin + Semis & Final',
        prizePool: '₹20,000 + Paddles & Trophy',
      ),
    ];
  }

  static List<Registration> buildRegistrations(List<Member> members) {
    const guestNames = [
      'Ritesh Deshmukh', 'Kunal Bansal', 'Shubham Tiwari', 'Nandini Krishnan',
      'Pankaj Saxena', 'Tanvi Gokhale', 'Sameer Kulkarni', 'Devika Shetty',
      'Mohit Chawla', 'Akash Hegde', 'Nidhi Kamath', 'Yashwanth Gowda',
      'Pallavi Chatterjee', 'Sandeep Varma',
    ];

    final tournaments = buildTournaments();
    // 52 registrations: 20 + 11 + 12 + 9 = 52
    const counts = [20, 11, 12, 9];
    const teamNames = [
      'Legends Strikers',
      'Emerald Titans',
      'Navy Mavericks',
      'Amber Royals',
    ];
    final registrations = <Registration>[];
    var idx = 0;

    for (var tIndex = 0; tIndex < tournaments.length; tIndex++) {
      final t = tournaments[tIndex];
      final prefs = t.sport.defaultPreferences;
      final targetCount = counts[tIndex];

      for (var j = 0; j < targetCount; j++) {
        // Reserve deterministic slots for the 5 demo player accounts (mem_1..mem_5)
        // so My Tournaments displays realistic upcoming, active, and cancelled entries
        // while keeping Pickleball open for mem_1 to test live registration.
        Member? pinnedMember;
        var status = RegistrationStatus.confirmed;
        var paymentStatus =
            j % 3 == 0 ? PaymentStatus.paid : PaymentStatus.pending;
        String? assignedTeam;

        if (tIndex == 0 && j < 5) {
          pinnedMember = members[j]; // mem_1..mem_5 in Ground Cricket (Upcoming)
          paymentStatus = PaymentStatus.paid;
          assignedTeam = teamNames[j % teamNames.length];
        } else if (tIndex == 1 && j == 0) {
          pinnedMember = members[0]; // mem_1 cancelled in Box Cricket (Cancelled)
          status = RegistrationStatus.cancelled;
          paymentStatus = PaymentStatus.waived;
        } else if (tIndex == 1 && j > 0 && j < 5) {
          pinnedMember = members[j]; // mem_2..mem_5 in Box Cricket
        } else if (tIndex == 2 && j < 4) {
          pinnedMember = members[j]; // mem_1..mem_4 in Badminton (Active)
        } else if (tIndex == 3 && j == 0) {
          pinnedMember = members[4]; // mem_5 in Pickleball
        }

        final isGuest = pinnedMember == null && j % 4 == 3;
        final member = pinnedMember ??
            members[5 + ((idx * 3) % (members.length - 5))];
        final fullName = isGuest
            ? guestNames[idx % guestNames.length]
            : member.fullName;
        final phone = isGuest
            ? '+91 99001 ${(20010 + idx).toString()}'
            : member.phone;

        registrations.add(
          Registration(
            id: 'reg_${idx + 1}',
            referenceCode: 'LSC-REG-${(1001 + idx).toString()}',
            tournamentId: t.id,
            fullName: fullName,
            mobileNumber: phone,
            participantType: isGuest
                ? ParticipantType.guest
                : ParticipantType.member,
            memberId: isGuest ? null : member.id,
            playingPreference: prefs[j % prefs.length],
            notes: j % 5 == 0
                ? 'Available for morning & evening slots'
                : (isGuest ? 'Referred by club member' : ''),
            registeredAt: _anchorNow.subtract(Duration(hours: 6 + idx * 5)),
            status: status,
            paymentStatus: paymentStatus,
            assignedTeamName: assignedTeam,
          ),
        );
        idx++;
      }
    }

    return registrations;
  }

  static List<DemoUser> buildDemoUsers(List<Member> members) {
    final playerUsers = List<DemoUser>.generate(5, (i) {
      final m = members[i];
      const colors = [
        0xFF15803D,
        0xFF0284C7,
        0xFF7C3AED,
        0xFFD97706,
        0xFF0D9488,
      ];
      return DemoUser(
        id: 'usr_player_${i + 1}',
        username: 'player${i + 1}',
        displayName: m.fullName,
        email: m.email,
        role: UserRole.player,
        memberId: m.id,
        isActive: true,
        demoPasscode: 'demo123',
        avatarColorValue: colors[i % colors.length],
      );
    });

    return [
      const DemoUser(
        id: 'usr_admin_1',
        username: 'admin.hit',
        displayName: 'Hit Bhai',
        email: 'hit@legendsdemo.in',
        role: UserRole.admin,
        isActive: true,
        demoPasscode: 'demo123',
        avatarColorValue: 0xFF7C3AED,
      ),
      const DemoUser(
        id: 'usr_org_1',
        username: 'org.divyesh',
        displayName: 'Divyesh',
        email: 'divyesh@legendsdemo.in',
        role: UserRole.organizer,
        isActive: true,
        demoPasscode: 'demo123',
        avatarColorValue: 0xFF15803D,
      ),
      const DemoUser(
        id: 'usr_org_2',
        username: 'org.rahul',
        displayName: 'Rahul Kadam',
        email: 'rahul.kadam@legendsdemo.in',
        role: UserRole.organizer,
        isActive: true,
        demoPasscode: 'demo123',
        avatarColorValue: 0xFF0D9488,
      ),
      ...playerUsers,
    ];
  }

  static List<RoleAuditLog> buildRoleAuditLogs() {
    return [
      RoleAuditLog(
        id: 'raudit_1',
        targetUserId: 'usr_org_1',
        targetUserName: 'Divyesh',
        previousRole: UserRole.player,
        newRole: UserRole.organizer,
        actionSummary: 'Assigned Organizer role for Season 2026–27',
        changedBy: 'Hit Bhai (Admin)',
        timestamp: _anchorNow.subtract(const Duration(days: 12)),
      ),
      RoleAuditLog(
        id: 'raudit_2',
        targetUserId: 'usr_org_2',
        targetUserName: 'Rahul Kadam',
        previousRole: UserRole.player,
        newRole: UserRole.organizer,
        actionSummary: 'Assigned Organizer role for Cricket Auction Desk',
        changedBy: 'Hit Bhai (Admin)',
        timestamp: _anchorNow.subtract(const Duration(days: 5)),
      ),
    ];
  }

  static ClubSettings buildClubSettings() => const ClubSettings();

  static List<AuctionTeam> buildAuctionTeams() {
    return const [
      AuctionTeam(
        id: 'team_strikers',
        name: 'Legends Strikers',
        shortName: 'LST',
        ownerName: 'Hit Bhai',
        ownerPhone: '+91 98451 44001',
        colorValue: 0xFF15803D,
        totalPurse: AppConstants.defaultTeamPurse,
        tagline: 'Fearless Powerplay Cricket',
        captainName: 'Rohan Patel',
      ),
      AuctionTeam(
        id: 'team_titans',
        name: 'Emerald Titans',
        shortName: 'EMT',
        ownerName: 'Divyesh',
        ownerPhone: '+91 98451 44002',
        colorValue: 0xFF0D9488,
        totalPurse: AppConstants.defaultTeamPurse,
        tagline: 'Built on Bowling Depth',
        captainName: 'Aman Sinha',
      ),
      AuctionTeam(
        id: 'team_mavericks',
        name: 'Navy Mavericks',
        shortName: 'NVM',
        ownerName: 'Rahul Kadam',
        ownerPhone: '+91 98451 44003',
        colorValue: 0xFF1E3A8A,
        totalPurse: AppConstants.defaultTeamPurse,
        tagline: 'Precision & All-Round Balance',
        captainName: 'Deepak Yadav',
      ),
      AuctionTeam(
        id: 'team_royals',
        name: 'Amber Royals',
        shortName: 'AMR',
        ownerName: 'Chinmay Mehta',
        ownerPhone: '+91 98451 44004',
        colorValue: 0xFFD97706,
        totalPurse: AppConstants.defaultTeamPurse,
        tagline: 'Champions of the Death Overs',
        captainName: 'Himanshu Rai',
      ),
    ];
  }

  static List<AuctionPlayer> buildAuctionPlayers() {
    // 25 sample auction players:
    // 12 sold (3 per team), 3 unsold, 10 available in pool for live interactive demo.
    return const [
      // Sold to Legends Strikers (total 45,000 -> 55,000 remaining)
      AuctionPlayer(
        id: 'ap_1',
        name: 'Rohan Patel',
        role: PlayerRole.allRounder,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Medium',
        age: 29,
        isClubMember: true,
        basePrice: 10000,
        soldPrice: 22000,
        teamId: 'team_strikers',
        status: AuctionPlayerStatus.sold,
        rating: 4.8,
      ),
      AuctionPlayer(
        id: 'ap_2',
        name: 'Shivam',
        role: PlayerRole.batsman,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Part-time Off Spin',
        age: 26,
        isClubMember: true,
        basePrice: 8000,
        soldPrice: 13000,
        teamId: 'team_strikers',
        status: AuctionPlayerStatus.sold,
        rating: 4.4,
      ),
      AuctionPlayer(
        id: 'ap_3',
        name: 'Akash',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Left-arm Fast',
        age: 31,
        isClubMember: true,
        basePrice: 6000,
        soldPrice: 10000,
        teamId: 'team_strikers',
        status: AuctionPlayerStatus.sold,
        rating: 4.3,
      ),

      // Sold to Emerald Titans (total 43,000 -> 57,000 remaining)
      AuctionPlayer(
        id: 'ap_4',
        name: 'Aman Sinha',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Fast',
        age: 28,
        isClubMember: true,
        basePrice: 10000,
        soldPrice: 20000,
        teamId: 'team_titans',
        status: AuctionPlayerStatus.sold,
        rating: 4.7,
      ),
      AuctionPlayer(
        id: 'ap_5',
        name: 'Amit Patel',
        role: PlayerRole.wicketkeeper,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Wicketkeeper',
        age: 25,
        isClubMember: true,
        basePrice: 8000,
        soldPrice: 14000,
        teamId: 'team_titans',
        status: AuctionPlayerStatus.sold,
        rating: 4.5,
      ),
      AuctionPlayer(
        id: 'ap_6',
        name: 'Cheena',
        role: PlayerRole.allRounder,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Slow Left-arm Orthodox',
        age: 33,
        isClubMember: true,
        basePrice: 6000,
        soldPrice: 9000,
        teamId: 'team_titans',
        status: AuctionPlayerStatus.sold,
        rating: 4.2,
      ),

      // Sold to Navy Mavericks (total 47,000 -> 53,000 remaining)
      AuctionPlayer(
        id: 'ap_7',
        name: 'Deepak Yadav',
        role: PlayerRole.allRounder,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Leg Break Googly',
        age: 30,
        isClubMember: true,
        basePrice: 10000,
        soldPrice: 24000,
        teamId: 'team_mavericks',
        status: AuctionPlayerStatus.sold,
        rating: 4.9,
      ),
      AuctionPlayer(
        id: 'ap_8',
        name: 'Ravi Chauhan',
        role: PlayerRole.batsman,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Medium',
        age: 24,
        isClubMember: true,
        basePrice: 8000,
        soldPrice: 15000,
        teamId: 'team_mavericks',
        status: AuctionPlayerStatus.sold,
        rating: 4.4,
      ),
      AuctionPlayer(
        id: 'ap_9',
        name: 'Appi',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Off Break',
        age: 35,
        isClubMember: true,
        basePrice: 5000,
        soldPrice: 8000,
        teamId: 'team_mavericks',
        status: AuctionPlayerStatus.sold,
        rating: 4.1,
      ),

      // Sold to Amber Royals (total 41,000 -> 59,000 remaining)
      AuctionPlayer(
        id: 'ap_10',
        name: 'Himanshu Rai',
        role: PlayerRole.batsman,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Part-time Medium',
        age: 27,
        isClubMember: true,
        basePrice: 10000,
        soldPrice: 21000,
        teamId: 'team_royals',
        status: AuctionPlayerStatus.sold,
        rating: 4.8,
      ),
      AuctionPlayer(
        id: 'ap_11',
        name: 'Dhritiman',
        role: PlayerRole.allRounder,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Right-arm Fast Medium',
        age: 32,
        isClubMember: true,
        basePrice: 8000,
        soldPrice: 12000,
        teamId: 'team_royals',
        status: AuctionPlayerStatus.sold,
        rating: 4.3,
      ),
      AuctionPlayer(
        id: 'ap_12',
        name: 'Ishan',
        role: PlayerRole.wicketkeeper,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Wicketkeeper',
        age: 29,
        isClubMember: true,
        basePrice: 5000,
        soldPrice: 8000,
        teamId: 'team_royals',
        status: AuctionPlayerStatus.sold,
        rating: 4.2,
      ),

      // Unsold (3)
      AuctionPlayer(
        id: 'ap_13',
        name: 'Jay',
        role: PlayerRole.batsman,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Off Break',
        age: 37,
        isClubMember: true,
        basePrice: 8000,
        status: AuctionPlayerStatus.unsold,
        rating: 3.7,
      ),
      AuctionPlayer(
        id: 'ap_14',
        name: 'Kunal Bansal',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Medium',
        age: 34,
        isClubMember: false,
        basePrice: 6000,
        status: AuctionPlayerStatus.unsold,
        rating: 3.6,
      ),
      AuctionPlayer(
        id: 'ap_15',
        name: 'Pankaj Saxena',
        role: PlayerRole.wicketkeeper,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Wicketkeeper',
        age: 39,
        isClubMember: false,
        basePrice: 5000,
        status: AuctionPlayerStatus.unsold,
        rating: 3.5,
      ),

      // Available in Pool (10 players ready for live auction demo!)
      AuctionPlayer(
        id: 'ap_16',
        name: 'Kartik',
        role: PlayerRole.allRounder,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Fast Medium',
        age: 25,
        isClubMember: true,
        basePrice: 10000,
        status: AuctionPlayerStatus.available,
        rating: 4.7,
      ),
      AuctionPlayer(
        id: 'ap_17',
        name: 'Chinmay Mehta',
        role: PlayerRole.batsman,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Part-time Leg Spin',
        age: 23,
        isClubMember: true,
        basePrice: 8000,
        status: AuctionPlayerStatus.available,
        rating: 4.5,
      ),
      AuctionPlayer(
        id: 'ap_18',
        name: 'Rahul Kadam',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Left-arm Orthodox',
        age: 28,
        isClubMember: true,
        basePrice: 8000,
        status: AuctionPlayerStatus.available,
        rating: 4.6,
      ),
      AuctionPlayer(
        id: 'ap_19',
        name: 'Harsh Malhotra',
        role: PlayerRole.wicketkeeper,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Wicketkeeper',
        age: 27,
        isClubMember: true,
        basePrice: 7000,
        status: AuctionPlayerStatus.available,
        rating: 4.4,
      ),
      AuctionPlayer(
        id: 'ap_20',
        name: 'Ritesh Deshmukh',
        role: PlayerRole.allRounder,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Off Break',
        age: 30,
        isClubMember: false,
        basePrice: 6000,
        status: AuctionPlayerStatus.available,
        rating: 4.2,
      ),
      AuctionPlayer(
        id: 'ap_21',
        name: 'Aditya Choudhary',
        role: PlayerRole.batsman,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Right-arm Medium',
        age: 22,
        isClubMember: true,
        basePrice: 5000,
        status: AuctionPlayerStatus.available,
        rating: 4.3,
      ),
      AuctionPlayer(
        id: 'ap_22',
        name: 'Shubham Tiwari',
        role: PlayerRole.bowler,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Right-arm Fast',
        age: 26,
        isClubMember: false,
        basePrice: 6000,
        status: AuctionPlayerStatus.available,
        rating: 4.3,
      ),
      AuctionPlayer(
        id: 'ap_23',
        name: 'Rahul Patel',
        role: PlayerRole.allRounder,
        battingStyle: 'Left-hand Bat',
        bowlingStyle: 'Right-arm Medium',
        age: 34,
        isClubMember: true,
        basePrice: 7000,
        status: AuctionPlayerStatus.available,
        rating: 4.1,
      ),
      AuctionPlayer(
        id: 'ap_24',
        name: 'Vikram Gupta',
        role: PlayerRole.batsman,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Part-time Off Spin',
        age: 31,
        isClubMember: true,
        basePrice: 5000,
        status: AuctionPlayerStatus.available,
        rating: 4.0,
      ),
      AuctionPlayer(
        id: 'ap_25',
        name: 'Akash Gowda',
        role: PlayerRole.bowler,
        battingStyle: 'Right-hand Bat',
        bowlingStyle: 'Leg Break',
        age: 24,
        isClubMember: false,
        basePrice: 5000,
        status: AuctionPlayerStatus.available,
        rating: 4.2,
      ),
    ];
  }

  static List<AuctionLog> buildAuctionLogs() {
    return [
      AuctionLog(
        id: 'alog_1',
        playerId: 'ap_7',
        playerName: 'Deepak Yadav',
        teamId: 'team_mavericks',
        teamName: 'Navy Mavericks',
        action: AuctionActionType.sold,
        amount: 24000,
        timestamp: _anchorNow.subtract(const Duration(hours: 4, minutes: 20)),
        note: 'Marquee all-rounder acquisition',
      ),
      AuctionLog(
        id: 'alog_2',
        playerId: 'ap_1',
        playerName: 'Rohan Patel',
        teamId: 'team_strikers',
        teamName: 'Legends Strikers',
        action: AuctionActionType.sold,
        amount: 22000,
        timestamp: _anchorNow.subtract(const Duration(hours: 4, minutes: 10)),
        note: 'Captaincy pick',
      ),
      AuctionLog(
        id: 'alog_3',
        playerId: 'ap_10',
        playerName: 'Himanshu Rai',
        teamId: 'team_royals',
        teamName: 'Amber Royals',
        action: AuctionActionType.sold,
        amount: 21000,
        timestamp: _anchorNow.subtract(const Duration(hours: 3, minutes: 55)),
      ),
      AuctionLog(
        id: 'alog_4',
        playerId: 'ap_4',
        playerName: 'Aman Sinha',
        teamId: 'team_titans',
        teamName: 'Emerald Titans',
        action: AuctionActionType.sold,
        amount: 20000,
        timestamp: _anchorNow.subtract(const Duration(hours: 3, minutes: 40)),
      ),
      AuctionLog(
        id: 'alog_5',
        playerId: 'ap_13',
        playerName: 'Jay',
        action: AuctionActionType.unsold,
        amount: 8000,
        timestamp: _anchorNow.subtract(const Duration(hours: 3, minutes: 25)),
        note: 'Passed at base price ₹8,000',
      ),
      AuctionLog(
        id: 'alog_6',
        playerId: 'ap_8',
        playerName: 'Ravi Chauhan',
        teamId: 'team_mavericks',
        teamName: 'Navy Mavericks',
        action: AuctionActionType.sold,
        amount: 15000,
        timestamp: _anchorNow.subtract(const Duration(hours: 3, minutes: 12)),
      ),
    ];
  }

  static List<MatchItem> buildMatches() {
    return [
      MatchItem(
        id: 'mat_1',
        tournamentId: 'trn_ground_cricket_2026',
        sport: SportType.groundCricket,
        roundName: 'Practice Fixture 1',
        teamAName: 'Legends Strikers',
        teamBName: 'Emerald Titans',
        scoreA: '168/6 (20.0)',
        scoreB: '154/8 (20.0)',
        status: MatchStatus.completed,
        winnerName: 'Legends Strikers',
        resultSummary: 'Legends Strikers won by 14 runs',
        scheduledAt: _anchorNow.subtract(const Duration(days: 2)),
        venue: 'Legends Main Turf Ground',
      ),
      MatchItem(
        id: 'mat_2',
        tournamentId: 'trn_ground_cricket_2026',
        sport: SportType.groundCricket,
        roundName: 'Opening League Match',
        teamAName: 'Navy Mavericks',
        teamBName: 'Amber Royals',
        scoreA: '142/4 (16.3)',
        scoreB: 'Yet to bat',
        status: MatchStatus.live,
        scheduledAt: _anchorNow.subtract(const Duration(hours: 1)),
        venue: 'Legends Main Turf Ground',
      ),
      MatchItem(
        id: 'mat_3',
        tournamentId: 'trn_ground_cricket_2026',
        sport: SportType.groundCricket,
        roundName: 'League Match 2',
        teamAName: 'Legends Strikers',
        teamBName: 'Amber Royals',
        scoreA: 'TBD',
        scoreB: 'TBD',
        status: MatchStatus.scheduled,
        scheduledAt: _anchorNow.add(const Duration(days: 1, hours: 18)),
        venue: 'Legends Main Turf Ground',
      ),
      MatchItem(
        id: 'mat_4',
        tournamentId: 'trn_box_cricket_2026',
        sport: SportType.boxCricket,
        roundName: 'Floodlight Preview',
        teamAName: 'Koramangala Blasters',
        teamBName: 'Indiranagar XI',
        scoreA: '74/3 (6.0)',
        scoreB: '76/2 (5.4)',
        status: MatchStatus.completed,
        winnerName: 'Indiranagar XI',
        resultSummary: 'Indiranagar XI won by 4 wickets',
        scheduledAt: _anchorNow.subtract(const Duration(days: 1)),
        venue: 'Legends Floodlight Arena A',
      ),
      MatchItem(
        id: 'mat_5',
        tournamentId: 'trn_box_cricket_2026',
        sport: SportType.boxCricket,
        roundName: 'Group B Opener',
        teamAName: 'HSR Smashers',
        teamBName: 'Jayanagar Giants',
        scoreA: 'TBD',
        scoreB: 'TBD',
        status: MatchStatus.scheduled,
        scheduledAt: _anchorNow.add(const Duration(days: 3, hours: 19)),
        venue: 'Legends Floodlight Arena B',
      ),
      MatchItem(
        id: 'mat_6',
        tournamentId: 'trn_badminton_2026',
        sport: SportType.badminton,
        roundName: 'Men\'s Singles QF',
        teamAName: 'Shivam',
        teamBName: 'Dhritiman',
        scoreA: '21-17, 18-21, 21-15',
        scoreB: '17-21, 21-18, 15-21',
        status: MatchStatus.completed,
        winnerName: 'Shivam',
        resultSummary: 'Shivam won 2–1 (21-17, 18-21, 21-15)',
        scheduledAt: _anchorNow.subtract(const Duration(hours: 5)),
        venue: 'Indoor Hall — Court 1',
      ),
      MatchItem(
        id: 'mat_7',
        tournamentId: 'trn_badminton_2026',
        sport: SportType.badminton,
        roundName: 'Mixed Doubles SF',
        teamAName: 'Cheena / Rohan Patel',
        teamBName: 'Ishan / Kartik',
        scoreA: '21-19, 14-11',
        scoreB: '19-21, 11-14',
        status: MatchStatus.live,
        scheduledAt: _anchorNow.subtract(const Duration(minutes: 25)),
        venue: 'Indoor Hall — Court 2',
      ),
      MatchItem(
        id: 'mat_8',
        tournamentId: 'trn_pickleball_2026',
        sport: SportType.pickleball,
        roundName: 'Exhibition Doubles',
        teamAName: 'Amit Patel / Akash',
        teamBName: 'Appi / Jay',
        scoreA: '11-8, 11-6',
        scoreB: '8-11, 6-11',
        status: MatchStatus.completed,
        winnerName: 'Amit Patel / Akash',
        resultSummary: 'Amit Patel / Akash won in straight games (11-8, 11-6)',
        scheduledAt: _anchorNow.subtract(const Duration(days: 3)),
        venue: 'Terrace Court 1',
      ),
      MatchItem(
        id: 'mat_9',
        tournamentId: 'trn_badminton_2026',
        sport: SportType.tableTennis,
        roundName: 'Club Ladder Match',
        teamAName: 'Chinmay Mehta',
        teamBName: 'Ravi Chauhan',
        scoreA: '11-9, 8-11, 11-7, 11-9',
        scoreB: '9-11, 11-8, 7-11, 9-11',
        status: MatchStatus.completed,
        winnerName: 'Chinmay Mehta',
        resultSummary: 'Chinmay Mehta won 3–1',
        scheduledAt: _anchorNow.subtract(const Duration(days: 2, hours: 3)),
        venue: 'TT Lounge — Table 2',
      ),
      MatchItem(
        id: 'mat_10',
        tournamentId: 'trn_box_cricket_2026',
        sport: SportType.volleyball,
        roundName: 'Friday Evening Challenge',
        teamAName: 'Legends Spikers',
        teamBName: 'Whitefield Blockers',
        scoreA: '25-21, 23-25',
        scoreB: '21-25, 25-23',
        status: MatchStatus.scheduled,
        scheduledAt: _anchorNow.add(const Duration(days: 2, hours: 18)),
        venue: 'Legends Sand Court',
      ),
    ];
  }

  static List<Announcement> buildAnnouncements() {
    return [
      Announcement(
        id: 'ann_1',
        title: 'Ground Cricket Auction Round 2 Tonight at 7:30 PM',
        body:
            'Team owners for Legends Strikers, Emerald Titans, Navy Mavericks, and Amber Royals will reconvene at the Club Pavilion for Round 2 bidding on the remaining 10 pool players. Live purse updates will reflect immediately in the portal.',
        category: AnnouncementCategory.auction,
        sport: SportType.groundCricket,
        isPublished: true,
        isPinned: true,
        createdAt: _anchorNow.subtract(const Duration(hours: 2)),
        authorName: 'Tournament Committee',
      ),
      Announcement(
        id: 'ann_2',
        title: 'Badminton Open Day 2 Court Assignments',
        body:
            'Knockout quarterfinals begin at 8:00 AM sharp across Indoor Courts 1–4. Players are requested to report 20 minutes before scheduled match time with non-marking court shoes.',
        category: AnnouncementCategory.schedule,
        sport: SportType.badminton,
        isPublished: true,
        isPinned: false,
        createdAt: _anchorNow.subtract(const Duration(hours: 14)),
        authorName: 'Badminton Coordinator',
      ),
      Announcement(
        id: 'ann_3',
        title: 'Registrations Open: Pickleball Championship 2026',
        body:
            'Both club members and external guests can now submit entries for Singles and Doubles categories. Early bird slots close on 4 Jan 2027. Use the Public Registration page to lock in your spot.',
        category: AnnouncementCategory.tournament,
        sport: SportType.pickleball,
        isPublished: true,
        isPinned: false,
        createdAt: _anchorNow.subtract(const Duration(days: 1)),
        authorName: 'Club Secretary',
      ),
      Announcement(
        id: 'ann_4',
        title: 'Floodlight Box Cricket Jersey Sizing Cutoff',
        body:
            'All confirmed participants of Legends Box Cricket Cup 2026 are requested to confirm their jersey size and playing preference before 15 December.',
        category: AnnouncementCategory.general,
        sport: SportType.boxCricket,
        isPublished: true,
        isPinned: false,
        createdAt: _anchorNow.subtract(const Duration(days: 2)),
        authorName: 'Operations Desk',
      ),
      Announcement(
        id: 'ann_5',
        title: 'Draft: Annual Sports Awards & Gala Dinner',
        body:
            'Preliminary schedule for the end-of-season awards night celebrating MVP winners across all six club sports. Venue and RSVP details pending committee sign-off.',
        category: AnnouncementCategory.general,
        isPublished: false,
        isPinned: false,
        createdAt: _anchorNow.subtract(const Duration(days: 3)),
        authorName: 'Managing Committee',
      ),
    ];
  }

  static List<ActivityItem> buildActivities() {
    return [
      ActivityItem(
        id: 'act_1',
        title: 'New registration for Ground Cricket',
        description: 'Ritesh Deshmukh registered as External Guest (All-Rounder).',
        type: ActivityType.registration,
        timestamp: _anchorNow.subtract(const Duration(minutes: 42)),
      ),
      ActivityItem(
        id: 'act_2',
        title: 'Badminton Mixed Doubles SF Live',
        description: 'Cheena / Rohan Patel vs Ishan / Kartik underway on Court 2.',
        type: ActivityType.match,
        timestamp: _anchorNow.subtract(const Duration(hours: 1)),
      ),
      ActivityItem(
        id: 'act_3',
        title: 'Auction Notice Published',
        description: 'Round 2 Auction schedule shared with all 4 franchise owners.',
        type: ActivityType.announcement,
        timestamp: _anchorNow.subtract(const Duration(hours: 2)),
      ),
      ActivityItem(
        id: 'act_4',
        title: 'Deepak Yadav sold to Navy Mavericks',
        description: 'Acquired for ₹24,000 (Base ₹10,000) in Ground Cricket Auction.',
        type: ActivityType.auction,
        timestamp: _anchorNow.subtract(const Duration(hours: 4, minutes: 20)),
      ),
      ActivityItem(
        id: 'act_5',
        title: 'Badminton QF Result Updated',
        description: 'Shivam defeated Dhritiman 2–1 in Men\'s Singles.',
        type: ActivityType.match,
        timestamp: _anchorNow.subtract(const Duration(hours: 5)),
      ),
    ];
  }
}
