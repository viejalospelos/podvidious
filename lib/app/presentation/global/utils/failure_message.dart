import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/generated/translations.g.dart';

String failureMessage(Translations t, Failure failure) {
  final errors = t.errors;
  final detail = failure.detail;

  return switch (failure.code) {
    FailureCode.instanceUnreachable => errors.instanceUnreachable,
    FailureCode.instanceError => errors.instanceError(detail: detail),
    FailureCode.notInvidious => errors.notInvidious,
    FailureCode.invalidInstanceUrl => errors.invalidInstanceUrl,
    FailureCode.browserUnavailable => errors.browserUnavailable,
    FailureCode.invalidToken => errors.invalidToken,
    FailureCode.sessionExpired => errors.sessionExpired,
    FailureCode.missingPermission => errors.missingPermission,
    FailureCode.tokenNotRevoked => errors.tokenNotRevoked,
    FailureCode.playlistUrl => errors.playlistUrl,
    FailureCode.membersOnly => t.global.reasonMembers,
    FailureCode.noAudio => errors.noAudio,
    FailureCode.cancelled => errors.cancelled,
    FailureCode.nothingDownloaded => errors.nothingDownloaded,
    FailureCode.updateHashMismatch => errors.updateHashMismatch(detail: detail),
    FailureCode.updateNoEjsVersion => errors.updateNoEjsVersion,
    FailureCode.engine => detail,
  };
}
