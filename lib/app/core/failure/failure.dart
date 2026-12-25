/// Qué ha fallado. El texto para el usuario se traduce al mostrarlo.
enum FailureCode {
  instanceUnreachable,
  instanceError,
  notInvidious,
  invalidInstanceUrl,
  browserUnavailable,
  invalidToken,
  sessionExpired,
  missingPermission,
  tokenNotRevoked,
  playlistUrl,
  membersOnly,
  noAudio,
  cancelled,
  nothingDownloaded,
  updateHashMismatch,
  updateNoEjsVersion,

  /// Error del motor de descarga sin código propio: se enseña tal cual.
  engine,
}

class Failure {
  const Failure(this.code, [this.detail = '']);

  final FailureCode code;
  final String detail;
}
