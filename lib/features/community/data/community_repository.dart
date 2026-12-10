import '../../../core/api/api_client.dart';
import 'community_models.dart';

class CommunityRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Post>> listPosts({int page = 1}) async {
    final r = await _dio.get('/community/posts', queryParameters: { 'page': page, 'limit': 20 });
    final data = (r.data['data'] as Map<String, dynamic>);
    return (data['items'] as List).map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getPost(String id) async {
    final r = await _dio.get('/community/posts/$id');
    return (r.data['data'] as Map).cast<String, dynamic>();
  }

  Future<void> createPost(String content) async {
    await _dio.post('/community/posts', data: { 'content': content });
  }

  Future<void> comment(String postId, String content) async {
    await _dio.post('/community/posts/$postId/comments', data: { 'content': content });
  }

  Future<void> react(String postId, String type) async {
    await _dio.post('/community/posts/$postId/reactions', data: { 'reactionType': type });
  }

  Future<void> report(String targetType, String targetId, String reason, {String? details}) async {
    await _dio.post('/community/reports', data: {
      'targetType': targetType, 'targetId': targetId, 'reason': reason,
      if (details != null) 'details': details,
    });
  }

  Future<List<FanGroup>> listFanGroups() async {
    final r = await _dio.get('/community/fan-groups');
    return (r.data['data'] as List).map((e) => FanGroup.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createFanGroup(String name, {String? description}) async {
    await _dio.post('/community/fan-groups', data: {
      'name': name, if (description != null) 'description': description,
    });
  }

  Future<void> joinFanGroup(String groupId) async {
    await _dio.post('/community/fan-groups/$groupId/join');
  }

  Future<List<MatchPrediction>> myPredictions() async {
    final r = await _dio.get('/community/predictions/me');
    return (r.data['data'] as List).map((e) => MatchPrediction.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> submitPrediction(String matchId, int home, int away) async {
    await _dio.post('/community/predictions', data: {
      'matchId': matchId,
      'predictedHomeScore': home.toString(),
      'predictedAwayScore': away.toString(),
    });
  }
}
