class AuthUser {
  final String id;
  final String? email;
  final String? phone;
  final List<String> roles;
  final String? accountType;
  final String? dashboardDestination;

  AuthUser({
    required this.id,
    this.email,
    this.phone,
    required this.roles,
    this.accountType,
    this.dashboardDestination,
  });

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    id: j['id'] as String,
    email: j['email'] as String?,
    phone: j['phone'] as String?,
    roles: (j['roles'] as List? ?? []).map((e) => e.toString()).toList(),
    accountType: j['accountType'] as String?,
    dashboardDestination: j['dashboardDestination'] as String?,
  );
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    return AuthResponse(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}