import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/match.dart';
import '../models/club.dart';
import '../models/team.dart';
import 'match_repository.dart';
import 'supabase_rows.dart';

class SupabaseMatchRepository implements MatchRepository {
  SupabaseMatchRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Team>> listTeams({String? clubId}) async {
    try {
      final query = _client
          .from('teams')
          .select('id,club_id,name,season');
      final rows = normalizeSupabaseRows(await (clubId == null
          ? query.order('name')
          : query.eq('club_id', clubId).order('name')));
      return rows
          .map((row) => Team(
              id: row['id'] as String,
              clubId: row['club_id'] as String,
              name: row['name'] as String,
              season: row['season'] as String?))
          .toList();
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Future<List<Match>> listMatches({String? clubId}) async {
    try {
      final teams = await listTeams();
      final names = {for (final team in teams) team.id: team.name};
      final query = _client.from('matches').select(
          'id,club_id,home_team_id,away_team_id,ruleset_id,status,created_by,scheduled_at,venue');
      final rows = normalizeSupabaseRows(await (clubId == null
          ? query.order('scheduled_at')
          : query.eq('club_id', clubId).order('scheduled_at')));
      return rows.map((row) => _matchFromRow(row, names)).toList();
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Future<Match> createMatch({
    required String clubId,
    required String homeTeamId,
    required String awayTeamId,
    required String rulesetCode,
    required String createdBy,
    DateTime? scheduledAt,
    String? venue,
  }) async {
    if (homeTeamId == awayTeamId) {
      throw const MatchRepositoryException('Choose two different teams.');
    }
    try {
      final teams = await listTeams();
      final names = {for (final team in teams) team.id: team.name};
      final homeTeam = teams.firstWhere(
        (team) => team.id == homeTeamId,
        orElse: () => throw const MatchRepositoryException(
            'The home team is not available.'),
      );
      if (!names.containsKey(awayTeamId)) {
        throw const MatchRepositoryException(
            'The away team is not available.');
      }
      final ruleset = await _client
          .from('rulesets')
          .select('id')
          .eq('code', rulesetCode)
          .single();
      final row = await _client
          .from('matches')
          .insert({
            'club_id': homeTeam.clubId,
            'home_team_id': homeTeamId,
            'away_team_id': awayTeamId,
            'ruleset_id': ruleset['id'],
            'status': 'scheduled',
            'created_by': createdBy,
            if (scheduledAt != null)
              'scheduled_at': scheduledAt.toUtc().toIso8601String(),
            if (venue != null && venue.trim().isNotEmpty) 'venue': venue.trim(),
          })
          .select(
              'id,club_id,home_team_id,away_team_id,ruleset_id,status,created_by,scheduled_at,venue')
          .single();
      return _matchFromRow(row, names);
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Future<MatchScore> getScore({required String matchId}) async {
    try {
      final match = await _client
          .from('matches')
          .select('ruleset_id,home_team_id,away_team_id')
          .eq('id', matchId)
          .single();
      final ruleset = await _client
          .from('rulesets')
          .select('settings')
          .eq('id', match['ruleset_id'])
          .single();
      final settings = _mapValue(ruleset['settings']);
      final multiInnings = _intValue(settings['innings'], fallback: 1) > 1;
      final maxOvers = _intValue(settings['max_overs'], fallback: 20);
      final maxWickets = _intValue(settings['max_wickets'], fallback: 10);
      final rows = normalizeSupabaseRows(await _client
          .from('innings')
          .select(
              'id,innings_number,batting_team_id,fielding_team_id,status,target_runs,total_runs,wickets,legal_balls')
          .eq('match_id', matchId)
          .order('innings_number'));
      if (rows.isEmpty) {
        return MatchScore(
            runs: 0,
            wickets: 0,
            legalBalls: 0,
            maxOvers: maxOvers,
            maxWickets: maxWickets,
            multiInnings: multiInnings,
            battingTeamId: match['home_team_id'] as String,
            fieldingTeamId: match['away_team_id'] as String);
      }
      final row = Map<String, dynamic>.from(rows.firstWhere(
        (candidate) => !['completed', 'declared', 'forfeited']
            .contains(candidate['status']),
        orElse: () => rows.last,
      ));
      final deliveryRows = normalizeSupabaseRows(await _client
          .from('deliveries')
          .select('bowler_id,over_number,is_legal,delivery_sequence')
          .eq('innings_id', row['id'])
          .order('delivery_sequence', ascending: false));
      String? lastBowlerId;
      String? currentOverBowlerId;
      String? lastCompletedOverBowlerId;
      if (deliveryRows.isNotEmpty) {
        final latest = deliveryRows.first;
        lastBowlerId = latest['bowler_id'] as String;
        final latestOver = _intValue(latest['over_number']);
        final currentOverLegalBalls = deliveryRows
            .where((delivery) =>
                _intValue(delivery['over_number']) == latestOver &&
                delivery['is_legal'] == true)
            .length;
        final currentOverNumber = _intValue(row['legal_balls']) ~/ 6;
        if (latestOver == currentOverNumber && currentOverLegalBalls < 6) {
          currentOverBowlerId = lastBowlerId;
        }
        final previousOver = deliveryRows.firstWhere(
          (delivery) => _intValue(delivery['over_number']) < currentOverNumber,
          orElse: () => <String, dynamic>{},
        );
        if (previousOver.isNotEmpty) {
          lastCompletedOverBowlerId = previousOver['bowler_id'] as String;
        }
      }
      return MatchScore(
          runs: _intValue(row['total_runs']),
          wickets: _intValue(row['wickets']),
          legalBalls: _intValue(row['legal_balls']),
          maxOvers: maxOvers,
          maxWickets: maxWickets,
          inningsNumber: _intValue(row['innings_number'], fallback: 1),
          multiInnings: multiInnings,
          targetRuns: row['target_runs'] == null
              ? null
              : _intValue(row['target_runs']),
          result: _resultFor(
              targetRuns: row['target_runs'] == null
                  ? null
                  : _intValue(row['target_runs']),
              runs: _intValue(row['total_runs']),
              wickets: _intValue(row['wickets']),
              legalBalls: _intValue(row['legal_balls']),
              maxOvers: maxOvers,
              maxWickets: maxWickets),
          battingTeamId: row['batting_team_id'] as String,
          fieldingTeamId: row['fielding_team_id'] as String,
          lastBowlerId: lastBowlerId,
          currentOverBowlerId: currentOverBowlerId,
          lastCompletedOverBowlerId: lastCompletedOverBowlerId);
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Stream<void> watchMatchChanges({required String matchId}) {
    late final StreamController<void> controller;
    RealtimeChannel? channel;
    controller = StreamController<void>(
      onListen: () {
        channel = _client
            .channel('live-score:$matchId:${identityHashCode(controller)}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'matches',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: matchId,
              ),
              callback: (_) => controller.add(null),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'innings',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'match_id',
                value: matchId,
              ),
              callback: (_) => controller.add(null),
            )
          ..subscribe();
      },
      onCancel: () async {
        final activeChannel = channel;
        channel = null;
        if (activeChannel != null) {
          await _client.removeChannel(activeChannel);
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<MatchScore> startNextInnings({
    required String matchId,
    required String battingTeamId,
    required String fieldingTeamId,
    required String recordedBy,
  }) async {
    try {
      final current = await getScore(matchId: matchId);
      if (!current.inningsComplete || current.inningsNumber >= 2) {
        throw const MatchRepositoryException(
            'The first innings must be completed before starting the second.');
      }
      if (battingTeamId != current.fieldingTeamId ||
          fieldingTeamId != current.battingTeamId) {
        throw const MatchRepositoryException(
            'The second innings must reverse the batting and fielding teams.');
      }
      final row = await _client
          .from('innings')
          .insert({
            'match_id': matchId,
            'innings_number': 2,
            'batting_team_id': battingTeamId,
            'fielding_team_id': fieldingTeamId,
            if (!current.multiInnings) 'target_runs': current.runs + 1,
            'status': 'live',
          })
          .select('total_runs,wickets,legal_balls')
          .single();
      return MatchScore(
        runs: _intValue(row['total_runs']),
        wickets: _intValue(row['wickets']),
        legalBalls: _intValue(row['legal_balls']),
        maxOvers: current.maxOvers,
        maxWickets: current.maxWickets,
        inningsNumber: 2,
        multiInnings: current.multiInnings,
        targetRuns: current.multiInnings ? null : current.runs + 1,
        battingTeamId: battingTeamId,
        fieldingTeamId: fieldingTeamId,
      );
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Future<List<Player>> listTeamPlayers({required String teamId}) async {
    try {
      final rows = normalizeSupabaseRows(await _client
          .from('team_players')
          .select(
              'cricket_role, player:players(id,display_name), team:teams!inner(club_id)')
          .eq('team_id', teamId)
          .order('joined_at'));
      return rows.map((row) {
        final player = row['player'] as Map<String, dynamic>;
        final team = row['team'] as Map<String, dynamic>;
        return Player(
            id: player['id'] as String,
            clubId: team['club_id'] as String,
            displayName: player['display_name'] as String,
            cricketRole: _roleFromDatabase(row['cricket_role'] as String));
      }).toList();
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  @override
  Future<MatchScore> recordDelivery({
    required String matchId,
    required String battingTeamId,
    required String strikerId,
    required String nonStrikerId,
    required String bowlerId,
    required int batterRuns,
    required bool wicket,
    required String recordedBy,
    DeliveryExtraType extraType = DeliveryExtraType.none,
    int extraRuns = 0,
    DismissalKind? dismissalKind,
  }) async {
    try {
      final current = await getScore(matchId: matchId);
      if (current.inningsComplete) {
        throw const MatchRepositoryException(
            'This innings is complete: the over or wicket limit has been reached.');
      }
      if (strikerId == nonStrikerId) {
        throw const MatchRepositoryException(
            'Striker and non-striker must be different players.');
      }
      if (current.battingTeamId != null &&
          current.battingTeamId != battingTeamId) {
        throw const MatchRepositoryException(
            'This team is not batting in the current innings.');
      }
      if (batterRuns < 0 || extraRuns < 0) {
        throw const MatchRepositoryException('Runs cannot be negative.');
      }
      final normalizedExtraRuns = switch (extraType) {
        DeliveryExtraType.none => extraRuns,
        DeliveryExtraType.wide ||
        DeliveryExtraType.noBall =>
          extraRuns == 0 ? 1 : extraRuns,
        _ => extraRuns,
      };
      if (extraType == DeliveryExtraType.none && extraRuns != 0) {
        throw const MatchRepositoryException(
            'Choose an extra type before adding extra runs.');
      }
      if (extraType != DeliveryExtraType.none && normalizedExtraRuns < 1) {
        throw const MatchRepositoryException(
            'Extras must add at least one run.');
      }
      final effectiveDismissal =
          dismissalKind ?? (wicket ? DismissalKind.bowled : null);
      final countsAsWicket = effectiveDismissal != null &&
          effectiveDismissal != DismissalKind.retiredHurt;
      final isLegal = extraType != DeliveryExtraType.wide &&
          extraType != DeliveryExtraType.noBall;
      final match = await _client
          .from('matches')
          .select('away_team_id,home_team_id')
          .eq('id', matchId)
          .single();
      final fieldingTeamId = match['home_team_id'] == battingTeamId
          ? match['away_team_id'] as String
          : match['home_team_id'] as String;
      final inningsRows = await _client
          .from('innings')
          .select(
              'id,innings_number,batting_team_id,fielding_team_id,status,target_runs,total_runs,wickets,legal_balls')
          .eq('match_id', matchId)
          .order('innings_number');
      Map<String, dynamic> innings;
      if (inningsRows.isEmpty) {
        innings = await _client
            .from('innings')
            .insert({
              'match_id': matchId,
              'innings_number': 1,
              'batting_team_id': battingTeamId,
              'fielding_team_id': fieldingTeamId,
              'status': 'live'
            })
            .select(
                'id,innings_number,batting_team_id,fielding_team_id,status,total_runs,wickets,legal_balls')
            .single();
      } else {
        innings = Map<String, dynamic>.from(inningsRows.firstWhere(
          (candidate) => !['completed', 'declared', 'forfeited']
              .contains(candidate['status']),
          orElse: () => inningsRows.last,
        ));
      }
      final currentLegalBalls = _intValue(innings['legal_balls']);
      final currentOver = currentLegalBalls ~/ 6;
      final latestDeliveryRows = await _client
          .from('deliveries')
          .select('bowler_id,over_number')
          .eq('innings_id', innings['id'])
          .order('delivery_sequence', ascending: false)
          .limit(1);
      if (latestDeliveryRows.isNotEmpty &&
          _intValue(latestDeliveryRows.first['over_number']) == currentOver) {
        if (latestDeliveryRows.first['bowler_id'] != bowlerId) {
          throw const MatchRepositoryException(
              'The same bowler must complete the current over.');
        }
      } else if (currentLegalBalls > 0 && latestDeliveryRows.isNotEmpty) {
        if (latestDeliveryRows.first['bowler_id'] == bowlerId) {
          throw const MatchRepositoryException(
              'A bowler cannot bowl consecutive overs.');
        }
      }
      final sequenceRows = await _client
          .from('deliveries')
          .select('delivery_sequence')
          .eq('innings_id', innings['id'])
          .order('delivery_sequence', ascending: false)
          .limit(1);
      final sequence = sequenceRows.isEmpty
          ? 1
          : _intValue(sequenceRows.first['delivery_sequence']) + 1;
      await _client.from('deliveries').insert({
        'innings_id': innings['id'],
        'delivery_sequence': sequence,
        'over_number': currentOver,
        'ball_number': (currentLegalBalls % 6) + 1,
        'striker_id': strikerId,
        'non_striker_id': nonStrikerId,
        'bowler_id': bowlerId,
        'batter_runs': batterRuns,
        'extra_runs': normalizedExtraRuns,
        'extras': {
          'type': extraType.databaseValue,
          'runs': normalizedExtraRuns,
        },
        'is_legal': isLegal,
        'recorded_by': recordedBy,
        if (effectiveDismissal != null)
          'wicket_kind': effectiveDismissal.databaseValue,
      });
      final nextRuns = _intValue(innings['total_runs']) +
              batterRuns +
              normalizedExtraRuns;
      final nextWickets = _intValue(innings['wickets']) +
          (countsAsWicket ? 1 : 0);
      final nextLegalBalls = _intValue(innings['legal_balls']) +
          (isLegal ? 1 : 0);
      final targetRuns = innings['target_runs'] == null
          ? null
          : _intValue(innings['target_runs']);
      final result = _resultFor(
          targetRuns: targetRuns,
          runs: nextRuns,
          wickets: nextWickets,
          legalBalls: nextLegalBalls,
          maxOvers: current.maxOvers,
          maxWickets: current.maxWickets);
      final score = MatchScore(
          runs: nextRuns,
          wickets: nextWickets,
          legalBalls: nextLegalBalls,
          maxOvers: current.maxOvers,
          maxWickets: current.maxWickets,
          inningsNumber: _intValue(innings['innings_number'], fallback: 1),
          multiInnings: current.multiInnings,
          targetRuns: targetRuns,
          result: result,
          battingTeamId: innings['batting_team_id'] as String?,
          fieldingTeamId: innings['fielding_team_id'] as String?,
          lastBowlerId: bowlerId,
          currentOverBowlerId:
              isLegal && (currentLegalBalls + 1) % 6 == 0 ? null : bowlerId,
          lastCompletedOverBowlerId: isLegal && (currentLegalBalls + 1) % 6 == 0
              ? bowlerId
              : current.lastCompletedOverBowlerId);
      await _client.from('innings').update({
        'total_runs': score.runs,
        'wickets': score.wickets,
        'legal_balls': score.legalBalls,
        'status': score.inningsComplete ? 'completed' : 'live',
      }).eq('id', innings['id']);
      await _client
          .from('matches')
          .update({'status': 'live'})
          .eq('id', matchId)
          .eq('status', 'scheduled');
      if (score.matchComplete) {
        await _client
            .from('matches')
            .update({
              'status': 'completed',
              'completed_at': DateTime.now().toUtc().toIso8601String()
            })
            .eq('id', matchId);
      } else {
        await _client
            .from('matches')
            .update({'status': 'live'})
            .eq('id', matchId);
      }
      return score;
    } on PostgrestException catch (error) {
      throw MatchRepositoryException(error.message);
    }
  }

  Match _matchFromRow(Map<String, dynamic> row, Map<String, String> names) =>
      Match(
        id: row['id'] as String,
        clubId: row['club_id'] as String,
        homeTeamId: row['home_team_id'] as String,
        awayTeamId: row['away_team_id'] as String,
        homeTeamName: names[row['home_team_id']] ?? 'Home team',
        awayTeamName: names[row['away_team_id']] ?? 'Away team',
        rulesetId: row['ruleset_id'] as String,
        status: _status(row['status'] as String),
        createdBy: row['created_by'] as String,
        scheduledAt: row['scheduled_at'] == null
            ? null
            : DateTime.parse(row['scheduled_at'] as String).toLocal(),
        venue: row['venue'] as String?,
      );

  InningsResult _resultFor({
    required int? targetRuns,
    required int runs,
    required int wickets,
    required int legalBalls,
    required int maxOvers,
    required int maxWickets,
  }) {
    if (targetRuns == null) return InningsResult.none;
    if (runs >= targetRuns) return InningsResult.chasingTeamWonByWickets;
    if (wickets >= maxWickets || legalBalls >= maxOvers * 6) {
      if (runs == targetRuns - 1) return InningsResult.tie;
      return InningsResult.defendingTeamWonByRuns;
    }
    return InningsResult.none;
  }

  MatchStatus _status(String value) => switch (value) {
        'scheduled' => MatchStatus.scheduled,
        'live' => MatchStatus.live,
        'completed' => MatchStatus.completed,
        'abandoned' => MatchStatus.abandoned,
        'no_result' => MatchStatus.noResult,
        'cancelled' => MatchStatus.cancelled,
        _ => MatchStatus.draft,
      };

  CricketRole _roleFromDatabase(String value) => switch (value) {
        'batter' => CricketRole.batter,
        'bowler' => CricketRole.bowler,
        'wicketkeeper' => CricketRole.wicketkeeper,
        _ => CricketRole.allRounder,
      };

  Map<String, dynamic> _mapValue(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  int _intValue(dynamic value, {int fallback = 0}) => switch (value) {
        int integer => integer,
        num number => number.toInt(),
        _ => fallback,
      };
}
