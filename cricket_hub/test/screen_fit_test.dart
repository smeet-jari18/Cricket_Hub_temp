import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cricket_hub/core/app_localization_delegates.dart';
import 'package:cricket_hub/core/app_theme.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:cricket_hub/models/app_user.dart';
import 'package:cricket_hub/models/ball_event.dart';
import 'package:cricket_hub/models/booking_model.dart';
import 'package:cricket_hub/models/ground_model.dart';
import 'package:cricket_hub/models/intl_match.dart';
import 'package:cricket_hub/models/match_model.dart';
import 'package:cricket_hub/models/payout_model.dart';
import 'package:cricket_hub/models/review_model.dart';
import 'package:cricket_hub/models/team_model.dart';
import 'package:cricket_hub/models/tournament_model.dart';
import 'package:cricket_hub/models/umpire_model.dart';
import 'package:cricket_hub/providers/auth_provider.dart';
import 'package:cricket_hub/providers/locale_provider.dart';
import 'package:cricket_hub/screens/admin/admin_verification_screen.dart';
import 'package:cricket_hub/screens/auth/login_screen.dart';
import 'package:cricket_hub/screens/auth/profile_setup_screen.dart';
import 'package:cricket_hub/screens/booking/booking_checkout_screen.dart';
import 'package:cricket_hub/screens/booking/booking_detail_screen.dart';
import 'package:cricket_hub/screens/booking/booking_success_screen.dart';
import 'package:cricket_hub/screens/booking/checkout_args.dart';
import 'package:cricket_hub/screens/booking/leave_review_screen.dart';
import 'package:cricket_hub/screens/booking/my_bookings_screen.dart';
import 'package:cricket_hub/screens/bootstrap_error_screen.dart';
import 'package:cricket_hub/screens/ground/ground_calendar_screen.dart';
import 'package:cricket_hub/screens/ground/ground_detail_screen.dart';
import 'package:cricket_hub/screens/ground/ground_list_screen.dart';
import 'package:cricket_hub/screens/home/career_stats_screen.dart';
import 'package:cricket_hub/screens/home/home_screen.dart';
import 'package:cricket_hub/screens/home/main_shell.dart';
import 'package:cricket_hub/screens/home/my_cricket_screen.dart';
import 'package:cricket_hub/screens/international/international_screen.dart';
import 'package:cricket_hub/screens/international/intl_match_detail_screen.dart';
import 'package:cricket_hub/screens/match/create_match_screen.dart';
import 'package:cricket_hub/screens/match/live_match_screen.dart';
import 'package:cricket_hub/screens/match/scoring_dashboard_screen.dart';
import 'package:cricket_hub/screens/match/toss_screen.dart';
import 'package:cricket_hub/screens/menu/menu_screen.dart';
import 'package:cricket_hub/screens/owner/owner_calendar_screen.dart';
import 'package:cricket_hub/screens/owner/owner_create_ground_screen.dart';
import 'package:cricket_hub/screens/owner/owner_dashboard.dart';
import 'package:cricket_hub/screens/owner/owner_earnings_screen.dart';
import 'package:cricket_hub/screens/owner/owner_edit_ground_screen.dart';
import 'package:cricket_hub/screens/settings/language_screen.dart';
import 'package:cricket_hub/screens/splash_screen.dart';
import 'package:cricket_hub/screens/team/create_team_screen.dart';
import 'package:cricket_hub/screens/tournament/create_tournament_screen.dart';
import 'package:cricket_hub/screens/tournament/tournament_detail_screen.dart';
import 'package:cricket_hub/screens/tournament/tournaments_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_booking_requests_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_booking_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_dashboard.dart';
import 'package:cricket_hub/screens/umpire/umpire_detail_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_edit_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_list_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_onboarding_screen.dart';
import 'package:cricket_hub/services/admin_service.dart';
import 'package:cricket_hub/services/booking_service.dart';
import 'package:cricket_hub/services/connectivity_service.dart';
import 'package:cricket_hub/services/cric_api_service.dart';
import 'package:cricket_hub/services/ground_service.dart';
import 'package:cricket_hub/services/match_service.dart';
import 'package:cricket_hub/services/notification_service.dart';
import 'package:cricket_hub/services/payment_service.dart';
import 'package:cricket_hub/services/payout_service.dart';
import 'package:cricket_hub/services/review_service.dart';
import 'package:cricket_hub/services/storage_service.dart';
import 'package:cricket_hub/services/team_service.dart';
import 'package:cricket_hub/services/tournament_service.dart';
import 'package:cricket_hub/services/umpire_service.dart';
import 'package:cricket_hub/widgets/no_internet_gate.dart';
import 'package:cricket_hub/widgets/route_fallback_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Does every screen fit a phone, in the font the app really ships?
///
/// Widget tests normally draw text in the test font, where every letter is a
/// square. That is good for catching crashes and useless for catching text
/// that is a little too wide for its row. The app font is monospaced, so the
/// same sentence takes about a fifth more room than it would in a typical
/// phone font, and scores such as `128/4 (17.3)` nearly a third more.
///
/// So this file loads the real font files from `assets/fonts`, opens each
/// screen with long but realistic data (long team, ground and player names,
/// five-figure prices, a full scorecard) and fails when anything overflows.
/// Tabs and bottom-navigation pages are opened too.
///
/// Sizes: 360 wide is the narrowest phone that is common today; 320 covers
/// small and old ones. Each is laid out once at phone height and once very
/// tall, so that rows further down a list are laid out as well.
///
/// The data comes from fake services, so no Firebase is needed. Not covered:
/// dialogs and bottom sheets, the umpire availability screen and the QR
/// scanner (they talk to plugins directly), and Hindi and Tamil text, which
/// phones draw in their own system fonts that a test cannot load.
///
/// To look at the screens, set SCREEN_FIT_SHOTS to a folder and a PNG of every
/// screen is written there:
///
///   SCREEN_FIT_SHOTS=/tmp/shots flutter test test/screen_fit_test.dart

