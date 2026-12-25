import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/services/members_only.dart';

/// Códigos que lanza `engine.py`, con un dato opcional tras `:`.
const _codes = {
  'PODVIDIOUS_PLAYLIST': FailureCode.playlistUrl,
  'PODVIDIOUS_NO_AUDIO': FailureCode.noAudio,
  'PODVIDIOUS_CANCELLED': FailureCode.cancelled,
  'PODVIDIOUS_NOTHING_DOWNLOADED': FailureCode.nothingDownloaded,
  'PODVIDIOUS_HASH': FailureCode.updateHashMismatch,
  'PODVIDIOUS_NO_EJS_VERSION': FailureCode.updateNoEjsVersion,
};

Failure engineFailure(String message) {
  // Este lo lanza yt-dlp, no `engine.py`.
  if (isMembersOnlyError(message)) {
    return const Failure(FailureCode.membersOnly);
  }

  final match = RegExp(r'(PODVIDIOUS_[A-Z_]+)(?::(\S+))?').firstMatch(message);
  final code = _codes[match?.group(1)];

  return code == null
      ? Failure(FailureCode.engine, message)
      : Failure(code, match!.group(2) ?? '');
}
