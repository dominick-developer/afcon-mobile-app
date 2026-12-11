class FanTeam {
  final String id;
  final String name;
  final String? code;

  FanTeam({required this.id, required this.name, this.code});

  factory FanTeam.fromJson(Map<String, dynamic> j) => FanTeam(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        code: j['code'] as String?,
      );
}

class FanPreferences {
  final String language;
  final List<FanTeam> favouriteTeams;
  final List<String> interests;
  final Map<String, dynamic> notificationSettings;

  FanPreferences({
    required this.language,
    required this.favouriteTeams,
    required this.interests,
    required this.notificationSettings,
  });

  factory FanPreferences.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] is Map<String, dynamic>)
        ? j['data'] as Map<String, dynamic>
        : j;
    return FanPreferences(
      language: data['language'] as String? ?? 'sw',
      favouriteTeams: (data['favouriteTeams'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(FanTeam.fromJson)
          .toList(),
      interests: (data['interests'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      notificationSettings:
          (data['notificationSettings'] as Map<String, dynamic>?) ?? {},
    );
  }

  static const List<String> availableInterests = [
    'Football News',
    'Match Updates',
    'Tourism',
    'Events',
    'Shopping',
    'Community',
    'Accommodation',
    'Transport',
    'Business Discovery',
  ];
}