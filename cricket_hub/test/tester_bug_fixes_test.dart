import 'package:cricket_hub/providers/scoring_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression cover for the scoring bugs found in the tester pass
/// (report ids B1, M1, M6, M10, M11, N7).

ScoringEngine _engine({int overs = 5, int wickets = 10, int? target}) {
  return ScoringEngine(ScoringState(
    battingTeamName: 'Lions',
    bowlingTeamName: 'Strikers',
    totalOvers: overs,
    maxWickets: wickets,
    target: target,
  ));
}

ScoringEngine _ready({int overs = 5, int? target}) {
  final e = _engine(overs: overs, target: target);
  e.setOpener('Rohit');
  e.setSecondOpener('Virat');
  e.setBowler('Bumrah');
  return e;
}

void main() {
  group('B1 - wicket on the last ball of an over', () {
    test('new batter takes the dismissed end; survivor is on strike', () {
      final e = _ready();
      for (var i = 0; i < 5; i++) {
        e.recordRuns(0);
      }
      e.recordWicket(type: 'bowled'); // Rohit out on ball 6

      expect(e.state.batsmen['Rohit']!.out, isTrue);
      expect(e.state.striker, 'Virat',
          reason: 'ends swap at the over end, so the survivor faces next');

      expect(e.confirmNewBatsman('Hardik'), isTrue);
      expect(e.state.striker, 'Virat');
      expect(e.state.nonStriker, 'Hardik',
          reason: 'the new batter replaces the dismissed one');
      expect(e.state.pendingNewBowler, isTrue);

      expect(e.setBowler('Siraj'), isTrue);
      e.recordRuns(1); // Virat takes a single -> Hardik on strike
      expect(e.state.striker, 'Hardik');
      expect(e.state.batsmen[e.state.striker]!.out, isFalse);

      // The innings must keep going - this is the ball that used to freeze.
      final before = e.state.totalRuns;
      e.recordRuns(4);
      expect(e.state.totalRuns, before + 4);
      expect(e.state.batsmen['Hardik']!.runs, 4);
      expect(e.state.batsmen['Rohit']!.runs, 0,
          reason: 'a dismissed batter must never score again');
    });

    test('mid-over wicket still puts the new batter on strike', () {
      final e = _ready();
      e.recordWicket(type: 'caught');
      expect(e.confirmNewBatsman('Hardik'), isTrue);
      expect(e.state.striker, 'Hardik');
      expect(e.state.nonStriker, 'Virat');
    });
  });

  group('M1 / M6 - player names', () {
    test('openers must be two different people (case/space-insensitive)', () {
      final e = _engine();
      expect(e.setOpener('  Rohit  Sharma '), isTrue);
      expect(e.state.striker, 'Rohit Sharma');
      expect(e.setSecondOpener('rohit sharma'), isFalse);
      expect(e.batterIssue('ROHIT SHARMA'), NameIssue.duplicate);
      expect(e.batterIssue('   '), NameIssue.empty);
      expect(e.state.nonStriker, isEmpty);
    });

    test('a dismissed batter cannot come back with different casing', () {
      final e = _ready();
      e.recordWicket(type: 'bowled'); // Rohit out
      expect(e.confirmNewBatsman('rohit'), isFalse);
      expect(e.confirmNewBatsman('ROHIT '), isFalse);
      expect(e.confirmNewBatsman('virat'), isFalse);
      expect(e.state.pendingNewBatsman, isTrue);
      expect(e.confirmNewBatsman('Hardik'), isTrue);
    });
  });

  group('M10 - extras limits', () {
    test('absurd wide / no-ball / bye values are refused', () {
      final e = _ready();
      e.recordWide(additional: 999);
      e.recordWide(additional: -1);
      e.recordNoBall(batRuns: 7);
      e.recordBye(0);
      e.recordLegBye(7);
      expect(e.state.totalRuns, 0);
      expect(e.state.nextSequence, 1);

      e.recordWide(additional: 4); // wide that runs away to the boundary
      expect(e.state.totalRuns, 5);
      expect(e.state.legalBalls, 0);
    });
  });

  group('M11 - bowlers and run-outs', () {
    test('the same bowler cannot bowl two overs in a row', () {
      final e = _ready();
      for (var i = 0; i < 6; i++) {
        e.recordRuns(0);
      }
      expect(e.state.pendingNewBowler, isTrue);
      expect(e.bowlerIssue('bumrah'), NameIssue.sameAsLastOver);
      expect(e.setBowler('Bumrah'), isFalse);
      expect(e.state.pendingNewBowler, isTrue);

      expect(e.setBowler('Siraj'), isTrue);
      for (var i = 0; i < 6; i++) {
        e.recordRuns(0);
      }
      // ...but may come back for the over after that, on the same card.
      expect(e.setBowler('bumrah'), isTrue);
      expect(e.state.currentBowler, 'Bumrah');
      expect(e.state.bowlers.length, 2);
    });

    test('run-out can dismiss the non-striker', () {
      final e = _ready();
      e.recordWicket(
          type: 'run out', creditBowler: false, nonStrikerOut: true);

      expect(e.state.batsmen['Virat']!.out, isTrue);
      expect(e.state.batsmen['Rohit']!.out, isFalse);
      expect(e.state.batsmen['Rohit']!.balls, 1,
          reason: 'the striker still faced the ball');
      expect(e.state.bowlers['Bumrah']!.wickets, 0);

      expect(e.confirmNewBatsman('Hardik'), isTrue);
      expect(e.state.striker, 'Rohit');
      expect(e.state.nonStriker, 'Hardik');
    });
  });

  group('N7 - the winning ball', () {
    test('is counted in the overs and never shows a negative need', () {
      final e = _ready(target: 3);
      e.recordRuns(1);
      e.recordRuns(6); // wins with 4 to spare
      expect(e.state.isTargetChased, isTrue);
      expect(e.state.oversDisplay, '0.2');
      expect(e.state.legalBalls, 2);
      expect(e.state.runsNeeded, 0);
      expect(e.state.pendingNewBowler, isFalse);
    });

    test('winning on the last ball of an over reads n.0', () {
      final e = _ready(target: 7);
      for (var i = 0; i < 5; i++) {
        e.recordRuns(1);
      }
      e.recordRuns(2);
      expect(e.state.isTargetChased, isTrue);
      expect(e.state.oversDisplay, '1.0');
      expect(e.state.pendingNewBowler, isFalse);
    });
  });
}
