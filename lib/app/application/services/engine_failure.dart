import 'package:podtube/app/core/failure/failure.dart';

/// Códigos que lanza `engine.py`, con un dato opcional tras `:`.
const _codes = {
  'PODTUBE_PLAYLIST': FailureCode.playlistUrl,
  'PODTUBE_NOTHING_DOWNLOADED': FailureCode.nothingDownloaded,
  'PODTUBE_HASH': FailureCode.updateHashMismatch,
  'PODTUBE_NO_EJS_VERSION': FailureCode.updateNoEjsVersion,
};

Failure engineFailure(String message) {
  final match = RegExp(r'(PODTUBE_[A-Z_]+)(?::(\S+))?').firstMatch(message);
  final code = _codes[match?.group(1)];

  return code == null
      ? Failure(FailureCode.engine, message)
      : Failure(code, match!.group(2) ?? '');
}
