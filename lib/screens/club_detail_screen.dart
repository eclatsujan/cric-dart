import 'package:flutter/material.dart';

import '../models/club.dart';
import 'players_screen.dart';

class ClubDetailScreen extends StatelessWidget {
  const ClubDetailScreen({super.key, required this.club});

  final Club club;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(club.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                radius: 28,
                child: Icon(Icons.groups),
              ),
              title: Text(club.name),
              subtitle: Text(club.location),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Players'),
              subtitle: const Text('Manage this Club roster'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlayersScreen(club: club),
                ),
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.groups_2_outlined),
              title: Text('Teams'),
              subtitle: Text('Team setup will be added next.'),
            ),
          ),
        ],
      ),
    );
  }
}
