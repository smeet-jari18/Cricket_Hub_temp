import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the scorer's in-progress innings on the phone.
///
/// Firestore only stores the ball feed and the headline score; the full
/// scorecard (every batter's and bowler's figures, who is on strike, pending
/// prompts) lives in the scoring engine's memory. Without a local copy,
/// leaving the scoring screen - a back swipe, a phone call, the OS killing the
/// app - lost the innings and left the match LIVE forever.
abstract class ScoringSnapshotStore {
  Future<Map<String, dynamic>?> load(String matchId);
  Future<void> save(String matchId, Map<String, dynamic> snapshot);
  Future<void> clear(String matchId);
}

class PrefsScoringSnapshotStore implements ScoringSnapshotStore {
  const PrefsScoringSnapshotStore();

  static String _key(String matchId) => 'scoring_snapshot_$matchId';

  @override
  Future<Map<String, dynamic>?> load(String matchId) async {
    if (matchId.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(matchId));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      // A corrupt snapshot must never block scoring.
      return null;
    }
  }

  @override
  Future<void> save(String matchId, Map<String, dynamic> snapshot) async {
    if (matchId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(matchId), jsonEncode(snapshot));
    } catch (_) {
      // Best effort: scoring continues even if the disk write fails.
    }
  }

  @override
  Future<void> clear(String matchId) async {
    if (matchId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(matchId));
    } catch (_) {}
  }
}
