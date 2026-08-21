import '../models/club.dart';

abstract interface class ClubRepository {
  Future<List<Club>> listClubs({required String userId});

  Future<bool> isClubAdmin({required String clubId, required String userId});

  Future<Club> createClub({
    required String ownerId,
    required String name,
    required String location,
  });

  Future<List<Player>> listPlayers({required String clubId});

  Future<Player> createPlayer({
    required String clubId,
    required String displayName,
    required CricketRole cricketRole,
  });
}

class ClubRepositoryException implements Exception {
  const ClubRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
