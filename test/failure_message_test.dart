import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/presentation/global/utils/failure_message.dart';

void main() {
  test('todos los fallos tienen texto en cada idioma', () {
    for (final locale in AppLocale.values) {
      final t = locale.buildSync();
      for (final code in FailureCode.values) {
        final message = failureMessage(t, Failure(code, 'detalle'));

        expect(message, isNotEmpty, reason: '${locale.languageCode} $code');
        expect(message, isNot(contains('{')), reason: '$code');
      }
    }
  });
}
