import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../models/match.dart';
import '../services/auth_service.dart';
import '../services/club_repository.dart';
import '../services/match_repository.dart';

enum _MatchListMode { live, history }

class LiveMatchesScreen extends StatelessWidget {
  const LiveMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) => const _MatchListScreen(
        mode: _MatchListMode.live,
        title: 'Live Matches',
      );
}

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _MatchListScreen(
        mode: _MatchListMode.history,
        title: 'Results',
      );
}

class _MatchListScreen extends StatefulWidget {
  const _MatchListScreen({required this.mode, required this.title});

  final _MatchListMode mode;
  final String title;

  @override
  State<_MatchListScreen> createState() => _MatchListScreenState();
}

class _MatchListScreenState extends State<_MatchListScreen> {
  List<Match> _matches = const [];
  final Map<String, MatchScore> _scores = {};
  Timer? _refreshTimer;
  final Map<String, StreamSubscription<void>> _changeSubscriptions = {};
  bool _requestInFlight = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _load(showLoading: false),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    for (final subscription in _changeSubscriptions.values) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _load({bool showLoading = true}) async {
    if (_requestInFlight) return;
    _requestInFlight = true;
    final auth = context.read<AuthService>();
    final clubRepository = context.read<ClubRepository>();
    final matchRepository = context.read<MatchRepository>();
    if (showLoading && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final clubs = await clubRepository.listClubs(userId: auth.userId!);
      final active = clubs.where((club) => club.status == ClubStatus.active);
      if (active.isEmpty) {
        throw const MatchRepositoryException(
            'Join an active Club to view matches.');
      }
      final matches = await matchRepository.listMatches(clubId: active.first.id);
      final filtered = matches.where((match) => widget.mode == _MatchListMode.live
          ? match.status == MatchStatus.live
          : {
              MatchStatus.completed,
              MatchStatus.abandoned,
              MatchStatus.noResult,
            }.contains(match.status));
      final scores = await Future.wait(
        filtered.map((match) async => MapEntry(
              match.id,
              await matchRepository.getScore(matchId: match.id),
            )),
      );
      if (mounted) {
        setState(() {
          _matches = filtered.toList();
          _scores
            ..clear()
            ..addEntries(scores);
          _loading = false;
        });
        _syncMatchSubscriptions(matchRepository, filtered);
      }
    } on MatchRepositoryException catch (error) {
      if (mounted) setState(() { _loading = false; _error = error.message; });
    } finally {
      _requestInFlight = false;
    }
  }

  void _syncMatchSubscriptions(
      MatchRepository repository, Iterable<Match> matches) {
    final liveIds = widget.mode == _MatchListMode.live
        ? matches.map((match) => match.id).toSet()
        : <String>{};
    for (final matchId in liveIds) {
      if (_changeSubscriptions.containsKey(matchId)) continue;
      _changeSubscriptions[matchId] = repository
          .watchMatchChanges(matchId: matchId)
          .listen((_) => _load(showLoading: false));
    }
    for (final entry in Map<String, StreamSubscription<void>>.from(
        _changeSubscriptions.entries)) {
      if (!liveIds.contains(entry.key)) {
        entry.value.cancel();
        _changeSubscriptions.remove(entry.key);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _MessageState(message: _error!, onRetry: _load)
              : _matches.isEmpty
                  ? _MessageState(
                      message: widget.mode == _MatchListMode.live
                          ? 'No matches are live right now.'
                          : 'No completed matches yet.',
                      onRetry: _load,
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: _matches.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, index) => _MatchCard(
                          match: _matches[index],
                          score: _scores[_matches[index].id],
                        ),
                      ),
                    ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, this.score});

  final Match match;
  final MatchScore? score;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: match.status == MatchStatus.live
            ? Icon(Icons.circle, color: Theme.of(context).colorScheme.error)
            : const Icon(Icons.emoji_events_outlined),
        title: Text('${match.homeTeamName} vs ${match.awayTeamName}'),
        subtitle: Text(score == null
            ? match.status.label
            : '${score!.runs}/${score!.wickets} • ${score!.oversDisplay} overs • '
                '${match.status.label}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MatchScorecardScreen(match: match)),
        ),
      ),
    );
  }
}

class MatchScorecardScreen extends StatefulWidget {
  const MatchScorecardScreen({super.key, required this.match});

  final Match match;

  @override
  State<MatchScorecardScreen> createState() => _MatchScorecardScreenState();
}

class _MatchScorecardScreenState extends State<MatchScorecardScreen> {
  MatchScore? _score;
  String? _error;
  Timer? _refreshTimer;
  StreamSubscription<void>? _changeSubscription;

  @override
  void initState() {
    super.initState();
    _load();
    _changeSubscription = context
        .read<MatchRepository>()
        .watchMatchChanges(matchId: widget.match.id)
        .listen((_) => _load());
    if (widget.match.status == MatchStatus.live) {
      _refreshTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _load(),
      );
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _changeSubscription?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final score = await context.read<MatchRepository>().getScore(
            matchId: widget.match.id,
          );
      if (mounted) setState(() => _score = score);
    } on MatchRepositoryException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Scorecard'),
          actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
        ),
        body: _error != null
            ? _MessageState(message: _error!, onRetry: _load)
            : _score == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text('${widget.match.homeTeamName} vs ${widget.match.awayTeamName}',
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (widget.match.venue != null) Text(widget.match.venue!),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(children: [
                            Text('${_score!.runs}/${_score!.wickets}',
                                style: Theme.of(context).textTheme.displayMedium),
                            Text('Innings ${_score!.inningsNumber} • ${_score!.oversDisplay} overs'),
                            Text(widget.match.status.label),
                            if (_score!.targetRuns != null)
                              Text('Target: ${_score!.targetRuns}'),
                          ]),
                        ),
                      ),
                      if (_score!.result != InningsResult.none)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(_resultText(_score!),
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text('Read-only scorecard. Authorized scorers update the live score.'),
                      ),
                    ],
                  ),
      );

  String _resultText(MatchScore score) => switch (score.result) {
        InningsResult.chasingTeamWonByWickets => 'Chasing team won by ${score.maxWickets - score.wickets} wickets.',
        InningsResult.defendingTeamWonByRuns => 'Defending team won by ${score.targetRuns! - 1 - score.runs} runs.',
        InningsResult.tie => 'Match tied.',
        InningsResult.none => '',
      };
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Refresh')),
          ]),
        ),
      );
}
