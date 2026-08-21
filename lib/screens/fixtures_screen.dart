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
      final isAdmin = await clubRepository.isClubAdmin(
        clubId: club.id,
        userId: auth.userId!,
      );
      if (!isAdmin) {
        throw const MatchRepositoryException(
            'Only a Club Admin can create fixtures and score matches.');
      }
      final teams = await repository.listTeams(clubId: club.id);
      final matches = await repository.listMatches(clubId: club.id);
      if (!mounted) return;
      setState(() {
        _club = club;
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
    return Scaffold(
      appBar: AppBar(title: const Text('Fixtures')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _club == null || _teams.length < 2 ? null : _createFixture,
        icon: const Icon(Icons.add),
        label: const Text('Create fixture'),
      ),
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
              'No fixtures yet. Create a fixture between two Club teams.'));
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
    final venueController = TextEditingController();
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
                  controller: venueController,
                  decoration:
                      const InputDecoration(labelText: 'Venue (optional)')),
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
    final venue = venueController.text.trim();
    venueController.dispose();
    if (submitted != true || !mounted) return;
    try {
      await context.read<MatchRepository>().createMatch(
            clubId: _club!.id,
            homeTeamId: homeTeam.id,
            awayTeamId: awayTeam.id,
            rulesetCode: 'club-t20',
            createdBy: context.read<AuthService>().userId!,
            venue: venue.isEmpty ? null : venue,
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
