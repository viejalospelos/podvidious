/// Si un error de YouTube (lo repiten Invidious y yt-dlp) es el de los vídeos
/// para miembros del canal. La API no tiene ningún campo que los marque.
bool isMembersOnlyError(String message) => RegExp(
  "members-only|channel's members",
  caseSensitive: false,
).hasMatch(message);
