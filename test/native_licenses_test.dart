import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/presentation/global/utils/native_licenses.dart';

void main() {
  test('las licencias de lo nativo se cargan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerNativeLicenses();

    final packages = await LicenseRegistry.licenses
        .expand((entry) => entry.packages)
        .toList();

    expect(
      packages,
      containsAll(['yt-dlp', 'QuickJS-NG', 'Chaquopy', 'Python', 'OpenSSL']),
    );
  });
}
