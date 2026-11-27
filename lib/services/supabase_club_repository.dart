import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/club.dart';
import 'club_repository.dart';
import 'supabase_rows.dart';

class SupabaseClubRepository implements ClubRepository {
  SupabaseClubRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Club>> listClubs({required String userId}) async {
    try {
      final rows = normalizeSupabaseRows(await _client
          .from('clubs')
          .select('id,name,location,owner_id,status')
          .order('name'));
      return rows.map(_clubFromRow).toList();
    } on PostgrestException catch (error) {
      throw ClubRepositoryException(error.message);
    }
  }

  @override
  Future<bool> isClubAdmin(
      {required String clubId, required String userId}) async {
    try {
      final club = await _client
          .from('clubs')
          .select('owner_id')
          .eq('id', clubId)
          .single();
      if (club['owner_id'] == userId) return true;
      final memberships = await _client
          .from('club_memberships')
          .select('id')
          .eq('club_id', clubId)
          .eq('user_id', userId)
          .eq('role', 'admin')
          .eq('status', 'active')
          .limit(1);
      return memberships.isNotEmpty;
    } on PostgrestException catch (error) {
      throw ClubRepositoryException(error.message);
    }
  }

  @override
  Future<Club> createClub({
    required String ownerId,
    required String name,
    required String location,
  }) async {
    try {
      final row = await _client
          .from('clubs')
          .insert({
            'owner_id': ownerId,
            'name': name,
            'slug': _slugify(name),
            'location': location,
            'status': 'pending',
          })
          .select('id,name,location,owner_id,status')
          .single();
      return _clubFromRow(row);
    } on PostgrestException catch (error) {
      throw ClubRepositoryException(error.message);
    }
  }

  @override
  Future<List<Player>> listPlayers({required String clubId}) async {
    try {
      final rows = normalizeSupabaseRows(await _client
          .from('team_players')
          .select(
            'cricket_role, player:players(id,display_name), '
            'team:teams!inner(id,club_id)',
          )
          .eq('team.club_id', clubId));
      return rows.map((row) => _playerFromRow(row, clubId)).toList();
    } on PostgrestException catch (error) {
      throw ClubRepositoryException(error.message);
    }
  }

  @override
  Future<Player> createPlayer({
    required String clubId,
    required String displayName,
    required CricketRole cricketRole,
  }) {
    throw const ClubRepositoryException(
      'Create a Club team before adding players from Supabase.',
    );
  }

  Club _clubFromRow(Map<String, dynamic> row) => Club(
        id: row['id'] as String,
        name: row['name'] as String,
        location: (row['location'] as String?) ?? 'Location not set',
        ownerId: row['owner_id'] as String,
        status: _statusFromDatabase(row['status'] as String? ?? 'active'),
      );

  ClubStatus _statusFromDatabase(String value) => switch (value) {
        'pending' => ClubStatus.pending,
        'suspended' => ClubStatus.suspended,
        'archived' => ClubStatus.archived,
        _ => ClubStatus.active,
      };

  Player _playerFromRow(Map<String, dynamic> row, String clubId) {
    final player = row['player'] as Map<String, dynamic>;
    return Player(
      id: player['id'] as String,
      clubId: clubId,
      displayName: player['display_name'] as String,
      cricketRole: _roleFromDatabase(row['cricket_role'] as String),
    );
  }

  CricketRole _roleFromDatabase(String value) => switch (value) {
        'batter' => CricketRole.batter,
        'bowler' => CricketRole.bowler,
        'wicketkeeper' => CricketRole.wicketkeeper,
        _ => CricketRole.allRounder,
      };

  String _slugify(String value) => value
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}
