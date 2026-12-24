/// Sesión en la instancia. La app nunca ve la contraseña.
class Session {
  const Session({
    required this.token,
    required this.sessionId,
    required this.username,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    token: json['token'] as String,
    sessionId: json['sessionId'] as String,
    username: json['username'] as String,
  );

  /// Lo que va en `Authorization: Bearer`, tal como lo entrega Invidious.
  final String token;

  /// Identifica el token en la instancia, para poder revocarlo.
  final String sessionId;
  final String username;

  Map<String, dynamic> toJson() => {
    'token': token,
    'sessionId': sessionId,
    'username': username,
  };
}
