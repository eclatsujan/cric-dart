import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../services/club_repository.dart';

class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key, this.club});

  final Club? club;

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  List<Player> _players = const [];
  bool _isLoading = true;
  String? _error;

  Club? get _club => widget.club;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    if (_club == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final players =
          await context.read<ClubRepository>().listPlayers(clubId: _club!.id);
      if (!mounted) return;
      setState(() {
        _players = players;
        _isLoading = false;
        _error = null;
      });
    } on ClubRepositoryException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _club == null ? 'Players' : '${_club!.name} Players';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: _club == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _showCreatePlayerDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Player'),
            ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_club == null) {
      return const Center(
        child: Text('Open a Club to view and manage its players.'),
      );
    }
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text(_error!, textAlign: TextAlign.center));
    }
    if (_players.isEmpty) {
      return const Center(child: Text('No players have been added yet.'));
    }
    return RefreshIndicator(
      onRefresh: _loadPlayers,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _players.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (_, index) {
          final player = _players[index];
          return ListTile(
            leading: CircleAvatar(child: Text(player.displayName[0])),
            title: Text(player.displayName),
            subtitle: Text(player.cricketRole.label),
          );
        },
      ),
    );
  }

  Future<void> _showCreatePlayerDialog() async {
    final nameController = TextEditingController();
    var role = CricketRole.allRounder;
    final formKey = GlobalKey<FormState>();
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Player'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Player name'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField<CricketRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Cricket role'),
                  items: CricketRole.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => role = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    final name = nameController.text.trim();
    nameController.dispose();
    if (created != true || !mounted) return;
    try {
      await context.read<ClubRepository>().createPlayer(
            clubId: _club!.id,
            displayName: name,
            cricketRole: role,
          );
      await _loadPlayers();
    } on ClubRepositoryException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}
