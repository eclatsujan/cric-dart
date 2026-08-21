import '../models/match.dart';
import '../models/team.dart';
import '../models/club.dart';
import 'match_repository.dart';

class MockMatchRepository implements MatchRepository {
  final List<Team> _teams = const [
    Team(
        id: 'team-hawks',
        clubId: 'club-sydney',
        name: 'Himalayan Hawks',
        season: '2025-26'),
    Team(
        id: 'team-strikers',
        clubId: 'club-sydney',
        name: 'Gurkha Strikers',
        season: '2025-26'),
    Team(
        id: 'team-eagles',
        clubId: 'club-sydney',
        name: 'Everest Eagles',
        season: '2025-26'),
    Team(
        id: 'team-kings',
        clubId: 'club-sydney',
        name: 'Kathmandu Kings',
        season: '2025-26'),
  ];

  final List<Match> _matches = [];
  final Map<String, MatchScore> _scores = {};
  final Map<String, List<_RecordedDelivery>> _deliveries = {};
  final Map<String, List<Player>> _teamPlayers = {
    'team-hawks': [
      const Player(
          id: 'mock-hawks-1',
          clubId: 'club-sydney',
          displayName: 'Aashish Karki',
          cricketRole: CricketRole.allRounder),
      const Player(
          id: 'mock-hawks-2',
          clubId: 'club-sydney',
          displayName: 'Bibek Shrestha',
          cricketRole: CricketRole.batter),
      const Player(
          id: 'mock-hawks-3',
          clubId: 'club-sydney',
          displayName: 'Nabin Gurung',
          cricketRole: CricketRole.wicketkeeper),
      ...List.generate(
        8,
        (index) => Player(
          id: 'mock-hawks-${index + 4}',
          clubId: 'club-sydney',
          displayName: 'Hawks Player ${index + 4}',
          cricketRole: CricketRole.allRounder,
        ),
      ),
    ],
    'team-strikers': [
      const Player(
          id: 'mock-strikers-1',
          clubId: 'club-sydney',
          displayName: 'Suman Thapa',
          cricketRole: CricketRole.bowler),
      const Player(
          id: 'mock-strikers-2',
          clubId: 'club-sydney',
          displayName: 'Prakash Rai',
          cricketRole: CricketRole.batter),
      const Player(
          id: 'mock-strikers-3',
          clubId: 'club-sydney',
          displayName: 'Rojan Adhikari',
          cricketRole: CricketRole.allRounder),
      ...List.generate(
        8,
        (index) => Player(
          id: 'mock-strikers-${index + 4}',
          clubId: 'club-sydney',
          displayName: 'Strikers Player ${index + 4}',
          cricketRole: CricketRole.allRounder,
        ),
      ),
    ],
  };
  var _nextId = 1;

  @override
  Future<List<Team>> listTeams({required String clubId}) async =>
      List.unmodifiable(_teams.where((team) => team.clubId == clubId));

