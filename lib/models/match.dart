enum MatchStatus {
  draft,
  scheduled,
  live,
  completed,
  abandoned,
  noResult,
  cancelled
}

enum DeliveryExtraType { none, wide, noBall, bye, legBye, penalty }

extension DeliveryExtraTypeLabel on DeliveryExtraType {
  String get label => switch (this) {
        DeliveryExtraType.none => 'None',
        DeliveryExtraType.wide => 'Wide',
        DeliveryExtraType.noBall => 'No ball',
        DeliveryExtraType.bye => 'Bye',
        DeliveryExtraType.legBye => 'Leg bye',
        DeliveryExtraType.penalty => 'Penalty',
      };

  String get databaseValue => switch (this) {
        DeliveryExtraType.none => 'none',
        DeliveryExtraType.wide => 'wide',
        DeliveryExtraType.noBall => 'no_ball',
        DeliveryExtraType.bye => 'bye',
        DeliveryExtraType.legBye => 'leg_bye',
        DeliveryExtraType.penalty => 'penalty',
      };
}

enum DismissalKind {
  bowled,
  caught,
  caughtAndBowled,
  lbw,
  runOut,
  stumped,
  hitWicket,
  retiredHurt,
}

extension DismissalKindLabel on DismissalKind {
  String get label => switch (this) {
        DismissalKind.bowled => 'Bowled',
        DismissalKind.caught => 'Caught',
        DismissalKind.caughtAndBowled => 'Caught and bowled',
        DismissalKind.lbw => 'LBW',
        DismissalKind.runOut => 'Run out',
        DismissalKind.stumped => 'Stumped',
        DismissalKind.hitWicket => 'Hit wicket',
        DismissalKind.retiredHurt => 'Retired hurt',
      };

  String get databaseValue => switch (this) {
        DismissalKind.bowled => 'bowled',
        DismissalKind.caught => 'caught',
        DismissalKind.caughtAndBowled => 'caught_and_bowled',
        DismissalKind.lbw => 'lbw',
        DismissalKind.runOut => 'run_out',
        DismissalKind.stumped => 'stumped',
        DismissalKind.hitWicket => 'hit_wicket',
        DismissalKind.retiredHurt => 'retired_hurt',
      };
}

extension MatchStatusLabel on MatchStatus {
  String get label => switch (this) {
        MatchStatus.draft => 'Draft',
        MatchStatus.scheduled => 'Scheduled',
        MatchStatus.live => 'Live',
        MatchStatus.completed => 'Completed',
        MatchStatus.abandoned => 'Abandoned',
        MatchStatus.noResult => 'No result',
        MatchStatus.cancelled => 'Cancelled',
      };
}

class Match {
  const Match({
    required this.id,
    required this.clubId,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.rulesetId,
    required this.status,
    required this.createdBy,
    this.scheduledAt,
    this.venue,
  });

  final String id;
  final String clubId;
  final String homeTeamId;
  final String awayTeamId;
  final String homeTeamName;
  final String awayTeamName;
  final String rulesetId;
  final MatchStatus status;
  final String createdBy;
  final DateTime? scheduledAt;
  final String? venue;
}

class MatchScore {
  const MatchScore(
      {required this.runs,
      required this.wickets,
      required this.legalBalls,
      this.maxOvers = 20,
      this.maxWickets = 10,
      this.inningsNumber = 1,
      this.battingTeamId,
      this.fieldingTeamId,
      this.lastBowlerId,
      this.currentOverBowlerId,
      this.lastCompletedOverBowlerId});

  final int runs;
  final int wickets;
  final int legalBalls;
  final int maxOvers;
  final int maxWickets;
  final int inningsNumber;
  final String? battingTeamId;
  final String? fieldingTeamId;
  final String? lastBowlerId;
  final String? currentOverBowlerId;
  final String? lastCompletedOverBowlerId;

  bool get inningsComplete =>
      wickets >= maxWickets || legalBalls >= maxOvers * 6;

  String get oversDisplay => '${legalBalls ~/ 6}.${legalBalls % 6}';
}
