/// Si un vídeo se puede descargar y, si no, por qué.
enum VideoAvailability {
  available,

  /// En directo: la app no hace streaming.
  live,

  /// Directo o estreno programado.
  upcoming,

  /// Ya emitido, pero YouTube aún no lo ha terminado de procesar.
  processing,

  /// Solo para quienes pagan la suscripción del canal.
  membersOnly,
}
