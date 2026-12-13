import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../models/match_model.dart';
import '../../providers/scoring_engine.dart';
import '../../providers/scoring_provider.dart';
import '../../services/connectivity_service.dart';
import '../../services/match_service.dart';
import '../../services/scoring_snapshot_store.dart';
import '../home/main_shell.dart';
import 'live_match_screen.dart';
import '../../widgets/over_strip.dart';
import '../../widgets/score_button.dart';
import '../../l10n/generated/app_localizations.dart';

/// THE MOST CRITICAL SCREEN (UI/UX doc Screen 2).
/// Top 45% = context (score, batsmen, bowler)
/// Bottom 55% = big thumb-friendly action pad.
/// Fully usable offline — an "offline" banner shows sync status.
class ScoringDashboardScreen extends StatefulWidget {
  const ScoringDashboardScreen({super.key});

  static const String route = '/scoring';

  @override
  State<ScoringDashboardScreen> createState() => _ScoringDashboardScreenState();
}

class _ScoringDashboardScreenState extends State<ScoringDashboardScreen> {
  bool _offline = false;
  bool _setupShown = false;
  int? _completionDialogForInnings;
  // The batter/bowler dialogs now stay open until a VALID name is entered, so
  // a rebuild must not open a duplicate dialog on top of them.
  bool _batsmanDialogOpen = false;
  bool _bowlerDialogOpen = false;
  bool _leaveDialogOpen = false;
  // Set once the scorer has chosen to leave, so no prompt re-opens on the way
  // out.
  bool _leaving = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  // Scoring keeps working offline (writes queue and sync later), so this
  // screen opts out of the app-wide "No internet" page and shows its own
  // banner instead.
  ConnectivityService? _internet;

