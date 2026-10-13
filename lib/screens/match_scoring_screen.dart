import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/match.dart';
import '../models/club.dart';
import '../services/auth_service.dart';
import '../services/match_repository.dart';

class MatchScoringScreen extends StatefulWidget {
  const MatchScoringScreen({super.key, required this.match});

  final Match match;

  @override
  State<MatchScoringScreen> createState() => _MatchScoringScreenState();
}

class _MatchScoringScreenState extends State<MatchScoringScreen> {
  MatchScore _score = const MatchScore(runs: 0, wickets: 0, legalBalls: 0);
  List<Player> _batters = const [];
  List<Player> _bowlers = const [];
  Player? _striker;
  Player? _nonStriker;
  Player? _bowler;
  final Set<String> _departedPlayerIds = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;
  StreamSubscription<void>? _changeSubscription;

  @override
  void initState() {
    super.initState();
    _loadScore();
    _changeSubscription = context
        .read<MatchRepository>()
        .watchMatchChanges(matchId: widget.match.id)
        .listen((_) => _refreshScore());
  }

  @override
  void dispose() {
    _changeSubscription?.cancel();
    super.dispose();
  }

  Future<void> _refreshScore() async {
    try {
      final score = await context.read<MatchRepository>().getScore(
            matchId: widget.match.id,
          );
      if (mounted && !_saving) setState(() => _score = score);
    } on MatchRepositoryException {
      // The polling fallback and the next realtime event will retry the read.
    }
  }

