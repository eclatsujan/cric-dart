import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../models/match.dart';
import '../models/team.dart';
import '../services/auth_service.dart';
import '../services/club_repository.dart';
import '../services/match_repository.dart';
import 'match_scoring_screen.dart';

class FixturesScreen extends StatefulWidget {
  const FixturesScreen({super.key});

  @override
  State<FixturesScreen> createState() => _FixturesScreenState();
}

class _FixturesScreenState extends State<FixturesScreen> {
  Club? _club;
  Map<String, String> _clubNames = const {};
  List<Team> _teams = const [];
  List<Match> _matches = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final auth = context.read<AuthService>();
      final clubRepository = context.read<ClubRepository>();
      final repository = context.read<MatchRepository>();
      final clubs = await clubRepository.listClubs(userId: auth.userId!);
      final active =
          clubs.where((club) => club.status == ClubStatus.active).toList();
      if (active.isEmpty) {
        throw const MatchRepositoryException(
            'Create or join an active Club before creating fixtures.');
      }
      final club = active.first;
      final teams = await repository.listTeams();
      final matches = await repository.listMatches();
      if (!mounted) return;
      setState(() {
        _club = club;
        _clubNames = {for (final club in active) club.id: club.name};
        _teams = teams;
        _matches = matches;
        _loading = false;
        _error = null;
      });
    } on ClubRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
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
    final canCreateFixture =
        !_loading && _error == null && _club != null && _teams.length >= 2;
    return Scaffold(
      appBar: AppBar(title: const Text('Fixtures')),
      floatingActionButton: canCreateFixture
          ? FloatingActionButton.extended(
              onPressed: _createFixture,
              icon: const Icon(Icons.add),
              label: const Text('Create fixture'),
            )
          : null,
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text(_error!, textAlign: TextAlign.center));
    }
    if (_matches.isEmpty) {
      return const Center(
          child: Text(
              'No fixtures yet. Create a fixture between teams from any active Club.'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _matches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final match = _matches[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.sports_cricket)),
              title: Text('${match.homeTeamName} vs ${match.awayTeamName}'),
              subtitle: Text(
                  '${match.status.label}${match.venue == null ? '' : ' • ${match.venue}'}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MatchScoringScreen(match: match))),
            ),
          );
        },
      ),
    );
  }

  Future<void> _createFixture() async {
    var homeTeam = _teams.first;
    var awayTeam = _teams[1];
    var venue = '';
    final formKey = GlobalKey<FormState>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create fixture'),
          content: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<Team>(
                initialValue: homeTeam,
                decoration: const InputDecoration(labelText: 'Home team'),
                items: _teams
                    .map((team) =>
                        DropdownMenuItem(value: team, child: Text(team.name)))
                    .toList(),
                onChanged: (team) => setDialogState(() => homeTeam = team!),
              ),
              DropdownButtonFormField<Team>(
                initialValue: awayTeam,
                decoration: const InputDecoration(labelText: 'Away team'),
                items: _teams
                    .map((team) =>
                        DropdownMenuItem(value: team, child: Text(team.name)))
                    .toList(),
                onChanged: (team) => setDialogState(() => awayTeam = team!),
              ),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Venue (optional)'),
                onChanged: (value) => venue = value,
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context, true);
                  }
                },
                child: const Text('Create')),
          ],
        ),
      ),
    );
    if (submitted != true || !mounted) return;
    try {
      await context.read<MatchRepository>().createMatch(
            clubId: draft.homeTeam.clubId,
            homeTeamId: draft.homeTeam.id,
            awayTeamId: draft.awayTeam.id,
            rulesetCode: 'club-t20',
            createdBy: context.read<AuthService>().userId!,
            venue: venue.trim().isEmpty ? null : venue.trim(),
          );
      await _load();
    } on MatchRepositoryException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}

class _FixtureDraft {
  const _FixtureDraft({
    required this.homeTeam,
    required this.awayTeam,
    required this.venue,
  });

  final Team homeTeam;
  final Team awayTeam;
  final String venue;
}

class _CreateFixtureDialog extends StatefulWidget {
  const _CreateFixtureDialog({required this.teams, required this.clubNames});

  final List<Team> teams;
  final Map<String, String> clubNames;

  @override
  State<_CreateFixtureDialog> createState() => _CreateFixtureDialogState();
}

class _CreateFixtureDialogState extends State<_CreateFixtureDialog> {
  final _formKey = GlobalKey<FormState>();
  final _venueController = TextEditingController();
  late Team _homeTeam;
  late Team _awayTeam;

  @override
  void initState() {
    super.initState();
    _homeTeam = widget.teams.first;
    _awayTeam = widget.teams[1];
  }

  @override
  void dispose() {
    _venueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamItems = widget.teams
        .map((team) => DropdownMenuItem(
              value: team,
              child: Text(
                  '${team.name} (${widget.clubNames[team.clubId] ?? 'Unknown Club'})'),
            ))
        .toList();
    return AlertDialog(
      title: const Text('Create fixture'),
      content: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<Team>(
            initialValue: _homeTeam,
            decoration: const InputDecoration(labelText: 'Home team'),
            items: teamItems,
            onChanged: (team) {
              if (team != null) setState(() => _homeTeam = team);
            },
          ),
          DropdownButtonFormField<Team>(
            initialValue: _awayTeam,
            decoration: const InputDecoration(labelText: 'Away team'),
            items: teamItems,
            onChanged: (team) {
              if (team != null) setState(() => _awayTeam = team);
            },
          ),
          TextFormField(
            controller: _venueController,
            decoration: const InputDecoration(labelText: 'Venue (optional)'),
          ),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(
                context,
                _FixtureDraft(
                  homeTeam: _homeTeam,
                  awayTeam: _awayTeam,
                  venue: _venueController.text.trim(),
                ),
              );
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
