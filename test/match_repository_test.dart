import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_auth_app/services/mock_match_repository.dart';
import 'package:mobile_auth_app/models/match.dart';

void main() {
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
}