  Future<void> _loadScore() async {
    try {
      final repository = context.read<MatchRepository>();
      final score = await repository.getScore(matchId: widget.match.id);
      final battingTeamId = score.battingTeamId ?? widget.match.homeTeamId;
      final fieldingTeamId = score.fieldingTeamId ?? widget.match.awayTeamId;
      final batters = await repository.listTeamPlayers(teamId: battingTeamId);
      final bowlers = await repository.listTeamPlayers(teamId: fieldingTeamId);
      if (mounted) {
        setState(() {
          _score = score;
          _batters = batters;
          _bowlers = bowlers;
          _striker = batters.isNotEmpty ? batters.first : null;
          _nonStriker = batters.length > 1 ? batters[1] : null;
          _bowler = bowlers.isNotEmpty ? bowlers.first : null;
          _loading = false;
        });
      }
    } on MatchRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Score match')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(padding: const EdgeInsets.all(24), children: [
                  Text(
                      '${widget.match.homeTeamName} vs ${widget.match.awayTeamName}',
                      style: Theme.of(context).textTheme.headlineSmall),
                  if (widget.match.venue != null) Text(widget.match.venue!),
                  Text(
                      'Innings ${_score.inningsNumber}: ${_teamName(_score.battingTeamId ?? widget.match.homeTeamId)} batting, ${_teamName(_score.fieldingTeamId ?? widget.match.awayTeamId)} bowling'),
                  const SizedBox(height: 32),
                  Card(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(children: [
                            Text('${_score.runs}/${_score.wickets}',
                                style:
                                    Theme.of(context).textTheme.displayMedium),
                            if (_score.targetRuns != null)
                              Text('Target: ${_score.targetRuns}'),
                            Text(
                                '${_score.oversDisplay} overs (${_score.legalBalls}/${_score.maxOvers * 6} balls)'),
                            Text('Maximum ${_score.maxWickets} wickets'),
                          ]))),
                  const SizedBox(height: 24),
                  if (!_score.inningsComplete) ...[
                    const SizedBox(height: 12),
                    _playerSelectors(),
                    const SizedBox(height: 12),
                    Wrap(spacing: 12, runSpacing: 12, children: [
                      for (final runs in [0, 1, 2, 3, 4, 6]) _scoreButton(runs),
                      _wicketButton(),
                      for (final dismissal in [
                        DismissalKind.lbw,
                        DismissalKind.caught,
                        DismissalKind.runOut,
                        DismissalKind.stumped,
                        DismissalKind.hitWicket,
                      ])
                        _dismissalButton(dismissal),
                      _retirementButton(),
                      _extraButton(DeliveryExtraType.wide),
                      _extraButton(DeliveryExtraType.noBall),
                      _extraButton(DeliveryExtraType.bye),
                      _extraButton(DeliveryExtraType.legBye),
                    ]),
                  ],
                  if (_score.inningsComplete) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_score.matchComplete
                            ? _resultText()
                            : _score.wickets >= _score.maxWickets
                                ? 'Innings complete: all 10 wickets have fallen. There is no 11th wicket.'
                                : 'Innings complete: the ${_score.maxOvers}-over limit has been reached.'),
                      ),
                    ),
                    if (_score.inningsNumber == 1)
                      FilledButton(
                        onPressed: _saving ? null : _startNextInnings,
                        child: const Text('Start second innings'),
                      ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                      'Wides and no-balls continue the over. The next over requires a different bowler, and odd running runs change ends.'),
                ]),
    );
  }

  Widget _scoreButton(int runs) => FilledButton(
        onPressed: _saving || _score.inningsComplete
            ? null
            : () => _record(runs: runs),
        child: Text('$runs run${runs == 1 ? '' : 's'}'),
      );

  Widget _wicketButton() => FilledButton.tonal(
        onPressed: _saving || _score.inningsComplete || _striker == null
            ? null
            : () => _promptBatterDeparture(
                  wicket: true,
                  dismissalKind: DismissalKind.bowled,
                ),
        child: const Text('Wicket'),
      );

  Widget _dismissalButton(DismissalKind dismissal) => FilledButton.tonal(
        onPressed: _saving || _score.inningsComplete || _striker == null
            ? null
            : () => _promptBatterDeparture(
                  wicket: true,
                  dismissalKind: dismissal,
                ),
        child: Text(dismissal.label),
      );

  Widget _retirementButton() => FilledButton.tonal(
        onPressed: _saving || _score.inningsComplete || _striker == null
            ? null
            : () => _promptBatterDeparture(
                  wicket: false,
                  dismissalKind: DismissalKind.retiredHurt,
                ),
        child: const Text('Retired hurt'),
      );

  Widget _extraButton(DeliveryExtraType type) => FilledButton.tonal(
        onPressed: _saving || _score.inningsComplete
            ? null
            : () => _record(runs: 0, extraType: type, extraRuns: 1),
        child: Text(type.label),
      );

  String _teamName(String teamId) => teamId == widget.match.homeTeamId
      ? widget.match.homeTeamName
      : widget.match.awayTeamName;

  String _resultText() => switch (_score.result) {
        InningsResult.chasingTeamWonByWickets =>
          '${_teamName(_score.battingTeamId!)} won by ${_score.maxWickets - _score.wickets} wickets.',
        InningsResult.defendingTeamWonByRuns =>
          '${_teamName(_score.fieldingTeamId!)} won by ${_score.targetRuns! - 1 - _score.runs} runs.',
        InningsResult.tie => 'Match tied.',
        InningsResult.none => 'Match complete.',
      };

  Widget _playerSelectors() {
    if (_batters.length < 2 || _bowlers.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
              'Both teams need at least two batting players and one bowler before scoring.'),
        ),
      );
    }
    final bowlerOptions = _bowlerOptions();
    return Column(children: [
      _activeBatterField('Striker', _striker),
      const SizedBox(height: 12),
      _activeBatterField('Non-striker', _nonStriker),
      const SizedBox(height: 12),
      _playerDropdown('Bowler', _bowler, bowlerOptions,
          (player) => setState(() => _bowler = player)),
    ]);
  }

  Widget _activeBatterField(String label, Player? player) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          helperText: 'Changes only after a wicket or retirement',
        ),
        child: Text(player?.displayName ?? 'Not selected'),
      );

  List<Player> _bowlerOptions() {
    if (_score.currentOverBowlerId != null) {
      return _bowlers
          .where((player) => player.id == _score.currentOverBowlerId)
          .toList();
    }
    return _bowlers
        .where((player) => player.id != _score.lastCompletedOverBowlerId)
        .toList();
  }

  Widget _playerDropdown(String label, Player? value, List<Player> players,
          ValueChanged<Player?> onChanged) =>
      DropdownButtonFormField<Player>(
        isExpanded: true,
        menuMaxHeight: 320,
        initialValue: players.contains(value) ? value : null,
        decoration: InputDecoration(labelText: label),
        items: players
            .map((player) => DropdownMenuItem(
                value: player, child: Text(player.displayName)))
            .toList(),
        onChanged: _saving || _score.inningsComplete ? null : onChanged,
      );

  Future<void> _record({
    required int runs,
    bool wicket = false,
    DeliveryExtraType extraType = DeliveryExtraType.none,
    int extraRuns = 0,
    DismissalKind? dismissalKind,
    Player? incomingBatter,
  }) async {
    if (_striker == null || _nonStriker == null || _bowler == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Select the striker, non-striker, and bowler first.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final score = await context.read<MatchRepository>().recordDelivery(
            matchId: widget.match.id,
            battingTeamId: _score.battingTeamId ?? widget.match.homeTeamId,
            strikerId: _striker!.id,
            nonStrikerId: _nonStriker!.id,
            bowlerId: _bowler!.id,
            batterRuns: runs,
            wicket: wicket,
            recordedBy: context.read<AuthService>().userId!,
            extraType: extraType,
            extraRuns: extraRuns,
            dismissalKind: dismissalKind,
          );
      if (mounted) {
        setState(() {
          _score = score;
          final batterDeparted = dismissalKind != null;
          if (batterDeparted && _striker != null) {
            _departedPlayerIds.add(_striker!.id);
            if (incomingBatter != null) _striker = incomingBatter;
          }
          final runningRuns = switch (extraType) {
            DeliveryExtraType.wide || DeliveryExtraType.noBall => runs,
            _ => runs + extraRuns,
          };
          final endsChange = runningRuns.isOdd;
          final overChange = score.legalBalls > 0 && score.legalBalls % 6 == 0;
          if (batterDeparted) {
            if (overChange) _swapBatters();
          } else if (endsChange != overChange) {
            _swapBatters();
          }
          _saving = false;
        });
      }
    } on MatchRepositoryException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _startNextInnings() async {
    final battingTeamId = _score.fieldingTeamId;
    final fieldingTeamId = _score.battingTeamId;
    if (battingTeamId == null || fieldingTeamId == null) return;
    setState(() => _saving = true);
    try {
      await context.read<MatchRepository>().startNextInnings(
            matchId: widget.match.id,
            battingTeamId: battingTeamId,
            fieldingTeamId: fieldingTeamId,
            recordedBy: context.read<AuthService>().userId!,
          );
      _departedPlayerIds.clear();
      await _loadScore();
      if (mounted) setState(() => _saving = false);
    } on MatchRepositoryException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  void _swapBatters() {
    final striker = _striker;
    _striker = _nonStriker;
    _nonStriker = striker;
  }

  Future<void> _promptBatterDeparture({
    required bool wicket,
    required DismissalKind dismissalKind,
  }) async {
    final striker = _striker;
    if (striker == null) return;

    final needsIncomingBatter =
        !wicket || _score.wickets + 1 < _score.maxWickets;
    Player? incomingBatter;
    if (needsIncomingBatter) {
      final candidates = _batters
          .where((player) =>
              !_departedPlayerIds.contains(player.id) &&
              player.id != striker.id &&
              player.id != _nonStriker?.id)
          .toList();
      if (candidates.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No incoming batter is available.')),
        );
        return;
      }
      incomingBatter = await showDialog<Player>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: const Text('Choose incoming batter'),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('${striker.displayName}: ${dismissalKind.label}'),
            ),
            for (final player in candidates)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, player),
                child: Text(player.displayName),
              ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
      if (incomingBatter == null || !mounted) return;
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Confirm final wicket'),
          content: Text('${striker.displayName}: ${dismissalKind.label}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Record wicket'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    await _record(
      runs: 0,
      wicket: wicket,
      dismissalKind: dismissalKind,
      incomingBatter: incomingBatter,
    );
  }
}
