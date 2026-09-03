import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_auth_app/models/club.dart';
import 'package:mobile_auth_app/screens/app_menu_screen.dart';
import 'package:mobile_auth_app/screens/match_scoring_screen.dart';
import 'package:mobile_auth_app/services/auth_service.dart';
import 'package:mobile_auth_app/services/club_repository.dart';
import 'package:mobile_auth_app/services/mock_auth_gateway.dart';
import 'package:mobile_auth_app/services/mock_club_repository.dart';
import 'package:mobile_auth_app/services/mock_match_repository.dart';
import 'package:mobile_auth_app/services/match_repository.dart';

void main() {
  testWidgets('scoring screen remains bounded with player selectors',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService(gateway: MockAuthGateway());
    addTearDown(auth.dispose);
    await auth.sendOtp('+61412345678');
    await auth.verifyOtp('123456');

    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: auth.userId!,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          Provider<MatchRepository>.value(value: repository),
        ],
        child: MaterialApp(
          home: MatchScoringScreen(match: match),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Score match'), findsOneWidget);
    expect(find.text('Changes only after a wicket or retirement'),
        findsNWidgets(2));
    expect(find.byType(DropdownButtonFormField<Player>), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Striker'));
    await tester.tap(find.byType(DropdownButtonFormField<Player>).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('wicket popup requires the incoming batter', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService(gateway: MockAuthGateway());
    addTearDown(auth.dispose);
    await auth.sendOtp('+61412345678');
    await auth.verifyOtp('123456');

    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: auth.userId!,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          Provider<MatchRepository>.value(value: repository),
        ],
        child: MaterialApp(home: MatchScoringScreen(match: match)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wicket'));
    await tester.pumpAndSettle();

    expect(find.text('Choose incoming batter'), findsOneWidget);
    expect(find.text('Aashish Karki: Bowled'), findsOneWidget);
    await tester.tap(find.text('Nabin Gurung'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('0/1'), findsOneWidget);
    expect((await repository.getScore(matchId: match.id)).wickets, 1);
    expect(find.text('Nabin Gurung'), findsOneWidget);
    expect(find.text('Aashish Karki'), findsNothing);
  });

  testWidgets('retirement changes the striker without adding a wicket',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService(gateway: MockAuthGateway());
    addTearDown(auth.dispose);
    await auth.sendOtp('+61412345678');
    await auth.verifyOtp('123456');

    final repository = MockMatchRepository();
    final match = await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: auth.userId!,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          Provider<MatchRepository>.value(value: repository),
        ],
        child: MaterialApp(home: MatchScoringScreen(match: match)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retired hurt'));
    await tester.pumpAndSettle();

    expect(find.text('Choose incoming batter'), findsOneWidget);
    expect(find.text('Aashish Karki: Retired hurt'), findsOneWidget);
    await tester.tap(find.text('Nabin Gurung'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('0/0'), findsOneWidget);
    expect((await repository.getScore(matchId: match.id)).wickets, 0);
    expect(find.text('Nabin Gurung'), findsOneWidget);
    expect(find.text('Aashish Karki'), findsNothing);
  });

  testWidgets('fixtures route can open scoring in a compact viewport',
      (tester) async {
    final auth = AuthService(gateway: MockAuthGateway());
    addTearDown(auth.dispose);
    await auth.sendOtp('+61412345678');
    await auth.verifyOtp('123456');

    final repository = MockMatchRepository();
    await repository.createMatch(
      clubId: 'club-sydney',
      homeTeamId: 'team-hawks',
      awayTeamId: 'team-strikers',
      rulesetCode: 'club-t20',
      createdBy: auth.userId!,
    );
    final clubs = MockClubRepository();
    await tester.binding.setSurfaceSize(const Size(800, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          Provider<ClubRepository>.value(value: clubs),
          Provider<MatchRepository>.value(value: repository),
        ],
        child: const MaterialApp(home: AppMenuScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fixtures'));
    await tester.pumpAndSettle();
    expect(find.text('Himalayan Hawks vs Gurkha Strikers'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Himalayan Hawks vs Gurkha Strikers'));
    await tester.pumpAndSettle();

    expect(find.text('Score match'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fixture dialog can create a match without lifecycle errors',
      (tester) async {
    final auth = AuthService(gateway: MockAuthGateway());
    addTearDown(auth.dispose);
    await auth.sendOtp('+61412345678');
    await auth.verifyOtp('123456');

    final repository = MockMatchRepository();
    final clubs = MockClubRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          Provider<ClubRepository>.value(value: clubs),
          Provider<MatchRepository>.value(value: repository),
        ],
        child: const MaterialApp(home: AppMenuScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fixtures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create fixture'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Venue (optional)'),
      '  Local Oval  ',
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Himalayan Hawks vs Gurkha Strikers'), findsOneWidget);
    expect(find.textContaining('Local Oval'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