  // Built once (after the saved innings, if any, has been read from disk) -
  // not inside build(), where a rebuild could silently start a new scorecard.
  ScoringProvider? _scoring;
  bool _loadStarted = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _listenConnectivity();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    _internet = context.read<ConnectivityService?>()?..allowOffline(this);
    _loadScoring();
  }

  CricketMatch? get _matchArg {
    final args = ModalRoute.of(context)?.settings.arguments;
    return args is Map ? args['match'] as CricketMatch? : null;
  }

  Future<void> _loadScoring() async {
    final match = _matchArg;
    if (match == null) {
      setState(() => _loaded = true);
      return;
    }
    final matchService = context.read<MatchService>();
    const store = PrefsScoringSnapshotStore();
    final restored = await store.load(match.id);
    if (!mounted) return;
    setState(() {
      _scoring = ScoringProvider(
        match,
        matchService,
        store: store,
        restored: restored,
      );
      _loaded = true;
    });
  }

  Future<void> _listenConnectivity() async {
    final connectivity = Connectivity();
    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
      _updateConnectivity,
    );

    // Read the initial state too; the stream may not emit until it changes.
    try {
      _updateConnectivity(await connectivity.checkConnectivity());
    } catch (_) {
      // Connectivity is only an indicator; Firestore remains authoritative.
    }
  }

  void _updateConnectivity(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.contains(ConnectivityResult.none);
    if (mounted && offline != _offline) {
      setState(() => _offline = offline);
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _internet?.requireOnline(this);
    _scoring?.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(MainShell.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final scoringProvider = _scoring;
    if (scoringProvider == null) {
      // Reached without a match (e.g. the browser tab was refreshed).
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.match_not_found),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _goHome, child: Text(l10n.backToHome)),
            ],
          ),
        ),
      );
    }

    return ChangeNotifierProvider<ScoringProvider>.value(
      value: scoringProvider,
      child: Consumer<ScoringProvider>(
        builder: (context, scoring, _) {
          final s = scoring.state;

          _maybeShowDialogs(context, scoring, s);

          // Back never silently throws the scorecard away: the scorer chooses
          // between pausing (resume later) and abandoning the match.
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _confirmLeave(scoring);
            },
            child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.battingTeamLabel(s.battingTeamName)),
              actions: [
                // UNDO — prominent & frictionless (UI/UX principle 3)
                TextButton.icon(
                  onPressed: scoring.canUndo ? () => scoring.undo() : null,
                  icon: const Icon(Icons.undo, color: AppTheme.accentText),
                  label: Text(l10n.undo,
                      style: const TextStyle(color: AppTheme.accentText)),
                ),
              ],
            ),
            body: Column(
              children: [
                // ---- offline banner (UI/UX Guidelines §5) ----
                if (_offline)
                  Container(
                    width: double.infinity,
                    color: AppTheme.accent,
                    padding: const EdgeInsets.all(6),
                    child: Text(
                      l10n.you_are_offline_scoring_continues_syncs,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),

                _ContextBlock(s: s),

                const Divider(height: 1),

                // ---- ACTION PAD (bottom 55%) ----
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              ScoreButton(label: '0', onTap: () => scoring.recordRuns(0)),
                              const SizedBox(width: 8),
                              ScoreButton(label: '1', onTap: () => scoring.recordRuns(1)),
                              const SizedBox(width: 8),
                              ScoreButton(label: '2', onTap: () => scoring.recordRuns(2)),
                              const SizedBox(width: 8),
                              ScoreButton(label: '3', onTap: () => scoring.recordRuns(3)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            children: [
                              ScoreButton(
                                  label: '4',
                                  color: AppTheme.boundaryFour,
                                  textColor: AppTheme.textPrimary,
                                  onTap: () => scoring.recordRuns(4)),
                              const SizedBox(width: 8),
                              ScoreButton(
                                  label: '6',
                                  color: AppTheme.boundarySix,
                                  onTap: () => scoring.recordRuns(6)),
                              const SizedBox(width: 8),
                              ScoreButton(
                                  label: 'WD',
                                  onTap: () => _askWideRuns(scoring)),
                              const SizedBox(width: 8),
                              ScoreButton(
                                  label: 'NB',
                                  onTap: () => _askNoBallRuns(scoring)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            children: [
                              ScoreButton(
                                  label: 'B',
                                  onTap: () => _askByeRuns(scoring, false)),
                              const SizedBox(width: 8),
                              ScoreButton(
                                  label: 'LB',
                                  onTap: () => _askByeRuns(scoring, true)),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: l10n.wicket,
                                color: AppTheme.danger,
                                textColor: Colors.white,
                                flex: 2,
                                onTap: () => _askWicketType(scoring),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }

  // ================= LEAVING =================

  /// Wraps a must-answer dialog so the system back button asks "leave
  /// scoring?" instead of dismissing the prompt and stranding the innings.
  Widget _guarded(ScoringProvider scoring, Widget dialog) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(scoring);
      },
      child: dialog,
    );
  }

  Future<void> _confirmLeave(ScoringProvider scoring) async {
    if (_leaveDialogOpen || _leaving) return;
    _leaveDialogOpen = true;
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.scoringLeaveTitle),
        content: Text(l10n.scoringLeaveBody),
        actionsAlignment: MainAxisAlignment.end,
        actionsOverflowButtonSpacing: 4,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'abandon'),
            child: Text(l10n.scoringAbandon,
                style: const TextStyle(color: AppTheme.danger)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'pause'),
            child: Text(l10n.scoringPauseLeave),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, 'stay'),
            child: Text(l10n.scoringKeepScoring),
          ),
        ],
      ),
    );
    _leaveDialogOpen = false;
    if (!mounted) return;

    if (choice == 'pause') {
      // The snapshot store already has every ball; nothing more to save.
      _leaving = true;
      final matchId = scoring.matchId;
      final navigator = Navigator.of(context);
      navigator.pushNamedAndRemoveUntil(MainShell.route, (_) => false);
      navigator.pushNamed(LiveMatchScreen.route, arguments: matchId);
    } else if (choice == 'abandon') {
      await _abandon(scoring);
    }
  }

  Future<void> _abandon(ScoringProvider scoring) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.scoringAbandonConfirmTitle),
        content: Text(l10n.scoringAbandonConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.scoringAbandon),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      _leaving = true;
      await scoring.abandonMatch();
      if (!mounted) return;
      _goHome();
      messenger.showSnackBar(SnackBar(content: Text(l10n.matchAbandonedSnack)));
    } catch (error) {
      _leaving = false;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errCouldNotAbandon('$error'))),
      );
    }
  }

  // ================= DIALOGS =================

  /// Show opener setup once, then wicket/bowler dialogs as the engine asks.
  void _maybeShowDialogs(
      BuildContext context, ScoringProvider scoring, ScoringState s) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted || _leaving) return;

      if (!_setupShown && s.batsmen.isEmpty) {
        _setupShown = true;
        _showOpenersDialog(context, scoring);
      } else if (s.isInningsComplete &&
          _completionDialogForInnings != scoring.inningsNumber) {
        _completionDialogForInnings = scoring.inningsNumber;
        _showInningsCompleteDialog(context, scoring, s);
      } else if (s.isInningsComplete) {
        // Nothing else to ask once the innings is over.
      } else if (s.pendingNewBatsman && !_batsmanDialogOpen) {
        _showNewBatsmanDialog(context, scoring);
      } else if (s.pendingNewBowler &&
          !s.pendingNewBatsman &&
          !_bowlerDialogOpen) {
        _showNewBowlerDialog(context, scoring);
      }
    });
  }

  String _batterIssueText(AppLocalizations l10n, NameIssue issue, String name) {
    switch (issue) {
      case NameIssue.empty:
        return l10n.scoringEnterBatterName;
      case NameIssue.duplicate:
      case NameIssue.sameAsLastOver:
        return l10n.scoringBatterDuplicate(ScoringEngine.cleanName(name));
    }
  }

  String _bowlerIssueText(AppLocalizations l10n, NameIssue issue, String name) {
    switch (issue) {
      case NameIssue.sameAsLastOver:
        return l10n.scoringBowlerConsecutive(ScoringEngine.cleanName(name));
      case NameIssue.empty:
      case NameIssue.duplicate:
        return l10n.scoringEnterBowlerName;
    }
  }

  void _showOpenersDialog(BuildContext context, ScoringProvider scoring) {
    final l10n = AppLocalizations.of(context);
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    final c3 = TextEditingController();
    String? e1, e2, e3;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          void submit() {
            // All three are required, and the two openers must be different
            // people - say so instead of doing nothing.
            final i1 = scoring.batterIssue(c1.text);
            var i2 = scoring.batterIssue(c2.text);
            final i3 = scoring.bowlerIssue(c3.text);
            String? sameError;
            if (i1 == null &&
                i2 == null &&
                ScoringEngine.nameKey(c1.text) ==
                    ScoringEngine.nameKey(c2.text)) {
              sameError = l10n.scoringOpenersSame;
              i2 = NameIssue.duplicate;
            }
            setDialogState(() {
              e1 = i1 == null ? null : _batterIssueText(l10n, i1, c1.text);
              e2 = sameError ??
                  (i2 == null ? null : _batterIssueText(l10n, i2, c2.text));
              e3 = i3 == null ? null : _bowlerIssueText(l10n, i3, c3.text);
            });
            if (i1 != null || i2 != null || i3 != null) return;
            if (!scoring.startInnings(
              striker: c1.text,
              nonStriker: c2.text,
              bowler: c3.text,
            )) {
              return;
            }
            Navigator.pop(dialogContext);
          }

          return _guarded(
            scoring,
            AlertDialog(
              title: Text(l10n.match_setup),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                        controller: c1,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                            hintText: l10n.striker_name,
                            errorText: e1,
                            errorMaxLines: 3)),
                    const SizedBox(height: 12),
                    TextField(
                        controller: c2,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                            hintText: l10n.non_striker_name,
                            errorText: e2,
                            errorMaxLines: 3)),
                    const SizedBox(height: 12),
                    TextField(
                        controller: c3,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                            hintText: l10n.opening_bowler,
                            errorText: e3,
                            errorMaxLines: 3)),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submit,
                  child: Text(l10n.letsPlay),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showNewBatsmanDialog(BuildContext context, ScoringProvider scoring) {
    final l10n = AppLocalizations.of(context);
    final c = TextEditingController();
    String? error;
    _batsmanDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => _guarded(
          scoring,
          AlertDialog(
          title: Text(l10n.wicket_next_batter),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: c,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: l10n.new_batter_name,
                  errorText: error,
                  // The message names the player, so it must be allowed to
                  // wrap instead of being cut off with "…".
                  errorMaxLines: 3,
                ),
                onSubmitted: (_) => _sendInNewBatsman(
                    scoring, dialogContext, c, (e) => setDialogState(() => error = e)),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.batterAlreadyUsed,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => _sendInNewBatsman(
                  scoring, dialogContext, c, (e) => setDialogState(() => error = e)),
              child: Text(l10n.send_in),
            ),
          ],
          ),
        ),
      ),
    ).whenComplete(() => _batsmanDialogOpen = false);
  }

  /// Shared by the "Send in" button and the keyboard's submit action.
  /// Keeps the dialog open (with an inline error) when the name is rejected,
  /// so the scorer must give a valid name instead of the engine silently
  /// sending a dismissed batter back in.
  void _sendInNewBatsman(
    ScoringProvider scoring,
    BuildContext dialogContext,
    TextEditingController c,
    void Function(String?) setError,
  ) {
    final l10n = AppLocalizations.of(context);
    final issue = scoring.batterIssue(c.text);
    if (issue != null) {
      setError(_batterIssueText(l10n, issue, c.text));
      return;
    }
    if (!scoring.confirmNewBatsman(c.text)) {
      setError(_batterIssueText(l10n, NameIssue.duplicate, c.text));
      return;
    }
    setError(null);
    Navigator.pop(dialogContext);
  }

  void _showNewBowlerDialog(BuildContext context, ScoringProvider scoring) {
    final l10n = AppLocalizations.of(context);
    final c = TextEditingController();
    String? error;
    _bowlerDialogOpen = true;
    // Quick-pick: bowlers who already bowled - except the one who has just
    // finished the over, who may not bowl the next one.
    final existing = scoring.state.bowlers.keys
        .where((k) => k.isNotEmpty && scoring.bowlerIssue(k) == null)
        .toList();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          void submit() {
            final issue = scoring.bowlerIssue(c.text);
            if (issue != null || !scoring.setBowler(c.text)) {
              setDialogState(() => error = _bowlerIssueText(
                  l10n, issue ?? NameIssue.empty, c.text));
              return;
            }
            Navigator.pop(dialogContext);
          }

          return _guarded(
            scoring,
            AlertDialog(
              title: Text(l10n.over_complete_next_bowler),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (existing.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        children: existing
                            .map((name) => ActionChip(
                                  label: Text(name),
                                  onPressed: () {
                                    if (scoring.setBowler(name)) {
                                      Navigator.pop(dialogContext);
                                    }
                                  },
                                ))
                            .toList(),
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: c,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (_) => submit(),
                      decoration: InputDecoration(
                        hintText: existing.isEmpty
                            ? l10n.scoringBowlerNameHint
                            : l10n.or_type_a_new_bowler,
                        errorText: error,
                        errorMaxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submit,
                  child: Text(l10n.continueLabel),
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() => _bowlerDialogOpen = false);
  }

  void _showInningsCompleteDialog(
      BuildContext context, ScoringProvider scoring, ScoringState s) {
    final l10n = AppLocalizations.of(context);
    final firstInnings = scoring.inningsNumber == 1;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _guarded(
        scoring,
        AlertDialog(
        title: Text(firstInnings
            ? l10n.scoringFirstInningsComplete
            : l10n.scoringMatchComplete),
        content: Text(
          '${l10n.scoringInningsLine(s.battingTeamName, s.totalRuns, s.wickets, s.oversDisplay)}\n\n'
          '${firstInnings ? l10n.scoringSetTargetBody(s.totalRuns + 1) : l10n.scoringPublishResultBody}',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                if (firstInnings) {
                  await scoring.startSecondInnings();
                  // The dialog's own context is what gets used below, so it
                  // needs its own guard (plus State.mounted for setState).
                  if (!mounted || !dialogContext.mounted) return;
                  setState(() {
                    _setupShown = false;
                    _completionDialogForInnings = null;
                  });
                  Navigator.pop(dialogContext);
                } else {
                  await scoring.endMatch();
                  if (!context.mounted) return;
                  // Straight to the finished scorecard, with Home (not the
                  // login screen) underneath it.
                  _leaving = true;
                  final matchId = scoring.matchId;
                  final navigator = Navigator.of(context);
                  navigator.pushNamedAndRemoveUntil(
                      MainShell.route, (_) => false);
                  navigator.pushNamed(LiveMatchScreen.route,
                      arguments: matchId);
                }
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.errCouldNotSaveInnings('$error'))),
                );
              }
            },
            child: Text(firstInnings
                ? l10n.scoringStartSecondInnings
                : l10n.scoringSaveFinish),
          ),
        ],
        ),
      ),
    );
  }

  // ---- small prompts for extras ----
  //
  // One tap on a number instead of a free-text field: nothing to mistype, and
  // values the engine would refuse (999 wides, 0 byes) cannot be entered.

  Future<void> _askWideRuns(ScoringProvider scoring) async {
    final l10n = AppLocalizations.of(context);
    final runs = await _pickRuns(l10n.scoringWideTitle,
        min: 0, max: DeliveryLimits.maxWideExtras);
    if (runs != null) scoring.recordWide(additional: runs);
  }

  Future<void> _askNoBallRuns(ScoringProvider scoring) async {
    final l10n = AppLocalizations.of(context);
    final runs = await _pickRuns(l10n.scoringNoBallTitle,
        min: 0, max: DeliveryLimits.maxBatRuns);
    if (runs != null) scoring.recordNoBall(batRuns: runs);
  }

  Future<void> _askByeRuns(ScoringProvider scoring, bool isLegBye) async {
    final l10n = AppLocalizations.of(context);
    final runs = await _pickRuns(
        isLegBye ? l10n.scoringLegByeTitle : l10n.scoringByeTitle,
        min: DeliveryLimits.minByes,
        max: DeliveryLimits.maxByes);
    if (runs == null) return;
    if (isLegBye) {
      scoring.recordLegBye(runs);
    } else {
      scoring.recordBye(runs);
    }
  }

  Future<int?> _pickRuns(String title, {required int min, required int max}) {
    final l10n = AppLocalizations.of(context);
    return showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var runs = min; runs <= max; runs++)
              SizedBox(
                width: 56,
                height: 48,
                child: OutlinedButton(
                  key: ValueKey('extra-runs-$runs'),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => Navigator.pop(dialogContext, runs),
                  child: Text('$runs',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _askWicketType(ScoringProvider scoring) async {
    final l10n = AppLocalizations.of(context);
    // The stored value stays English (it is data shared by every language);
    // only the label is translated.
    final types = <String, String>{
      'bowled': l10n.wicketBowled,
      'caught': l10n.wicketCaught,
      'lbw': l10n.wicketLbw,
      'run out': l10n.wicketRunOut,
      'stumped': l10n.wicketStumped,
      'hit wicket': l10n.wicketHitWicket,
    };
    final type = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.how_was_the_batter_out),
        children: types.entries
            .map((t) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, t.key),
                  child: Text(t.value,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                ))
            .toList(),
      ),
    );
    if (type == null || !mounted) return;

    var nonStrikerOut = false;
    if (type == 'run out') {
      // Either batter can be run out - ask instead of assuming the striker.
      final s = scoring.state;
      final who = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: Text(l10n.scoringWhoIsOut),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('${s.striker} · ${l10n.scoringStrikerLabel}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text('${s.nonStriker} · ${l10n.scoringNonStrikerLabel}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      );
      if (who == null) return;
      nonStrikerOut = who;
    }
    scoring.recordWicket(type: type, nonStrikerOut: nonStrikerOut);
  }
}

