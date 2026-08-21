import '../models/club.dart';
import 'club_repository.dart';

class MockClubRepository implements ClubRepository {
  MockClubRepository({List<Club>? clubs, Map<String, List<Player>>? players})
      : _clubs = List.of(clubs ?? _defaultClubs),
        _players = Map.of(players ?? _defaultPlayers);

  final List<Club> _clubs;
  final Map<String, List<Player>> _players;
  var _nextId = 1;

  static const _defaultClubs = [
    Club(
      id: 'club-sydney',
      name: 'Sydney Cricket Club',
      location: 'Sydney, NSW',
      ownerId: 'mock-user',
    ),
    // Synthetic development data inspired by Sydney's Nepali community cricket.
    Club(
      id: 'club-nepali-sydney-demo',
      name: 'Sydney Nepali Community Cricket Club (Demo)',
      location: 'Granville, Sydney, NSW',
      ownerId: 'mock-user',
    ),
  ];

  static const _defaultPlayers = {
    'club-sydney': [
      Player(
        id: 'player-1',
        clubId: 'club-sydney',
        displayName: 'Alex Morgan',
        cricketRole: CricketRole.allRounder,
      ),
      Player(
        id: 'player-2',
        clubId: 'club-sydney',
        displayName: 'Sam Taylor',
        cricketRole: CricketRole.bowler,
      ),
    ],
    // Names are fictional and are not an official tournament roster.
    'club-nepali-sydney-demo': [
      Player(
        id: 'nepali-player-1',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Aashish Karki',
        cricketRole: CricketRole.allRounder,
      ),
      Player(
        id: 'nepali-player-2',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Bibek Shrestha',
        cricketRole: CricketRole.batter,
      ),
      Player(
        id: 'nepali-player-3',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Nabin Gurung',
        cricketRole: CricketRole.wicketkeeper,
      ),
      Player(
        id: 'nepali-player-4',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Suman Thapa',
        cricketRole: CricketRole.bowler,
      ),
      Player(
        id: 'nepali-player-5',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Prakash Rai',
        cricketRole: CricketRole.batter,
      ),
      Player(
        id: 'nepali-player-6',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Rojan Adhikari',
        cricketRole: CricketRole.allRounder,
      ),
      Player(
        id: 'nepali-player-7',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Kiran Tamang',
        cricketRole: CricketRole.bowler,
      ),
      Player(
        id: 'nepali-player-8',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Dipesh Bista',
        cricketRole: CricketRole.batter,
      ),
      Player(
        id: 'nepali-player-9',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Manoj Khadka',
        cricketRole: CricketRole.bowler,
      ),
      Player(
        id: 'nepali-player-10',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Roshan Lama',
        cricketRole: CricketRole.allRounder,
      ),
      Player(
        id: 'nepali-player-11',
        clubId: 'club-nepali-sydney-demo',
        displayName: 'Sandesh KC',
        cricketRole: CricketRole.batter,
      ),
    ],
  };

  @override
  Future<List<Club>> listClubs({required String userId}) async {
    return List.unmodifiable(_clubs);
  }

  @override
  Future<bool> isClubAdmin(
          {required String clubId, required String userId}) async =>
      _clubs.any((club) => club.id == clubId && club.ownerId == userId);

  @override
  Future<Club> createClub({
    required String ownerId,
    required String name,
    required String location,
  }) async {
    final club = Club(
      id: 'club-local-${_nextId++}',
      name: name,
      location: location,
      ownerId: ownerId,
      status: ClubStatus.pending,
    );
    _clubs.add(club);
    _players[club.id] = [];
    return club;
  }

  @override
  Future<List<Player>> listPlayers({required String clubId}) async {
    return List.unmodifiable(_players[clubId] ?? const []);
  }

  @override
  Future<Player> createPlayer({
    required String clubId,
    required String displayName,
    required CricketRole cricketRole,
  }) async {
    if (!_clubs.any((club) => club.id == clubId)) {
      throw const ClubRepositoryException('Club was not found.');
    }
    final player = Player(
      id: 'player-local-${_nextId++}',
      clubId: clubId,
      displayName: displayName,
      cricketRole: cricketRole,
    );
    (_players[clubId] ??= []).add(player);
    return player;
  }
}
