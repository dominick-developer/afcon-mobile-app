class Tournament {
  final String id;
  final String name;
  final String season;
  final String status;
  Tournament({required this.id, required this.name, required this.season, required this.status});
  factory Tournament.fromJson(Map<String, dynamic> j) => Tournament(
    id: j['id'], name: j['name'], season: j['season'], status: j['status'],
  );
}

class Team {
  final String id;
  final String name;
  final String? code;
  final String? logoUrl;
  Team({required this.id, required this.name, this.code, this.logoUrl});
  factory Team.fromJson(Map<String, dynamic> j) => Team(
    id: j['id'], name: j['name'], code: j['code'], logoUrl: j['logoUrl'],
  );
}

class MatchScore {
  final int homeScore;
  final int awayScore;
  MatchScore({required this.homeScore, required this.awayScore});
  factory MatchScore.fromJson(Map<String, dynamic> j) =>
    MatchScore(homeScore: j['homeScore'] ?? 0, awayScore: j['awayScore'] ?? 0);
}

class FootballMatch {
  final String id;
  final Team homeTeam;
  final Team awayTeam;
  final DateTime kickoffAt;
  final String status;
  final String? round;
  final MatchScore? score;
  final String? venueName;

  FootballMatch({
    required this.id, required this.homeTeam, required this.awayTeam,
    required this.kickoffAt, required this.status, this.round, this.score, this.venueName,
  });

  factory FootballMatch.fromJson(Map<String, dynamic> j) => FootballMatch(
    id: j['id'],
    homeTeam: Team.fromJson(j['homeTeam']),
    awayTeam: Team.fromJson(j['awayTeam']),
    kickoffAt: DateTime.parse(j['kickoffAt']),
    status: j['status'],
    round: j['round'],
    score: j['score'] != null ? MatchScore.fromJson(j['score']) : null,
    venueName: j['venue']?['name'],
  );
}

class Standing {
  final Team team;
  final String groupName;
  final int played, won, drawn, lost, goalsFor, goalsAgainst, points;
  Standing({
    required this.team, required this.groupName, required this.played,
    required this.won, required this.drawn, required this.lost,
    required this.goalsFor, required this.goalsAgainst, required this.points,
  });
  factory Standing.fromJson(Map<String, dynamic> j) => Standing(
    team: Team.fromJson(j['team']),
    groupName: j['groupName'],
    played: j['played'], won: j['won'], drawn: j['drawn'], lost: j['lost'],
    goalsFor: j['goalsFor'], goalsAgainst: j['goalsAgainst'], points: j['points'],
  );
}
