import 'package:flutter/foundation.dart';

import '../models/ball_event.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';
import '../services/scoring_snapshot_store.dart';
import 'scoring_engine.dart';

/// Bridges the local, immutable scoring engine to Firestore. The first innings
/// is persisted before the chase starts; match completion writes both innings
/// and a result in one document update for standings/stat aggregation.
///
/// Every change is also mirrored to a [ScoringSnapshotStore] on the phone, so
/// the scorer can leave the screen and pick the innings up again.
class ScoringProvider extends ChangeNotifier {
  static const int _sequenceStride = 100000;

  final CricketMatch match;
  final MatchService _matchService;
  final ScoringSnapshotStore? _store;
  late ScoringEngine engine;
  int _inningsNumber = 1;
  final List<Map<String, dynamic>> _completedInnings = [];
  bool _finished = false;

  /// [restored] is a snapshot previously produced by [toSnapshot] (see
  /// [ScoringSnapshotStore.load]); the innings continues from there.
  ScoringProvider(
    this.match,
    this._matchService, {
    ScoringSnapshotStore? store,
    Map<String, dynamic>? restored,
  }) : _store = store {
    engine = _newEngine(inningsNumber: 1);
    if (restored != null) _restore(restored);
  }

  void _restore(Map<String, dynamic> snapshot) {
    try {
      final innings = (snapshot['innings_number'] as num?)?.toInt() ?? 1;
      final rawState = snapshot['state'];
      if (rawState is! Map || (innings != 1 && innings != 2)) return;
      final completed = ((snapshot['completed_innings'] as List?) ?? const [])
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
      if (innings == 2 && completed.isEmpty) return;
      final state = ScoringState.fromJson(Map<String, dynamic>.from(rawState));
      _inningsNumber = innings;
      _completedInnings
        ..clear()
        ..addAll(completed);
      engine = ScoringEngine(state);
    } catch (_) {
      // Unreadable snapshot: start the innings fresh rather than crash.
      _inningsNumber = 1;
      _completedInnings.clear();
      engine = _newEngine(inningsNumber: 1);
    }
  }

  /// The whole in-progress match as plain JSON.
  Map<String, dynamic> toSnapshot() => {
        'innings_number': _inningsNumber,
        'completed_innings': _completedInnings,
        'state': engine.state.toJson(),
        'saved_at': DateTime.now().toUtc().toIso8601String(),
      };

  void _changed() {
    if (!_finished) _store?.save(match.id, toSnapshot());
    notifyListeners();
  }

  ScoringState get state => engine.state;
  bool get canUndo => engine.canUndo;
  String get matchId => match.id;
  int get inningsNumber => _inningsNumber;
  bool get isSecondInnings => _inningsNumber == 2;

  String get battingTeamId => _inningsNumber == 1
      ? match.battingTeamId
      : match.bowlingTeamId;

  String get bowlingTeamId => _inningsNumber == 1
      ? match.bowlingTeamId
      : match.battingTeamId;

  String _teamName(String teamId) => teamId == match.teamAId
      ? match.teamAName
      : teamId == match.teamBId
          ? match.teamBName
          : '';

  ScoringEngine _newEngine({required int inningsNumber, int? target}) {
    final battingId = inningsNumber == 1 ? match.battingTeamId : match.bowlingTeamId;
    final bowlingId = inningsNumber == 1 ? match.bowlingTeamId : match.battingTeamId;
    final state = ScoringState(
      battingTeamName: _teamName(battingId),
      bowlingTeamName: _teamName(bowlingId),
      totalOvers: match.totalOvers,
      maxWickets: 10,
      target: target,
    );
    return ScoringEngine(state);
  }

