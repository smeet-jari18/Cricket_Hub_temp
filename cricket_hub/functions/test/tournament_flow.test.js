'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const {
  buildCareerContributions,
  buildTournamentFixtures,
  careerStatsAfterMatch,
  isPlayableFixture,
  placeKnockoutWinner,
  recentMatchEntry,
  summarizeResult,
} = require('../domain');

const teams = (n) => Array.from({ length: n }, (_, i) => ({ id: `t${i + 1}`, name: `Team ${i + 1}` }));

function finishedMatch(overrides = {}) {
  return {
    status: 'completed',
    team_a_id: 't1',
    team_a_name: 'Lions',
    team_b_id: 't2',
    team_b_name: 'Tigers',
    innings: [
      {
        team_id: 't1', bowling_team_id: 't2', runs: 150, wickets: 6, max_wickets: 10, legal_balls: 120,
        batting: [{ name: 'Arjun Mehta', player_uid: 'u1', runs: 72, balls: 40, fours: 6, sixes: 4, out: true }],
        bowling: [{ name: 'Ravi', legal_balls: 24, runs_conceded: 30, wickets: 2 }],
      },
      {
        team_id: 't2', bowling_team_id: 't1', runs: 120, wickets: 10, max_wickets: 10, legal_balls: 110,
        batting: [{ name: 'Ravi', runs: 15, balls: 12, fours: 2, sixes: 0, out: true }],
        bowling: [{ name: 'Arjun Mehta', player_uid: 'u1', legal_balls: 24, runs_conceded: 18, wickets: 3 }],
      },
    ],
    ...overrides,
  };
}

test('round robin: every pair meets once and every fixture is playable', () => {
  const plan = buildTournamentFixtures('round_robin', teams(4));
  assert.equal(plan.fixtures.length, 6);
  assert.equal(plan.roundCount, 3);
  assert.equal(new Set(plan.fixtures.map((f) => f.id)).size, 6);
  const pairs = new Set(plan.fixtures.map((f) => [f.team_a_id, f.team_b_id].sort().join('-')));
  assert.equal(pairs.size, 6);
  assert.ok(plan.fixtures.every((f) => f.status === 'scheduled' && isPlayableFixture(f)));
  assert.equal(plan.fixtures[0].round_name, 'Round 1');
});

test('knockout with 5 teams: byes are not matches, later rounds wait for teams', () => {
  const plan = buildTournamentFixtures('knockout', teams(5));
  assert.equal(plan.roundCount, 3);
  assert.equal(plan.fixtures.length, 7);
  // n teams always need n - 1 real matches.
  assert.equal(plan.fixtures.filter(isPlayableFixture).length, 4);
  assert.equal(plan.fixtures.filter((f) => f.status === 'empty').length, 0);
  const final = plan.fixtures.find((f) => f.round_name === 'Final');
  assert.equal(final.status, 'awaiting_teams');
  assert.equal(final.next_fixture_id, null);
});

test('fewer than two teams is refused', () => {
  assert.throws(() => buildTournamentFixtures('round_robin', teams(1)), /at least two teams/);
  assert.throws(() => buildTournamentFixtures('knockout', []), /at least two teams/);
});

test('a knockout fixture is ready only when both teams are known', () => {
  const waiting = { status: 'awaiting_teams', team_a_id: null, team_b_id: null };
  const first = placeKnockoutWinner(waiting, 'team_a', { id: 't1', name: 'Lions' });
  assert.deepEqual(first, { team_a_id: 't1', team_a_name: 'Lions' });
  const second = placeKnockoutWinner({ ...waiting, ...first }, 'team_b', { id: 't2', name: 'Tigers' });
  assert.deepEqual(second, { team_b_id: 't2', team_b_name: 'Tigers', status: 'scheduled' });
});

test('result text uses team names, not ids', () => {
  const result = summarizeResult(finishedMatch());
  assert.deepEqual(result, {
    type: 'win', winnerTeamId: 't1', winnerTeamName: 'Lions', text: 'Lions won by 30 runs',
  });
});

test('abandoned and unfinished matches are no-results; equal scores are ties', () => {
  assert.equal(summarizeResult(finishedMatch({ status: 'abandoned' })).type, 'no_result');
  assert.equal(summarizeResult(finishedMatch({ status: 'abandoned' })).text, 'Match abandoned - no result');
  assert.equal(summarizeResult({ status: 'completed', innings: [] }).type, 'no_result');
  const tied = finishedMatch();
  tied.innings[1].runs = 150;
  assert.equal(summarizeResult(tied).type, 'tie');
});

test('career stats after a match: totals, averages and the recent list', () => {
  const match = finishedMatch();
  const result = summarizeResult(match);
  const arjun = buildCareerContributions(match).find((c) => c.player_uid === 'u1');
  const entry = recentMatchEntry(match, arjun, result, 'm1');
  assert.deepEqual(entry, { match_id: 'm1', opponent: 'vs Tigers', runs: 72, wickets: 3, result: 'Won' });

  const stats = careerStatsAfterMatch({}, arjun, entry);
  assert.equal(stats.matches_played, 1);
  assert.equal(stats.runs, 72);
  assert.equal(stats.fifties, 1);
  assert.equal(stats.wickets, 3);
  assert.equal(stats.high_score, 72);
  assert.equal(stats.best_bowling, '3/18');
  assert.equal(stats.batting_average, 72);
  assert.equal(stats.strike_rate, 180);
  assert.equal(stats.economy, 4.5);
  assert.equal(stats.recent_matches.length, 1);

  // A second match adds up; replaying the same match id does not duplicate
  // its line in the recent list.
  const again = careerStatsAfterMatch(stats, arjun, { ...entry, match_id: 'm2' });
  assert.equal(again.matches_played, 2);
  assert.equal(again.runs, 144);
  assert.deepEqual(again.recent_matches.map((e) => e.match_id), ['m2', 'm1']);
  const replay = careerStatsAfterMatch(again, arjun, { ...entry, match_id: 'm2' });
  assert.deepEqual(replay.recent_matches.map((e) => e.match_id), ['m2', 'm1']);
});

test('the losing side sees "Lost", the recent list is capped', () => {
  const match = finishedMatch();
  const result = summarizeResult(match);
  const ravi = buildCareerContributions(match).find((c) => c.display_name === 'Ravi');
  assert.equal(recentMatchEntry(match, ravi, result, 'm1').result, 'Lost');
  assert.equal(recentMatchEntry(match, ravi, result, 'm1').opponent, 'vs Lions');

  let stats = {};
  for (let i = 0; i < 14; i += 1) {
    stats = careerStatsAfterMatch(stats, ravi, recentMatchEntry(match, ravi, result, `m${i}`));
  }
  assert.equal(stats.recent_matches.length, 10);
  assert.equal(stats.recent_matches[0].match_id, 'm13');
});