const _sizes = <Size>[
  Size(360, 640),
  Size(360, 2400),
  Size(320, 640),
  Size(320, 2400),
];

// ---------------------------------------------------------------------------
// Test data: long on purpose.
// ---------------------------------------------------------------------------

const _uid = 'user_1';
final _now = DateTime(2026, 3, 14, 18, 30);

const _user = AppUser(
  uid: _uid,
  phoneNumber: '+919876543210',
  displayName: 'Venkatesh Subramaniam',
  role: 'player',
  battingStyle: 'Right-hand bat',
  bowlingStyle: 'Right-arm off break',
  careerStats: {
    'matches_played': 148,
    'runs': 4286,
    'wickets': 127,
    'fifties': 24,
    'hundreds': 3,
    'high_score': 132,
    'fours': 412,
    'sixes': 96,
    'five_wicket_hauls': 2,
    'batting_average': 38.61,
    'strike_rate': 142.37,
    'economy': 7.84,
    'best_bowling': '5/23',
    'recent_matches': [
      {
        'opponent': 'Gandhinagar Royal Challengers',
        'result': 'Won by 24 runs',
        'runs': 78,
        'wickets': 2,
      },
      {
        'opponent': 'Ahmedabad Super Strikers',
        'result': 'Lost by 3 wickets',
        'runs': 104,
        'wickets': 0,
      },
    ],
  },
);

