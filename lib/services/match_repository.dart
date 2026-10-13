import '../models/match.dart';
import '../models/club.dart';
import '../models/team.dart';

abstract interface class MatchRepository {
  Future<List<Team>> listTeams({String? clubId});

  Future<List<Match>> listMatches({String? clubId});

  Future<Match> createMatch({
    required String clubId,
    required String homeTeamId,
    required String awayTeamId,
    required String rulesetCode,
    required String createdBy,
    DateTime? scheduledAt,
    String? venue,
  });

  Future<MatchScore> getScore({required String matchId});

  Stream<void> watchMatchChanges({required String matchId});

  Future<MatchScore> startNextInnings({
    required String matchId,
    required String battingTeamId,
    required String fieldingTeamId,
    required String recordedBy,
  });

  Future<List<Player>> listTeamPlayers({required String teamId});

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
  });
}

class MatchRepositoryException implements Exception {
  const MatchRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
