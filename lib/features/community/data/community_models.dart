class PostAuthor {
  final String id, fullName;
  final String? avatarUrl;
  PostAuthor({required this.id, required this.fullName, this.avatarUrl});
  factory PostAuthor.fromJson(Map<String, dynamic> j) => PostAuthor(
    id: j['id'], fullName: j['fullName'] ?? 'Anonymous',
    avatarUrl: j['avatarUrl'],
  );
}

class Post {
  final String id, content;
  final DateTime createdAt;
  final PostAuthor author;
  final int commentCount, reactionCount;
  final Map<String, dynamic> reactions;

  Post({
    required this.id, required this.content, required this.createdAt,
    required this.author, required this.commentCount,
    required this.reactionCount, required this.reactions,
  });

  factory Post.fromJson(Map<String, dynamic> j) => Post(
    id: j['id'], content: j['content'],
    createdAt: DateTime.parse(j['createdAt']),
    author: PostAuthor.fromJson(j['author'] as Map<String, dynamic>),
    commentCount: j['commentCount'] ?? 0,
    reactionCount: j['reactionCount'] ?? 0,
    reactions: (j['reactions'] as Map?)?.cast<String, dynamic>() ?? {},
  );
}

class PostComment {
  final String id, content;
  final DateTime createdAt;
  final String userId;
  PostComment({required this.id, required this.content, required this.createdAt, required this.userId});
  factory PostComment.fromJson(Map<String, dynamic> j) => PostComment(
    id: j['id'], content: j['content'],
    createdAt: DateTime.parse(j['createdAt']),
    userId: j['userId'] ?? '',
  );
}

class FanGroup {
  final String id, name;
  final String? description;
  final int memberCount;
  FanGroup({required this.id, required this.name, this.description, required this.memberCount});
  factory FanGroup.fromJson(Map<String, dynamic> j) => FanGroup(
    id: j['id'], name: j['name'], description: j['description'],
    memberCount: j['memberCount'] ?? 0,
  );
}

class MatchPrediction {
  final String id, matchId;
  final int predictedHomeScore, predictedAwayScore;
  MatchPrediction({
    required this.id, required this.matchId,
    required this.predictedHomeScore, required this.predictedAwayScore,
  });
  factory MatchPrediction.fromJson(Map<String, dynamic> j) => MatchPrediction(
    id: j['id'], matchId: j['matchId'],
    predictedHomeScore: j['predictedHomeScore'],
    predictedAwayScore: j['predictedAwayScore'],
  );
}
