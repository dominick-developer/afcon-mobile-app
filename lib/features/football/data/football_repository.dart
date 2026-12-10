import '../../../core/api/api_client.dart';
import 'football_models.dart';

class FootballRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Tournament>> listTournaments() async {
    final r = await _dio.get('/football/tournaments');
    final data = (r.data['data'] as List);
    return data.map((e) => Tournament.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<FootballMatch>> listMatches({String? status}) async {
    final r = await _dio.get('/football/matches', queryParameters: {
      if (status != null) 'status': status,
    });
    final data = (r.data['data'] as List);
    return data.map((e) => FootballMatch.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FootballMatch> getMatch(String id) async {
    final r = await _dio.get('/football/matches/$id');
    return FootballMatch.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Standing>> listStandings({String? tournamentId, String? groupName}) async {
    final r = await _dio.get('/football/standings', queryParameters: {
      if (tournamentId != null) 'tournamentId': tournamentId,
      if (groupName != null) 'groupName': groupName,
    });
    final data = (r.data['data'] as List);
    return data.map((e) => Standing.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Team>> listTeams() async {
    final r = await _dio.get('/football/teams');
    final data = (r.data['data'] as List);
    return data.map((e) => Team.fromJson(e as Map<String, dynamic>)).toList();
  }
  /// Returns raw match data with events, statistics, venue
  Future<Map<String, dynamic>> getMatchRaw(String id) async {
    final r = await _dio.get('/football/matches/$id');
    return (r.data['data'] as Map).cast<String, dynamic>();
  }
}