import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/session.dart';

abstract class SessionRepository {
  Future<Session?> load();

  /// Abre en el navegador la página de la instancia que pide autorización.
  Future<Either<Failure, void>> startLogin(String instanceUrl);

  /// Enlaces `podvidious://` que recibe la app.
  Stream<Uri> get links;

  /// Comprueba y guarda el token que trae [link]. Devuelve `null` si no responde
  /// a un inicio de sesión pedido desde la app.
  Future<Either<Failure, Session>?> completeLogin(String instanceUrl, Uri link);

  /// Borra la sesión local. Devuelve si además se pudo revocar en la instancia.
  Future<bool> logout(String instanceUrl, Session session);
}
