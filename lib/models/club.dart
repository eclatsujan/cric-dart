enum CricketRole { batter, bowler, allRounder, wicketkeeper }

enum ClubStatus { pending, active, suspended, archived }

extension ClubStatusLabel on ClubStatus {
  String get label => switch (this) {
        ClubStatus.pending => 'Pending approval',
        ClubStatus.active => 'Active',
        ClubStatus.suspended => 'Suspended',
        ClubStatus.archived => 'Archived',
      };
}

extension CricketRoleLabel on CricketRole {
  String get label => switch (this) {
        CricketRole.batter => 'Batter',
        CricketRole.bowler => 'Bowler',
        CricketRole.allRounder => 'All-rounder',
        CricketRole.wicketkeeper => 'Wicketkeeper',
      };

  String get databaseValue => switch (this) {
        CricketRole.batter => 'batter',
        CricketRole.bowler => 'bowler',
        CricketRole.allRounder => 'all_rounder',
        CricketRole.wicketkeeper => 'wicketkeeper',
      };
}

class Club {
  const Club({
    required this.id,
    required this.name,
    required this.location,
    required this.ownerId,
    this.status = ClubStatus.active,
  });

  final String id;
  final String name;
  final String location;
  final String ownerId;
  final ClubStatus status;

  bool get isPending => status == ClubStatus.pending;
}

class Player {
  const Player({
    required this.id,
    required this.clubId,
    required this.displayName,
    required this.cricketRole,
  });

  final String id;
  final String clubId;
  final String displayName;
  final CricketRole cricketRole;
}