class _FakeUser implements User {
  @override
  String get uid => _uid;
  @override
  String? get displayName => _user.displayName;
  @override
  String? get phoneNumber => _user.phoneNumber;
  @override
  String? get email => 'venkatesh.subramaniam@example.com';
  @override
  String? get photoURL => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth extends ChangeNotifier implements AuthProvider {
  _FakeAuth({this.ready = true});

  final bool ready;

  @override
  AppUser? get appUser => _user;
  @override
  User? get firebaseUser => _FakeUser();
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
  @override
  AuthError? get errorCode => null;
  @override
  bool get isLoggedIn => true;
  @override
  bool get isReady => ready;
  @override
  bool get needsProfileSetup => false;
  @override
  void clearError() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Team _team(String id, String name, String city) => Team(
      id: id,
      teamName: name,
      city: city,
      adminUid: _uid,
      roster: const [
        'Venkatesh Subramaniam',
        'Harshvardhan Chaudhary',
        'Mohammed Shahrukh Khan',
        'Siddharth Raghunathan',
        'Jay Patel',
      ],
    );

List<Team> _teams() => [
      _team('t1', 'Ahmedabad Super Strikers', 'Ahmedabad'),
      _team('t2', 'Gandhinagar Royal Challengers', 'Gandhinagar'),
      _team('t3', 'Surat Diamond Warriors', 'Surat'),
      _team('t4', 'Vadodara Lions', 'Vadodara'),
    ];

Map<String, dynamic> _innings(
        int number, String team, int runs, int wickets, int balls) =>
    {
      'innings_number': number,
      'team_name': team,
      'runs': runs,
      'wickets': wickets,
      'legal_balls': balls,
      'bye': 4,
      'leg_bye': 6,
      'wide': 11,
      'no_ball': 3,
      'batting': [
        {
          'name': 'Venkatesh Subramaniam',
          'runs': 104,
          'balls': 61,
          'fours': 11,
          'sixes': 6,
          'out': true,
          'how_out': 'c Harshvardhan Chaudhary b Mohammed Shahrukh Khan',
        },
        {
          'name': 'Siddharth Raghunathan',
          'runs': 47,
          'balls': 38,
          'fours': 4,
          'sixes': 1,
          'out': true,
          'how_out': 'run out (Jay Patel)',
        },
        {
          'name': 'Jay Patel',
          'runs': 18,
          'balls': 9,
          'fours': 1,
          'sixes': 2,
          'out': false,
          'how_out': '',
        },
      ],
      'bowling': [
        {
          'name': 'Mohammed Shahrukh Khan',
          'legal_balls': 24,
          'runs_conceded': 42,
          'wickets': 3,
          'wide': 2,
          'no_ball': 1,
        },
        {
          'name': 'Harshvardhan Chaudhary',
          'legal_balls': 22,
          'runs_conceded': 51,
          'wickets': 1,
          'wide': 4,
          'no_ball': 0,
        },
      ],
    };

CricketMatch _match(
  String id,
  String status, {
  String resultText = '',
  String? tournamentId,
}) =>
    CricketMatch(
      id: id,
      status: status,
      teamAId: 't1',
      teamBId: 't2',
      teamAName: 'Ahmedabad Super Strikers',
      teamBName: 'Gandhinagar Royal Challengers',
      totalOvers: 20,
      scorerUid: _uid,
      scorerName: 'Venkatesh Subramaniam',
      tournamentId: tournamentId,
      stage: tournamentId == null ? '' : 'Semi-final',
      roundNumber: 3,
      fixtureNumber: 12,
      scheduledAt: _now,
      tossWinner: status == 'scheduled' ? '' : 'Ahmedabad Super Strikers',
      electedTo: status == 'scheduled' ? '' : 'bat',
      battingTeamId: 't1',
      bowlingTeamId: 't2',
      currentBattingTeamId: status == 'scheduled' ? '' : 't2',
      currentInningsNumber: status == 'scheduled' ? 1 : 2,
      venueRuns: status == 'scheduled' ? 0 : 128,
      venueWickets: status == 'scheduled' ? 0 : 4,
      ballsBowled: status == 'scheduled' ? 0 : 105,
      strikerName: status == 'scheduled' ? '' : 'Harshvardhan Chaudhary',
      nonStrikerName: status == 'scheduled' ? '' : 'Mohammed Shahrukh Khan',
      currentBowlerName: status == 'scheduled' ? '' : 'Siddharth Raghunathan',
      innings: status == 'scheduled'
          ? const []
          : [
              _innings(1, 'Ahmedabad Super Strikers', 189, 7, 120),
              _innings(2, 'Gandhinagar Royal Challengers', 128, 4, 105),
            ],
      winnerTeamId: status == 'completed' ? 't1' : null,
      resultType: status == 'completed' ? 'win' : '',
      resultText: resultText,
    );

List<CricketMatch> _matches() => [
      _match('m_live', 'live'),
      _match('m_sched', 'scheduled'),
      _match('m_done', 'completed',
          resultText: 'Ahmedabad Super Strikers won by 61 runs'),
      _match('m_live2', 'live', tournamentId: 'tr1'),
    ];

List<BallEvent> _balls() => [
      for (var i = 0; i < 14; i++)
        BallEvent(
          sequence: 200000 + i,
          inningsNumber: 2,
          overNumber: 15 + i ~/ 6,
          ballInOver: i % 6 + 1,
          runs: const [1, 4, 0, 6, 1, 2, 0, 1, 4, 0, 1, 1, 6, 0][i],
          batRuns: const [1, 4, 0, 6, 0, 2, 0, 1, 4, 0, 1, 0, 6, 0][i],
          extraRuns: i == 4 || i == 11 ? 1 : 0,
          scoreAfter: 100 + i * 2,
          wicketsAfter: i > 6 ? 4 : 3,
          extraType: i == 4 ? 'wide' : (i == 11 ? 'no_ball' : ''),
          wicketType: i == 6 ? 'caught' : '',
          playerOut: i == 6 ? 'Mohammed Shahrukh Khan' : '',
          bowlerName: 'Siddharth Raghunathan',
          strikerName: 'Harshvardhan Chaudhary',
          timestamp: _now,
        ),
    ];

Tournament _tournament(String format) => Tournament(
      id: 'tr1',
      name: 'Gujarat Corporate Premier League 2026',
      location: 'Narendra Modi Stadium Practice Ground, Ahmedabad',
      format: format,
      status: 'ongoing',
      adminUid: _uid,
      startAt: _now,
      endAt: _now.add(const Duration(days: 21)),
      totalOvers: 20,
      teamIds: const ['t1', 't2', 't3', 't4'],
      teams: const [
        {'id': 't1', 'name': 'Ahmedabad Super Strikers', 'city': 'Ahmedabad'},
        {
          'id': 't2',
          'name': 'Gandhinagar Royal Challengers',
          'city': 'Gandhinagar'
        },
        {'id': 't3', 'name': 'Surat Diamond Warriors', 'city': 'Surat'},
        {'id': 't4', 'name': 'Vadodara Lions', 'city': 'Vadodara'},
      ],
      pointsTable: const [
        {
          'team_name': 'Ahmedabad Super Strikers',
          'played': 12,
          'won': 10,
          'lost': 1,
          'tied': 1,
          'no_result': 0,
          'points': 21,
          'nrr_label': '+1.482',
        },
        {
          'team_name': 'Gandhinagar Royal Challengers',
          'played': 12,
          'won': 7,
          'lost': 4,
          'tied': 0,
          'no_result': 1,
          'points': 15,
          'nrr_label': '-0.317',
        },
        {
          'team_name': 'Surat Diamond Warriors',
          'played': 11,
          'won': 3,
          'lost': 8,
          'tied': 0,
          'no_result': 0,
          'points': 6,
          'nrr_label': '-1.204',
        },
      ],
      leaderboards: const {
        'orange_cap': [
          {
            'player_name': 'Venkatesh Subramaniam',
            'team_name': 'Ahmedabad Super Strikers',
            'runs': 1486,
            'balls': 1012,
            'strike_rate': 146.84,
          },
          {
            'player_name': 'Harshvardhan Chaudhary',
            'team_name': 'Gandhinagar Royal Challengers',
            'runs': 912,
            'balls': 701,
            'strike_rate': 130.1,
          },
        ],
        'purple_cap': [
          {
            'player_name': 'Mohammed Shahrukh Khan',
            'team_name': 'Gandhinagar Royal Challengers',
            'wickets': 31,
            'runs': 512,
            'legal_balls': 402,
            'economy': 7.64,
          },
        ],
      },
      fixtureGenerationStatus: 'generated',
      fixtureCount: 12,
      roundCount: 3,
    );

List<TournamentFixture> _fixtures() => [
      TournamentFixture(
        id: 'f1',
        tournamentId: 'tr1',
        matchId: 'm_done',
        roundNumber: 1,
        roundName: 'Quarter-final',
        fixtureNumber: 1,
        status: 'completed',
        teamAId: 't1',
        teamAName: 'Ahmedabad Super Strikers',
        teamBId: 't2',
        teamBName: 'Gandhinagar Royal Challengers',
        winnerTeamId: 't1',
        winnerTeamName: 'Ahmedabad Super Strikers',
        resultText: 'Ahmedabad Super Strikers won by 61 runs',
        scheduledAt: _now,
      ),
      TournamentFixture(
        id: 'f2',
        tournamentId: 'tr1',
        matchId: 'm_live',
        roundNumber: 1,
        roundName: 'Quarter-final',
        fixtureNumber: 2,
        status: 'live',
        teamAId: 't3',
        teamAName: 'Surat Diamond Warriors',
        teamBId: 't4',
        teamBName: 'Vadodara Lions',
        scheduledAt: _now,
      ),
      TournamentFixture(
        id: 'f3',
        tournamentId: 'tr1',
        matchId: 'm_sched',
        roundNumber: 2,
        roundName: 'Semi-final',
        fixtureNumber: 3,
        status: 'scheduled',
        teamAId: 't1',
        teamAName: 'Ahmedabad Super Strikers',
        teamBId: 't3',
        teamBName: 'Surat Diamond Warriors',
        scheduledAt: _now.add(const Duration(days: 2)),
      ),
      const TournamentFixture(
        id: 'f4',
        tournamentId: 'tr1',
        matchId: '',
        roundNumber: 2,
        roundName: 'Semi-final',
        fixtureNumber: 4,
        status: 'needs_tiebreak',
        teamAId: 't2',
        teamAName: 'Gandhinagar Royal Challengers',
        teamBId: 't4',
        teamBName: 'Vadodara Lions',
        resultText: 'Match tied',
      ),
      const TournamentFixture(
        id: 'f5',
        tournamentId: 'tr1',
        matchId: '',
        roundNumber: 3,
        roundName: 'Final',
        fixtureNumber: 5,
        status: 'awaiting_teams',
      ),
    ];

Ground _ground(String id, {String status = 'active', bool verified = true}) =>
    Ground(
      id: id,
      name: 'Sardar Patel Stadium Practice Ground B',
      ownerUid: _uid,
      city: 'Ahmedabad',
      address: 'Near Motera Cross Road, Sabarmati, Ahmedabad, Gujarat 380005',
      lat: 23.09,
      lng: 72.59,
      pitchType: 'turf',
      amenities: const [
        'parking',
        'floodlights',
        'washroom',
        'drinking_water',
        'changing_room',
        'scoreboard',
      ],
      photos: const [],
      coverPhotoUrl: '',
      priceWeekdayHourly: 12500,
      priceWeekendHourly: 15000,
      priceFullDay: 110000,
      openTime: '06:00',
      closeTime: '22:00',
      slotDurationMinutes: 120,
      status: status,
      verified: verified,
      avgRating: 4.7,
      reviewCount: 1284,
      bookingCount: 3912,
      groundStats: const {},
      createdAt: _now,
      updatedAt: _now,
    );

List<Ground> _grounds() => [
      _ground('g1'),
      _ground('g2'),
      _ground('g3', status: 'pending_verification', verified: false),
      _ground('g4', status: 'draft', verified: false),
    ];

GroundSlotDay _slotDay(String dateIso) => GroundSlotDay(
      dateIso: dateIso,
      blocked: false,
      slots: const {
        '06:00': SlotEntry(status: 'available'),
        '08:00': SlotEntry(status: 'booked', bookingId: 'b1'),
        '10:00': SlotEntry(status: 'held', heldBy: 'someone'),
        '12:00': SlotEntry(status: 'available'),
        '14:00': SlotEntry(status: 'blocked'),
        '16:00': SlotEntry(status: 'available'),
        '18:00': SlotEntry(status: 'available'),
        '20:00': SlotEntry(status: 'booked', bookingId: 'b2'),
      },
    );

Booking _booking(
  String id, {
  String kind = 'ground',
  String status = 'confirmed',
  String method = 'razorpay',
  String paymentStatus = 'authorized',
  String organizerUid = _uid,
  String counterpartyUid = 'owner_1',
}) =>
    Booking(
      id: id,
      kind: kind,
      resourceId: kind == 'ground' ? 'g1' : 'ump1',
      resourceName: kind == 'ground'
          ? 'Sardar Patel Stadium Practice Ground B'
          : 'Ramesh Chandra Bhattacharya',
      organizerUid: organizerUid,
      organizerName: 'Venkatesh Subramaniam',
      counterpartyUid: counterpartyUid,
      counterpartyName: 'Harshvardhan Chaudhary',
      date: '2026-12-28',
      slotStart: '18:00',
      slotEnd: '20:00',
      durationMinutes: 120,
      amountPaise: 2500000,
      platformFeePaise: 125000,
      payoutAmountPaise: 2375000,
      paymentMethod: method,
      paymentStatus: paymentStatus,
      razorpayOrderId: 'order_PqR8sT4uVwXyZ1',
      razorpayPaymentId: 'pay_PqR8sT4uVwXyZ1',
      status: status,
      qrToken: status == 'confirmed' ? 'qr.token.value' : null,
      notes: 'Corporate league semi-final, please keep the floodlights on.',
      cancellationReason:
          status == 'cancelled' ? 'Ground closed for maintenance' : null,
      refundAmountPaise: status == 'cancelled' ? 2500000 : 0,
      refundStatus: status == 'cancelled' ? 'processed' : 'none',
      createdAt: _now,
      updatedAt: _now,
      confirmedAt: _now,
      cancelledAt: status == 'cancelled' ? _now : null,
    );

List<Booking> _bookings({String organizerUid = _uid, String other = 'o'}) => [
      _booking('b1', organizerUid: organizerUid, counterpartyUid: other),
      _booking('b2',
          status: 'pending_payment',
          method: 'cod',
          paymentStatus: 'pending',
          organizerUid: organizerUid,
          counterpartyUid: other),
      _booking('b3',
          status: 'cancelled',
          organizerUid: organizerUid,
          counterpartyUid: other),
      _booking('b4',
          kind: 'umpire',
          status: 'completed',
          organizerUid: organizerUid,
          counterpartyUid: other),
      _booking('b5',
          kind: 'umpire',
          status: 'pending_payment',
          method: 'cod',
          paymentStatus: 'pending',
          organizerUid: organizerUid,
          counterpartyUid: other),
    ];

Umpire _umpire({String status = 'active', bool verified = true}) => Umpire(
      uid: _uid,
      displayName: 'Ramesh Chandra Bhattacharya',
      phoneNumber: '+919876543210',
      city: 'Ahmedabad',
      experienceYears: 18,
      certifications: const [
        UmpireCertification(
            name: 'BCCI Level 2 Umpire Certification',
            documentUrl: '',
            verified: true),
        UmpireCertification(
            name: 'Gujarat Cricket Association Panel',
            documentUrl: '',
            verified: false),
      ],
      dayRate: 12000,
      hourlyRate: 1500,
      bio: 'Eighteen years of standing in district and corporate league '
          'matches across Gujarat. Available on weekends and public holidays.',
      photoUrl: '',
      verified: verified,
      avgRating: 4.8,
      reviewCount: 312,
      matchesOfficiated: 1460,
      status: status,
      createdAt: _now,
      updatedAt: _now,
    );

List<Review> _reviews() => [
      for (var i = 0; i < 3; i++)
        Review(
          id: 'r$i',
          groundId: 'g1',
          umpireUid: 'ump1',
          reviewerUid: 'x$i',
          reviewerName: 'Harshvardhan Chaudhary',
          rating: 5 - i,
          text: 'Very well kept outfield and a true pitch. The floodlights '
              'were bright enough for a night match and parking was easy.',
          createdAt: _now,
        ),
    ];

List<PayoutWeek> _payouts() => [
      for (var i = 0; i < 4; i++)
        PayoutWeek(
          id: '2026-12-${(7 * i + 1).toString().padLeft(2, '0')}',
          ownerUid: _uid,
          weekStart: '2026-12-${(7 * i + 1).toString().padLeft(2, '0')}',
          bookingCount: 128,
          grossAmountPaise: 185000000,
          platformFeePaise: 9250000,
          netPayoutPaise: 175750000,
          settlementStatus: i.isEven ? 'pending' : 'paid',
          bookingIds: const ['b1', 'b2'],
          createdAt: _now,
        ),
    ];

// ---------------------------------------------------------------------------
// Fake services. `implements`, because the real constructors open Firebase.
// A call the screens do not make on first build is left to noSuchMethod.
// ---------------------------------------------------------------------------

class _Matches implements MatchService {
  @override
  Stream<List<CricketMatch>> matchesStream() => Stream.value(_matches());
  @override
  Stream<CricketMatch?> matchStream(String matchId) =>
      Stream.value(_matches().firstWhere((m) => m.id == matchId,
          orElse: () => _match(matchId, 'live')));
  @override
  Future<CricketMatch?> getMatch(String matchId) async =>
      _match(matchId, 'live');
  @override
  Stream<List<BallEvent>> ballsStream(String matchId) => Stream.value(_balls());
  @override
  Stream<List<BallEvent>> allBallsStream(String matchId) =>
      Stream.value(_balls());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements TeamService {
  @override
  Stream<List<Team>> teamsStream() => Stream.value(_teams());
  @override
  Stream<List<Team>> myTeamsStream(String uid) => Stream.value(_teams());
  @override
  Future<Team?> getTeam(String teamId) async => _teams().first;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tournaments implements TournamentService {
  _Tournaments(this.format);

  final String format;

  @override
  Stream<List<Tournament>> tournamentsStream() => Stream.value([
        _tournament('round_robin'),
        _tournament('knockout'),
      ]);
  @override
  Stream<Tournament?> tournamentStream(String tournamentId) =>
      Stream.value(_tournament(format));
  @override
  Stream<List<TournamentFixture>> fixturesStream(String tournamentId) =>
      Stream.value(_fixtures());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Grounds implements GroundService {
  @override
  Stream<List<Ground>> groundsByCityStream(String city) =>
      Stream.value(_grounds());
  @override
  Stream<List<Ground>> searchGrounds({
    required String city,
    String? pitchType,
    int? maxPrice,
    List<String>? amenities,
    int limit = 50,
  }) =>
      Stream.value(_grounds());
  @override
  Future<Ground?> getGround(String groundId) async => _ground(groundId);
  @override
  Stream<Ground?> groundStream(String groundId) =>
      Stream.value(_ground(groundId));
  @override
  Stream<List<Ground>> ownerGroundsStream(String uid) =>
      Stream.value(_grounds());
  @override
  Stream<GroundSlotDay> daySlotsStream(String groundId, String dateIso) =>
      Stream.value(_slotDay(dateIso));
  @override
  Future<GroundSlotDay?> getDaySlots(String groundId, String dateIso) async =>
      _slotDay(dateIso);
  @override
  Stream<bool> isFavoritedStream(String uid, String groundId) =>
      Stream.value(true);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Bookings implements BookingService {
  @override
  Stream<Booking?> bookingStream(String bookingId) => Stream.value(_bookings()
      .firstWhere((b) => b.id == bookingId, orElse: () => _booking(bookingId)));
  @override
  Future<Booking?> getBooking(String bookingId) async => _booking(bookingId);
  @override
  Stream<List<Booking>> organizerBookingsStream(String uid, {int limit = 50}) =>
      Stream.value(_bookings());
  @override
  Stream<List<Booking>> counterpartyBookingsStream(String uid,
          {int limit = 100}) =>
      Stream.value(_bookings(organizerUid: 'other', other: uid));
  @override
  Future<List<Booking>> todayBookings(String uid) async =>
      _bookings(organizerUid: 'other', other: uid);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Admin implements AdminService {
  @override
  Stream<bool> isAdminStream(String uid) => Stream.value(true);
  @override
  Future<bool> isAdmin(String uid) async => true;
  @override
  Stream<List<Ground>> pendingGroundsStream() => Stream.value([
        _ground('g3', status: 'pending_verification', verified: false),
        _ground('g5', status: 'pending_verification', verified: false),
      ]);
  @override
  Stream<List<Umpire>> pendingUmpiresStream() => Stream.value([
        _umpire(status: 'pending_verification', verified: false),
      ]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Umpires implements UmpireService {
  _Umpires(this.mine);

  final Umpire? mine;

  @override
  Stream<List<Umpire>> umpiresByCityStream(String city, {int limit = 50}) =>
      Stream.value([_umpire(), _umpire(), _umpire()]);
  @override
  Future<Umpire?> getUmpire(String uid) async => mine;
  @override
  Stream<Umpire?> umpireStream(String uid) => Stream.value(mine);
  @override
  Stream<GroundSlotDay> availabilityStream(String umpireUid, String dateIso) =>
      Stream.value(_slotDay(dateIso));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reviews implements ReviewService {
  @override
  Stream<List<Review>> groundReviewsStream(String groundId, {int limit = 30}) =>
      Stream.value(_reviews());
  @override
  Stream<List<Review>> umpireReviewsStream(String umpireUid,
          {int limit = 30}) =>
      Stream.value(_reviews());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Payouts implements PayoutService {
  @override
  Stream<List<PayoutWeek>> payoutWeeksStream(String ownerUid,
          {int limit = 26}) =>
      Stream.value(_payouts());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Notifications implements NotificationService {
  @override
  Stream<bool> followingMatchStream(String uid, String matchId) =>
      Stream.value(true);
  @override
  Future<void> resubscribeFollowedMatches(String uid) async {}
  @override
  Future<void> syncUserTopic(String uid) async {}
  @override
  String? takePendingMatchId() => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Payments implements PaymentService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _intlPayload() => {
      'status': 'success',
      'data': [
        {
          'id': 'live-1',
          'name': 'India vs Australia, 3rd ODI, Border-Gavaskar Trophy',
          'matchType': 'odi',
          'status': 'India need 43 runs in 36 balls with 5 wickets in hand',
          'venue': 'Narendra Modi Stadium, Ahmedabad',
          'date': '2026-12-13',
          'dateTimeGMT': '2026-12-13T08:00:00',
          'teams': ['India', 'Australia'],
          'teamInfo': [
            {'name': 'India', 'shortname': 'IND', 'img': ''},
            {'name': 'Australia', 'shortname': 'AUS', 'img': ''},
          ],
          'score': [
            {'r': 289, 'w': 7, 'o': 50, 'inning': 'Australia Inning 1'},
            {'r': 247, 'w': 5, 'o': 44.2, 'inning': 'India Inning 1'},
          ],
          'matchStarted': true,
          'matchEnded': false,
        },
        {
          'id': 'upcoming-1',
          'name': 'South Africa vs New Zealand, 2nd Test',
          'matchType': 'test',
          'status': 'Match starts at 10:00 local time',
          'venue': 'Newlands Cricket Ground, Cape Town',
          'date': '2026-12-14',
          'dateTimeGMT': '2026-12-14T08:00:00',
          'teams': ['South Africa', 'New Zealand'],
          'teamInfo': [
            {'name': 'South Africa', 'shortname': 'SA', 'img': ''},
            {'name': 'New Zealand', 'shortname': 'NZ', 'img': ''},
          ],
          'score': <Map<String, dynamic>>[],
          'matchStarted': false,
          'matchEnded': false,
        },
        {
          'id': 'done-1',
          'name': 'West Indies vs Bangladesh, 1st T20I',
          'matchType': 't20',
          'status': 'West Indies won by 7 wickets (with 11 balls remaining)',
          'venue': 'Kensington Oval, Bridgetown, Barbados',
          'date': '2026-12-12',
          'dateTimeGMT': '2026-12-12T18:00:00',
          'teams': ['West Indies', 'Bangladesh'],
          'teamInfo': [
            {'name': 'West Indies', 'shortname': 'WI', 'img': ''},
            {'name': 'Bangladesh', 'shortname': 'BAN', 'img': ''},
          ],
          'score': [
            {'r': 164, 'w': 8, 'o': 20, 'inning': 'Bangladesh Inning 1'},
            {'r': 168, 'w': 3, 'o': 18.1, 'inning': 'West Indies Inning 1'},
          ],
          'matchStarted': true,
          'matchEnded': true,
        },
      ],
    };

CricApiService _cricApi() => CricApiService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
            jsonEncode(_intlPayload()),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );

/// Always offline, so the "No internet" page can be laid out.
ConnectivityService _offlineService() => ConnectivityService(
      changes: const Stream<List<ConnectivityResult>>.empty(),
      check: () async => const [ConnectivityResult.none],
      probe: () async => false,
      confirmAfter: Duration.zero,
    );

// ---------------------------------------------------------------------------
// The screens.
// ---------------------------------------------------------------------------

class _Case {
  const _Case(
    this.name,
    this.build, {
    this.args,
    this.tournamentFormat = 'round_robin',
    this.myUmpire,
    this.offline = false,
    this.authReady = true,
  });

  final String name;
  final Widget Function() build;
  final Object? args;
  final String tournamentFormat;
  final Umpire? myUmpire;
  final bool offline;
  final bool authReady;
}

late IntlMatch _intlMatch;

List<_Case> _cases() => [
      _Case('splash', () => const SplashScreen(), authReady: false),
      _Case('login', () => const LoginScreen()),
      _Case('login, create account',
          () => const LoginScreen(createAccount: true)),
      _Case('profile setup', () => const ProfileSetupScreen()),
      _Case('main shell', () => const MainShell()),
      _Case('home', () => const HomeScreen()),
      _Case('my cricket', () => const MyCricketScreen()),
      _Case('career stats', () => const CareerStatsScreen()),
      _Case('menu', () => const MenuScreen()),
      _Case('create team', () => const CreateTeamScreen()),
      _Case('create match', () => const CreateMatchScreen()),
      _Case('toss', () => const TossScreen(), args: <String, dynamic>{
        'match': _match('m_sched', 'scheduled'),
        'matchId': 'm_sched',
      }),
      _Case('scoring dashboard', () => const ScoringDashboardScreen(),
          args: <String, dynamic>{'match': _match('m_live', 'live')}),
      _Case('live match', () => const LiveMatchScreen(), args: 'm_live'),
      _Case('finished match', () => const LiveMatchScreen(), args: 'm_done'),
      _Case('tournaments', () => const TournamentsScreen()),
      _Case('create tournament', () => const CreateTournamentScreen()),
      _Case('tournament, round robin', () => const TournamentDetailScreen(),
          args: 'tr1'),
      _Case('tournament, knockout', () => const TournamentDetailScreen(),
          args: 'tr1', tournamentFormat: 'knockout'),
      _Case('ground list', () => const GroundListScreen(city: 'Ahmedabad')),
      _Case('ground detail', () => const GroundDetailScreen(groundId: 'g1')),
      _Case('ground calendar', () => const GroundCalendarScreen(),
          args: _ground('g1')),
      _Case(
          'booking checkout',
          () => BookingCheckoutScreen(
                args: CheckoutArgs(
                  ground: _ground('g1'),
                  dateIso: '2026-12-28',
                  slotStart: '18:00',
                  slotEnd: '22:00',
                  amountPaise: 6000000,
                  platformFeePaise: 300000,
                  durationMinutes: 240,
                  hourlyRate: 15000,
                ),
              )),
      _Case(
          'booking success', () => const BookingSuccessScreen(bookingId: 'b1')),
      _Case('booking detail', () => const BookingDetailScreen(),
          args: _booking('b1')),
      _Case('booking detail, cancelled', () => const BookingDetailScreen(),
          args: _booking('b3', status: 'cancelled')),
      _Case('my bookings', () => const MyBookingsScreen()),
      _Case('leave review', () => const LeaveReviewScreen(),
          args: const LeaveReviewArgs(
            bookingId: 'b1',
            groundId: 'g1',
            groundName: 'Sardar Patel Stadium Practice Ground B',
          )),
      _Case('umpire list', () => const UmpireListScreen()),
      _Case('umpire detail', () => const UmpireDetailScreen(), args: _umpire()),
      _Case('umpire booking', () => const UmpireBookingScreen(),
          args: _umpire()),
      _Case('umpire dashboard', () => const UmpireDashboard(),
          myUmpire: _umpire()),
      _Case('umpire dashboard, pending', () => const UmpireDashboard(),
          myUmpire: _umpire(status: 'pending_verification', verified: false)),
      _Case('umpire dashboard, new', () => const UmpireDashboard()),
      _Case('umpire edit', () => const UmpireEditScreen(), args: _umpire()),
      _Case('umpire onboarding', () => const UmpireOnboardingScreen()),
      _Case('umpire requests', () => const UmpireBookingRequestsScreen()),
      _Case('owner dashboard', () => const OwnerDashboard()),
      _Case('owner create ground', () => const OwnerCreateGroundScreen()),
      _Case('owner edit ground',
          () => OwnerEditGroundScreen(ground: _ground('g1'))),
      _Case('owner calendar', () => const OwnerCalendarScreen(),
          args: _ground('g1')),
      _Case('owner earnings', () => const OwnerEarningsScreen()),
      _Case('admin verification', () => const AdminVerificationScreen()),
      _Case('language', () => const LanguageScreen()),
      _Case('international', () => InternationalScreen(service: _cricApi())),
      _Case('international, no key',
          () => InternationalScreen(service: CricApiService(apiKey: ''))),
      _Case('international match',
          () => IntlMatchDetailScreen(match: _intlMatch, service: _cricApi())),
      _Case('bootstrap error',
          () => const BootstrapErrorScreen(error: 'No Firebase App')),
      _Case('route fallback', () => const RouteFallbackScreen()),
      _Case('no internet', () => const RouteFallbackScreen(), offline: true),
    ];

Widget _app(_Case c) => MultiProvider(
      providers: [
        Provider<MatchService>(create: (_) => _Matches()),
        Provider<TeamService>(create: (_) => _Teams()),
        Provider<TournamentService>(
            create: (_) => _Tournaments(c.tournamentFormat)),
        Provider<NotificationService>(create: (_) => _Notifications()),
        Provider<GroundService>(create: (_) => _Grounds()),
        Provider<BookingService>(create: (_) => _Bookings()),
        Provider<AdminService>(create: (_) => _Admin()),
        Provider<StorageService>(create: (_) => _Storage()),
        Provider<UmpireService>(create: (_) => _Umpires(c.myUmpire)),
        Provider<ReviewService>(create: (_) => _Reviews()),
        Provider<PayoutService>(create: (_) => _Payouts()),
        Provider<PaymentService>(create: (_) => _Payments()),
        Provider<CricApiService>(create: (_) => _cricApi()),
        ChangeNotifierProvider<AuthProvider>(
            create: (_) => _FakeAuth(ready: c.authReady)),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        if (c.offline)
          ChangeNotifierProvider<ConnectivityService>(
            lazy: false,
            create: (_) => _offlineService()..start(),
          ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: c.offline
            ? (context, child) => NoInternetGate(child: child!)
            : null,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: RouteSettings(name: '/screen', arguments: c.args),
          builder: (_) => c.build(),
        ),
      ),
    );

// ---------------------------------------------------------------------------
// The harness.
// ---------------------------------------------------------------------------

Future<ByteData> _file(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

/// "A RenderFlex overflowed by 12 pixels on the right. (lib/…dart:123)"
String _describe(FlutterErrorDetails details) {
  final first = details.exceptionAsString().split('\n').first;
  final where = RegExp(r'lib/[\w/]+\.dart:\d+')
      .firstMatch(details.toString(minLevel: DiagnosticLevel.info));
  return where == null ? first : '$first (${where.group(0)})';
}

/// Lets streams deliver and animations move, without waiting for spinners
/// that never stop.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

String _slug(String text) =>
    text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['SCREEN_FIT_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('screen-fit-shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File('$dir/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    // The font the app ships, not the test font.
    final loader = FontLoader(AppTheme.fontFamily);
    final dir = Platform.environment['SCREEN_FIT_FONT_DIR'] ?? 'assets/fonts';
    final files = Directory(dir)
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ttf'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    expect(files, isNotEmpty, reason: 'no font files in $dir');
    for (final file in files) {
      loader.addFont(_file(file.path));
    }
    await loader.load();

    // Icons are drawn as empty boxes otherwise. Only matters for the PNGs.
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/'
        'MaterialIcons-Regular.otf');
    if (flutterRoot != null && icons.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(_file(icons.path))).load();
    }

    final matches = await _cricApi().currentMatches();
    _intlMatch = matches.first;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SplashScreen.resetForTest();

    // The scoring screen asks the connectivity plugin whether the phone is
    // online. There is no plugin in a test, so it is answered here: on Wi-Fi.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => <String>['wifi'],
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (call) async => null,
    );
  });

  testWidgets('the harness does catch a row that is too wide', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(
        body: Row(children: [
          Text('Ahmedabad Super Strikers vs Gandhinagar Royal Challengers'),
        ]),
      ),
    ));

    expect(tester.takeException(), isA<FlutterError>());
  });

  for (final c in _cases()) {
    for (final size in _sizes) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('${c.name} fits at $label', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final problems = <String>{};
        final previous = FlutterError.onError;
        FlutterError.onError = (details) => problems.add(_describe(details));
        addTearDown(() => FlutterError.onError = previous);

        await tester.pumpWidget(RepaintBoundary(
          key: const ValueKey('screen-fit-shot'),
          child: _app(c),
        ));
        await _settle(tester);
        await _shot(tester, '${_slug(c.name)}_$label');

        // Every tab, and every page of the bottom navigation.
        for (final type in [Tab, NavigationDestination]) {
          final count = find.byType(type).evaluate().length;
          for (var i = 0; i < count; i++) {
            await tester.tap(find.byType(type).at(i), warnIfMissed: false);
            await _settle(tester);
            await _shot(tester, '${_slug(c.name)}_${label}_tab${i + 1}');
          }
        }

        FlutterError.onError = previous;
        expect(problems, isEmpty,
            reason: '${c.name} at $label:\n  ${problems.join('\n  ')}');
      });
    }
  }
}
