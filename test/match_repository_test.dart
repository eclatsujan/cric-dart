import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_auth_app/services/mock_match_repository.dart';
import 'package:mobile_auth_app/models/match.dart';

void main() {
  Future<MatchScore> startChase(MockMatchRepository repository, Match match,
      {required int firstInningsRuns}) async {
    for (var wicket = 0; wicket < 10; wicket++) {
      await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: wicket < 6 ? 'mock-strikers-1' : 'mock-strikers-2',
        batterRuns: wicket == 0 ? firstInningsRuns : 0,
        wicket: true,
        recordedBy: 'mock-user',
      );
    }
    return repository.startNextInnings(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      fieldingTeamId: match.homeTeamId,
      recordedBy: 'mock-user',
    );
  }

  test('creates a fixture between two different Club teams', () async {
    final repository = MockMatchRepository();

    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    expect(match.homeTeamName, 'Himalayan Hawks');
    expect(match.awayTeamName, 'Gurkha Strikers');
    expect((await repository.listMatches(clubId: 'club-sydney')).single, match);
  });

  test('rejects a fixture with the same team twice', () async {
    final repository = MockMatchRepository();

    expect(
      () => repository.createMatch(
        clubId: 'club-sydney',
        homeTeamId: 'team-hawks',
        awayTeamId: 'team-hawks',
        rulesetCode: 'club-t20',
        createdBy: 'mock-user',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('admin scoring records runs, wickets, and legal balls', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    final score = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.homeTeamId,
      strikerId: 'mock-hawks-1',
      nonStrikerId: 'mock-hawks-2',
      bowlerId: 'mock-strikers-1',
      batterRuns: 4,
      wicket: false,
      recordedBy: 'mock-user',
    );
    expect(score.runs, 4);
    expect(score.wickets, 0);
    expect(score.legalBalls, 1);
    expect((await repository.listMatches(clubId: 'club-sydney')).single.status,
        MatchStatus.live);
  });

  test('completing the chase moves a match into history', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    final secondInnings = await startChase(repository, match,
        firstInningsRuns: 0);
    final completed = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      strikerId: 'mock-strikers-1',
      nonStrikerId: 'mock-strikers-2',
      bowlerId: 'mock-hawks-1',
      batterRuns: 1,
      wicket: false,
      recordedBy: 'mock-user',
    );

    expect(secondInnings.targetRuns, 1);
    expect(completed.matchComplete, isTrue);
    expect((await repository.listMatches(clubId: 'club-sydney')).single.status,
        MatchStatus.completed);
  });

  test('does not allow an eleventh wicket', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    for (var wicket = 0; wicket < 10; wicket++) {
      await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: wicket < 6 ? 'mock-strikers-1' : 'mock-strikers-2',
        batterRuns: 0,
        wicket: true,
        recordedBy: 'mock-user',
      );
    }

    expect(
      () => repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: 'mock-strikers-1',
        batterRuns: 0,
        wicket: true,
        recordedBy: 'mock-user',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('rejects the same bowler from consecutive overs', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    for (var ball = 0; ball < 6; ball++) {
      await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: 'mock-strikers-1',
        batterRuns: 0,
        wicket: false,
        recordedBy: 'mock-user',
      );
    }

    expect(
      () => repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: 'mock-strikers-1',
        batterRuns: 0,
        wicket: false,
        recordedBy: 'mock-user',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('wides and no-balls add runs without using legal balls', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    final wide = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.homeTeamId,
      strikerId: 'mock-hawks-1',
      nonStrikerId: 'mock-hawks-2',
      bowlerId: 'mock-strikers-1',
      batterRuns: 0,
      wicket: false,
      recordedBy: 'mock-user',
      extraType: DeliveryExtraType.wide,
      extraRuns: 1,
    );
    final noBall = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.homeTeamId,
      strikerId: 'mock-hawks-1',
      nonStrikerId: 'mock-hawks-2',
      bowlerId: 'mock-strikers-1',
      batterRuns: 4,
      wicket: false,
      recordedBy: 'mock-user',
      extraType: DeliveryExtraType.noBall,
      extraRuns: 1,
    );

    expect(wide.runs, 1);
    expect(wide.legalBalls, 0);
    expect(noBall.runs, 6);
    expect(noBall.legalBalls, 0);
  });

  test('LBW is recorded as a wicket', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    final score = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.homeTeamId,
      strikerId: 'mock-hawks-1',
      nonStrikerId: 'mock-hawks-2',
      bowlerId: 'mock-strikers-1',
      batterRuns: 0,
      wicket: true,
      dismissalKind: DismissalKind.lbw,
      recordedBy: 'mock-user',
    );

    expect(score.wickets, 1);
    expect(score.legalBalls, 1);
  });

  test('plays a second innings with the teams reversed', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );

    for (var wicket = 0; wicket < 10; wicket++) {
      await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.homeTeamId,
        strikerId: 'mock-hawks-1',
        nonStrikerId: 'mock-hawks-2',
        bowlerId: wicket < 6 ? 'mock-strikers-1' : 'mock-strikers-2',
        batterRuns: 0,
        wicket: true,
        recordedBy: 'mock-user',
      );
    }

    final secondInnings = await repository.startNextInnings(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      fieldingTeamId: match.homeTeamId,
      recordedBy: 'mock-user',
    );

    expect(secondInnings.inningsNumber, 2);
    expect(secondInnings.battingTeamId, match.awayTeamId);
    expect(secondInnings.fieldingTeamId, match.homeTeamId);

    final score = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      strikerId: 'mock-strikers-1',
      nonStrikerId: 'mock-strikers-2',
      bowlerId: 'mock-hawks-1',
      batterRuns: 1,
      wicket: false,
      recordedBy: 'mock-user',
    );
    expect(score.inningsNumber, 2);
    expect(score.runs, 1);
    expect(score.legalBalls, 1);
  });

  test('ends a limited-overs chase when the target is reached', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );
    final innings = await startChase(repository, match, firstInningsRuns: 100);

    final score = await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      strikerId: 'mock-strikers-1',
      nonStrikerId: 'mock-strikers-2',
      bowlerId: 'mock-hawks-1',
      batterRuns: 101,
      wicket: false,
      recordedBy: 'mock-user',
    );

    expect(innings.targetRuns, 101);
    expect(score.runs, 101);
    expect(score.inningsComplete, isTrue);
    expect(score.matchComplete, isTrue);
    expect(score.result, InningsResult.chasingTeamWonByWickets);
    expect(
      () => repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.awayTeamId,
        strikerId: 'mock-strikers-1',
        nonStrikerId: 'mock-strikers-2',
        bowlerId: 'mock-hawks-1',
        batterRuns: 1,
        wicket: false,
        recordedBy: 'mock-user',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('reports a defending win when the chase finishes below target', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );
    await startChase(repository, match, firstInningsRuns: 100);

    for (var wicket = 0; wicket < 10; wicket++) {
      final score = await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.awayTeamId,
        strikerId: 'mock-strikers-1',
        nonStrikerId: 'mock-strikers-2',
        bowlerId: wicket < 6 ? 'mock-hawks-1' : 'mock-hawks-2',
        batterRuns: wicket == 0 ? 99 : 0,
        wicket: true,
        recordedBy: 'mock-user',
      );
      if (wicket == 9) {
        expect(score.result, InningsResult.defendingTeamWonByRuns);
        expect(score.matchComplete, isTrue);
      }
    }
  });

  test('reports a tie when the chase equals the first innings score', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );
    await startChase(repository, match, firstInningsRuns: 100);

    await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.awayTeamId,
      strikerId: 'mock-strikers-1',
      nonStrikerId: 'mock-strikers-2',
      bowlerId: 'mock-hawks-1',
      batterRuns: 100,
      wicket: false,
      recordedBy: 'mock-user',
    );
    MatchScore? finalScore;
    for (var wicket = 0; wicket < 10; wicket++) {
      finalScore = await repository.recordDelivery(
        matchId: match.id,
        battingTeamId: match.awayTeamId,
        strikerId: 'mock-strikers-1',
        nonStrikerId: 'mock-strikers-2',
        bowlerId: wicket < 5 ? 'mock-hawks-1' : 'mock-hawks-2',
        batterRuns: 0,
        wicket: true,
        recordedBy: 'mock-user',
      );
    }

    expect(finalScore!.result, InningsResult.tie);
    expect(finalScore.matchComplete, isTrue);
  });

  test('notifies other viewers when a delivery changes the score', () async {
    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: 'mock-user',
    );
    final changes = repository.watchMatchChanges(matchId: match.id);
    final change = expectLater(changes, emits(null));

    await repository.recordDelivery(
      matchId: match.id,
      battingTeamId: match.homeTeamId,
      strikerId: 'mock-hawks-1',
      nonStrikerId: 'mock-hawks-2',
      bowlerId: 'mock-strikers-1',
      batterRuns: 4,
      wicket: false,
      recordedBy: 'mock-user',
    );

    await change;
  });
}