  String _canonicalName(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  String _linkedUidFor(String playerName) {
    final scorerName = match.scorerName.trim();
    if (match.scorerUid.isNotEmpty &&
        scorerName.isNotEmpty &&
        _canonicalName(playerName) == _canonicalName(scorerName)) {
      return match.scorerUid;
    }
    return '';
  }

  /// Builds a stable, server-readable innings snapshot from the same state
  /// shown to the scorer; no client-side tournament points are trusted.
  Map<String, dynamic> _snapshotInnings() {
    final current = engine.state;
    final battingName = _teamName(battingTeamId);
    final bowlingName = _teamName(bowlingTeamId);
    final batting = current.batsmen.values.map((player) => <String, dynamic>{
      'name': player.name,
      'player_uid': _linkedUidFor(player.name),
      'runs': player.runs,
      'balls': player.balls,
      'fours': player.fours,
      'sixes': player.sixes,
      'out': player.out,
      'how_out': player.howOut,
    }).toList();
    final bowling = current.bowlers.values.map((player) => <String, dynamic>{
      'name': player.name,
      'player_uid': _linkedUidFor(player.name),
      'legal_balls': player.legalBalls,
      'runs_conceded': player.runsConceded,
      'wickets': player.wickets,
    }).toList();
    return {
      'innings_number': _inningsNumber,
      'team_id': battingTeamId,
      'team_name': battingName,
      'bowling_team_id': bowlingTeamId,
      'bowling_team_name': bowlingName,
      'runs': current.totalRuns,
      'wickets': current.wickets,
      'max_wickets': current.maxWickets,
      'legal_balls': current.legalBalls,
      'overs_limit': current.totalOvers,
      'all_out': current.isAllOut,
      'ended_by_target': current.isTargetChased,
      'batting': batting,
      'bowling': bowling,
      'recorded_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  void _afterAction(
    ScoringState before, {
    required int runs,
    int batRuns = 0,
    int extraRuns = 0,
    String extraType = '',
    String wicketType = '',
  }) {
    final after = engine.state;
    if (after.nextSequence == before.nextSequence) return;

    final strikerUid = _linkedUidFor(before.striker);
    final bowlerUid = _linkedUidFor(before.currentBowler);
    // Whoever is newly `out` - on a run-out that can be the non-striker.
    var playerOut = '';
    if (wicketType.isNotEmpty) {
      playerOut = before.striker;
      for (final batter in after.batsmen.values) {
        if (batter.out && !(before.batsmen[batter.name]?.out ?? false)) {
          playerOut = batter.name;
          break;
        }
      }
    }
    final ball = BallEvent(
      sequence: ((_inningsNumber - 1) * _sequenceStride) + before.nextSequence,
      inningsNumber: _inningsNumber,
      overNumber: before.completedOvers,
      ballInOver: before.ballsThisOver + 1,
      runs: runs,
      batRuns: batRuns,
      extraRuns: extraRuns,
      scoreAfter: after.totalRuns,
      wicketsAfter: after.wickets,
      extraType: extraType,
      wicketType: wicketType,
      playerOut: playerOut,
      bowlerName: before.currentBowler,
      strikerName: before.striker,
      strikerUid: strikerUid,
      bowlerUid: bowlerUid,
    );

    _matchService
        .pushBall(
          matchId: match.id,
          ball: ball,
          totalRuns: after.totalRuns,
          totalWickets: after.wickets,
          legalBalls: after.legalBalls,
          battingTeamId: battingTeamId,
          strikerName: after.striker,
          nonStrikerName: after.nonStriker,
          bowlerName: after.currentBowler,
        )
        .catchError((_) {});
    _changed();
  }

  void recordRuns(int runs) {
    final before = engine.state;
    engine.recordRuns(runs);
    _afterAction(before, runs: runs, batRuns: runs);
  }

  void recordWide({int additional = 0}) {
    final before = engine.state;
    engine.recordWide(additional: additional);
    _afterAction(
      before,
      runs: 1 + additional,
      extraRuns: 1 + additional,
      extraType: 'wide',
    );
  }

  void recordNoBall({int batRuns = 0}) {
    final before = engine.state;
    engine.recordNoBall(batRuns: batRuns);
    _afterAction(
      before,
      runs: 1 + batRuns,
      batRuns: batRuns,
      extraRuns: 1,
      extraType: 'no_ball',
    );
  }

  void recordBye(int runs) {
    final before = engine.state;
    engine.recordBye(runs);
    _afterAction(before, runs: runs, extraRuns: runs, extraType: 'bye');
  }

  void recordLegBye(int runs) {
    final before = engine.state;
    engine.recordLegBye(runs);
    _afterAction(before, runs: runs, extraRuns: runs, extraType: 'leg_bye');
  }

  /// [nonStrikerOut] only applies to a run-out at the bowler's end.
  void recordWicket({required String type, bool nonStrikerOut = false}) {
    final before = engine.state;
    final normalized = type.trim().toLowerCase();
    final creditBowler = normalized != 'run out' &&
        normalized != 'retired hurt' &&
        normalized != 'obstructing the field';
    engine.recordWicket(
      type: type,
      creditBowler: creditBowler,
      nonStrikerOut: nonStrikerOut && normalized == 'run out',
    );
    _afterAction(before, runs: 0, wicketType: type);
  }

  void undo() {
    if (!engine.canUndo) return;
    engine.undo();
    final current = engine.state;
    final sequence = ((_inningsNumber - 1) * _sequenceStride) + current.nextSequence;
    _matchService
        .undoLastBall(
          matchId: match.id,
          sequence: sequence,
          totalRuns: current.totalRuns,
          totalWickets: current.wickets,
          legalBalls: current.legalBalls,
          battingTeamId: battingTeamId,
          strikerName: current.striker,
          nonStrikerName: current.nonStriker,
          bowlerName: current.currentBowler,
          inningsNumber: _inningsNumber,
        )
        .catchError((_) {});
    _changed();
  }

  /// Why [name] cannot bat / bowl next; `null` when it is fine.
  NameIssue? batterIssue(String name) => engine.batterIssue(name);
  NameIssue? bowlerIssue(String name) => engine.bowlerIssue(name);

  /// Names both openers and the opening bowler in one go. Returns `false`
  /// and changes nothing unless all three are valid.
  bool startInnings({
    required String striker,
    required String nonStriker,
    required String bowler,
  }) {
    if (engine.batterIssue(striker) != null ||
        engine.batterIssue(nonStriker) != null ||
        engine.bowlerIssue(bowler) != null ||
        ScoringEngine.nameKey(striker) == ScoringEngine.nameKey(nonStriker)) {
      return false;
    }
    engine.setOpener(striker);
    engine.setSecondOpener(nonStriker);
    engine.setBowler(bowler);
    _changed();
    return true;
  }

  bool setBowler(String name) {
    final accepted = engine.setBowler(name);
    if (accepted) _changed();
    return accepted;
  }

  /// Returns `true` when the engine accepted the batter. On `false` the
  /// innings is untouched (still `pendingNewBatsman`) so the scoring screen
  /// can keep the dialog open and show what went wrong.
  bool confirmNewBatsman(String name) {
    final accepted = engine.confirmNewBatsman(name);
    if (accepted) _changed();
    return accepted;
  }

  Future<void> startSecondInnings() async {
    if (_inningsNumber != 1 || !engine.state.isInningsComplete) {
      throw StateError('The first innings must be complete before the chase.');
    }
    final firstInnings = _snapshotInnings();
    _completedInnings
      ..clear()
      ..add(firstInnings);
    _matchService
        .saveInningsProgress(
          matchId: match.id,
          innings: List<Map<String, dynamic>>.from(_completedInnings),
          currentInningsNumber: 2,
          battingTeamId: match.bowlingTeamId,
        )
        .catchError((_) {});
    _inningsNumber = 2;
    engine = _newEngine(
      inningsNumber: 2,
      target: (firstInnings['runs'] as int) + 1,
    );
    _changed();
  }

  /// Stop the match without a result (rain, bad light, a team walked off...).
  /// The scorecard so far is kept on the match document.
  Future<void> abandonMatch() async {
    final innings = [
      ..._completedInnings,
      if (engine.state.batsmen.isNotEmpty) _snapshotInnings(),
    ];
    _finished = true;
    await _store?.clear(match.id);
    await _matchService.abandonMatch(matchId: match.id, innings: innings);
  }

  /// Finish the second innings and persist the authoritative result payload.
  Future<void> endMatch() async {
    if (_inningsNumber != 2 || !engine.state.isInningsComplete) {
      throw StateError('Complete both innings before ending the match.');
    }
    final secondInnings = _snapshotInnings();
    final innings = [..._completedInnings, secondInnings];
    final first = innings.first;
    final second = innings.last;
    final firstRuns = first['runs'] as int;
    final secondRuns = second['runs'] as int;

    String? winnerTeamId;
    String resultType;
    String resultText;
    if (firstRuns == secondRuns) {
      resultType = 'tie';
      resultText = 'Match tied';
    } else if (secondRuns > firstRuns) {
      winnerTeamId = battingTeamId;
      resultType = 'win';
      final remaining = (second['max_wickets'] as int) - (second['wickets'] as int);
      resultText = '${_teamName(winnerTeamId)} won by $remaining wicket${remaining == 1 ? '' : 's'}';
    } else {
      winnerTeamId = match.battingTeamId;
      resultType = 'win';
      final margin = firstRuns - secondRuns;
      resultText = '${_teamName(winnerTeamId)} won by $margin run${margin == 1 ? '' : 's'}';
    }

    final current = engine.state;
    _finished = true;
    await _store?.clear(match.id);
    _matchService
        .completeMatch(
          matchId: match.id,
          innings: innings,
          runs: current.totalRuns,
          wickets: current.wickets,
          legalBalls: current.legalBalls,
          battingTeamId: battingTeamId,
          winnerTeamId: winnerTeamId,
          resultType: resultType,
          resultText: resultText,
        )
        .catchError((_) {});
  }
}