/// Compact score, players and over tracker above the action pad.
class _ContextBlock extends StatelessWidget {
  final ScoringState s;

  const _ContextBlock({required this.s});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bowler = s.bowlers[s.currentBowler];

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.battingTeamName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${s.totalRuns}/${s.wickets}',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 34,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.scoringOversCrr(s.oversDisplay, s.crr),
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (s.target != null)
                  Container(
                    constraints: const BoxConstraints(minWidth: 94),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.target,
                          style: const TextStyle(
                            color: AppTheme.accentText,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.65,
                          ),
                        ),
                        Text(
                          '${s.target}',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.needRuns(s.runsNeeded),
                          style: const TextStyle(
                            color: AppTheme.accentText,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.circle, size: 7, color: AppTheme.primary),
                        const SizedBox(width: 6),
                        Text(
                          l10n.innings_1,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 9),
              child: Divider(height: 1),
            ),
            _BatterLine(
              name: s.striker,
              stats: s.batsmen[s.striker],
              onStrike: true,
            ),
            _BatterLine(
              name: s.nonStriker,
              stats: s.batsmen[s.nonStriker],
              onStrike: false,
            ),
            const SizedBox(height: 5),
            // THIS OVER / OVER n — see lib/widgets/over_strip.dart.
            OverStrip(state: s),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.sports_cricket,
                    size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    l10n.bowlingLabel(s.currentBowler.isEmpty ? '—' : s.currentBowler),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // The figures are short and always shown whole; a long
                // bowler name is what gets shortened.
                Text(
                  l10n.scoringBowlerFigures(
                    bowler?.oversDisplay ?? '0.0',
                    bowler?.runsConceded ?? 0,
                    bowler?.wickets ?? 0,
                  ),
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BatterLine extends StatelessWidget {
  final String name;
  final BatStats? stats;
  final bool onStrike;

  const _BatterLine({
    required this.name,
    required this.stats,
    required this.onStrike,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            onStrike ? Icons.sports_cricket : Icons.person_outline_rounded,
            size: 13,
            color: onStrike ? AppTheme.primary : AppTheme.textSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              name.isEmpty
                  ? (onStrike
                      ? l10n.scoringStrikerLabel
                      : l10n.scoringNonStrikerLabel)
                  : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: onStrike ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontWeight: onStrike ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ),
          Text(
            '${stats?.runs ?? 0} (${stats?.balls ?? 0})',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            child: Text(
              '${stats?.strikeRate ?? '0.0'} SR',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

