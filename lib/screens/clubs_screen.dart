import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../services/auth_service.dart';
import '../services/club_repository.dart';
import 'club_detail_screen.dart';
import 'club_registration_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  List<Club> _clubs = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadClubs();
  }

  Future<void> _loadClubs() async {
    final auth = context.read<AuthService>();
    final repository = context.read<ClubRepository>();
    try {
      final clubs = await repository.listClubs(userId: auth.userId!);
      if (!mounted) return;
      setState(() {
        _clubs = clubs;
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
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRegistration,
        icon: const Icon(Icons.add_business),
        label: const Text('Create Club'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _MessageState(message: _error!, onRetry: _loadClubs);
    }
    if (_clubs.isEmpty) {
      return const _MessageState(message: 'You have not joined a Club yet.');
    }
    return RefreshIndicator(
      onRefresh: _loadClubs,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _clubs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final club = _clubs[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.groups)),
              title: Text(club.name),
              subtitle: Text(club.isPending
                  ? '${club.location} • ${club.status.label}'
                  : club.location),
              trailing: const Icon(Icons.chevron_right),
              onTap:
                  club.isPending ? _showPendingMessage : () => _openClub(club),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openRegistration() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const ClubRegistrationScreen()),
    );
    if (mounted) await _loadClubs();
  }

  void _openClub(Club club) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ClubDetailScreen(club: club)),
      );

  void _showPendingMessage() => _showError(
        'This Club is awaiting approval. Club access will be available after approval.',
      );

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