  @override
  Future<List<Match>> listMatches({required String clubId}) async =>
      List.unmodifiable(_matches.where((match) => match.clubId == clubId));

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
    final teams = _teams.where((team) => team.clubId == clubId).toList();
    if (homeTeamId == awayTeamId) {
      throw const MatchRepositoryException('Choose two different teams.');
    }
    Team findTeam(String id) => teams.firstWhere(
          (team) => team.id == id,
          orElse: () => throw const MatchRepositoryException(
              'Both teams must belong to this Club.'),
        );
    final home = findTeam(homeTeamId);
    final away = findTeam(awayTeamId);
    final match = Match(
      id: 'match-local-${_nextId++}',
      clubId: clubId,
      homeTeamId: home.id,
      awayTeamId: away.id,
      homeTeamName: home.name,
      awayTeamName: away.name,
      rulesetId: rulesetCode,
      status: MatchStatus.scheduled,
      createdBy: createdBy,
      scheduledAt: scheduledAt,
      venue: venue,
    );
    _matches.add(match);
    _scores[match.id] = MatchScore(
      runs: 0,
      wickets: 0,
      legalBalls: 0,
      inningsNumber: 1,
      battingTeamId: home.id,
      fieldingTeamId: away.id,
    );
    _deliveries[match.id] = [];
    return match;
  }

  @override
  Future<MatchScore> getScore({required String matchId}) async =>
      _scores[matchId] ?? const MatchScore(runs: 0, wickets: 0, legalBalls: 0);

  @override
  Future<MatchScore> startNextInnings({
    required String matchId,
    required String battingTeamId,
    required String fieldingTeamId,
    required String recordedBy,
  }) async {
    final current = await getScore(matchId: matchId);
    if (!current.inningsComplete) {
      throw const MatchRepositoryException(
          'The current innings must be completed first.');
    }
    if (current.inningsNumber >= 2 ||
        battingTeamId == fieldingTeamId ||
        battingTeamId != current.fieldingTeamId ||
        fieldingTeamId != current.battingTeamId) {
      throw const MatchRepositoryException(
          'The second innings must reverse the batting and fielding teams.');
    }
    final next = MatchScore(
      runs: 0,
      wickets: 0,
      legalBalls: 0,
      maxOvers: current.maxOvers,
      maxWickets: current.maxWickets,
      inningsNumber: 2,
      battingTeamId: battingTeamId,
      fieldingTeamId: fieldingTeamId,
    );
    _scores[matchId] = next;
    _deliveries[matchId] = [];
    return next;
  }

  @override
  Future<List<Player>> listTeamPlayers({required String teamId}) async =>
      List.unmodifiable(_teamPlayers[teamId] ?? const []);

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
    final current = await getScore(matchId: matchId);
    if (current.inningsComplete) {
      throw const MatchRepositoryException(
          'This innings is complete: 20 overs or 10 wickets reached.');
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
      throw const MatchRepositoryException('Extras must add at least one run.');
    }
    final deliveries = _deliveries[matchId] ??= [];
    if (current.currentOverBowlerId != null &&
        current.currentOverBowlerId != bowlerId) {
      throw const MatchRepositoryException(
          'The same bowler must complete the current over.');
    }
    if (current.currentOverBowlerId == null &&
        current.lastCompletedOverBowlerId == bowlerId) {
      throw const MatchRepositoryException(
          'A bowler cannot bowl consecutive overs.');
    }
    final effectiveDismissal =
        dismissalKind ?? (wicket ? DismissalKind.bowled : null);
    final countsAsWicket = effectiveDismissal != null &&
        effectiveDismissal != DismissalKind.retiredHurt;
    final isLegal = extraType != DeliveryExtraType.wide &&
        extraType != DeliveryExtraType.noBall;
    final overNumber = current.legalBalls ~/ 6;
    final next = MatchScore(
      runs: current.runs + batterRuns + normalizedExtraRuns,
      wickets: current.wickets + (countsAsWicket ? 1 : 0),
      legalBalls: current.legalBalls + (isLegal ? 1 : 0),
      maxOvers: current.maxOvers,
      maxWickets: current.maxWickets,
      inningsNumber: current.inningsNumber,
      battingTeamId: current.battingTeamId,
      fieldingTeamId: current.fieldingTeamId,
      lastBowlerId: bowlerId,
      currentOverBowlerId:
          isLegal && (current.legalBalls + 1) % 6 == 0 ? null : bowlerId,
      lastCompletedOverBowlerId: isLegal && (current.legalBalls + 1) % 6 == 0
          ? bowlerId
          : current.lastCompletedOverBowlerId,
    );
    _scores[matchId] = next;
    deliveries.add(_RecordedDelivery(
        bowlerId: bowlerId, overNumber: overNumber, isLegal: isLegal));
    return next;
  }
}

class _RecordedDelivery {
  const _RecordedDelivery(
      {required this.bowlerId,
      required this.overNumber,
      required this.isLegal});

  final String bowlerId;
  final int overNumber;
  final bool isLegal;
}
