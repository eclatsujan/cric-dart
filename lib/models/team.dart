class Team {
  const Team({
    required this.id,
    required this.clubId,
    required this.name,
    this.season,
  });

  final String id;
  final String clubId;
  final String name;
  final String? season;
}
