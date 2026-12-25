import 'dart:convert';

import 'package:podvidious/app/application/models/session.dart';

const loginCallbackUrl = 'podvidious://auth';

/// Solo lo que la app necesita: leer, gestionar suscripciones y listas, y
/// revocar su propio token.
const loginScopes = [
  'GET:feed',
  'GET;POST;DELETE:subscriptions*',
  'GET;POST;DELETE:playlists*',
  'POST:tokens/unregister',
];

Uri authorizationUrl(String instanceUrl) =>
    Uri.parse('$instanceUrl/authorize_token').replace(
      queryParameters: {
        'scopes': loginScopes.join(','),
        'callback_url': loginCallbackUrl,
      },
    );

/// La sesión que trae el enlace de vuelta, o `null` si no es válido.
Session? sessionFromLink(Uri link) {
  if (link.scheme != 'podvidious' || link.host != 'auth') return null;

  // Invidious codifica el token antes de ponerlo en la URL, y así codificado
  // es como espera recibirlo.
  var token = link.queryParameters['token'];
  if (token == null) return null;
  if (token.startsWith('{')) token = Uri.encodeQueryComponent(token);

  try {
    final json = jsonDecode(Uri.decodeQueryComponent(token));
    final sessionId = (json as Map)['session'] as String;
    final username = link.queryParameters['username'] ?? '';

    return Session(
      token: token,
      sessionId: sessionId,
      username: Uri.decodeComponent(username),
    );
  } catch (_) {
    return null;
  }
}
