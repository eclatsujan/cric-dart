import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_auth_app/models/club.dart';
import 'package:mobile_auth_app/services/mock_club_repository.dart';

void main() {
  test('mock repository creates a Club and a Club-scoped Player', () async {
    final repository = MockClubRepository(clubs: const [], players: const {});

    final club = await repository.createClub(
      ownerId: 'user-1',
      name: 'North Shore CC',
      location: 'Sydney, NSW',
    );
    final player = await repository.createPlayer(
      clubId: club.id,
      displayName: 'Jordan Lee',
      cricketRole: CricketRole.batter,
    );

    expect((await repository.listClubs(userId: 'user-1')).single.name,
        'North Shore CC');
    expect((await repository.listClubs(userId: 'user-1')).single.isPending,
        isTrue);
    expect((await repository.listPlayers(clubId: club.id)).single, player);
  });

  test('mock repository rejects players for an unknown Club', () async {
    final repository = MockClubRepository(clubs: const [], players: const {});

    expect(
      () => repository.createPlayer(
        clubId: 'missing',
        displayName: 'Jordan Lee',
        cricketRole: CricketRole.batter,
      ),
      throwsA(isA<Exception>()),
    );
  });
}
