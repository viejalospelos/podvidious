import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/services/members_only.dart';

/// Códigos que lanza `engine.py`, con un dato opcional tras `:`.
const _codes = {
  'PODTUBE_PLAYLIST': FailureCode.playlistUrl,
  'PODTUBE_NO_AUDIO': FailureCode.noAudio,
  'PODTUBE_CANCELLED': FailureCode.cancelled,
  'PODTUBE_NOTHING_DOWNLOADED': FailureCode.nothingDownloaded,
  'PODTUBE_HASH': FailureCode.updateHashMismatch,
  'PODTUBE_NO_EJS_VERSION': FailureCode.updateNoEjsVersion,
};

Failure engineFailure(String message) {
  // Este lo lanza yt-dlp, no `engine.py`.
  if (isMembersOnlyError(message)) {
    return const Failure(FailureCode.membersOnly);
  }

  final match = RegExp(r'(PODTUBE_[A-Z_]+)(?::(\S+))?').firstMatch(message);
  final code = _codes[match?.group(1)];

  return code == null
      ? Failure(FailureCode.engine, message)
      : Failure(code, match!.group(2) ?? '');
}
