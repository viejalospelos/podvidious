import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/presentation/global/widgets/thumbnail.dart';

/// Un PNG de 1×1.
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

/// Imagen que falla las primeras [failures] veces, como una red que va y viene.
class FlakyImage extends ImageProvider<FlakyImage> {
  FlakyImage(this.failures);

  int failures;
  int loads = 0;

  @override
  Future<FlakyImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(FlakyImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    loads++;
    if (failures > 0) {
      failures--;
      throw Exception('sin red');
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(png));
  }
}

Widget app(Widget child, {bool visible = true}) => MaterialApp(
  home: Scaffold(
    body: TickerMode(enabled: visible, child: child),
  ),
);

void main() {
  final placeholder = find.byIcon(Icons.headphones);
  tearDown(() => Thumbnail.debugProvider = null);

  Future<void> wait(WidgetTester tester, Duration time) async {
    await tester.pump(time);
    await tester.runAsync(() => Future.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  testWidgets('tras un fallo vuelve a pedir la miniatura', (tester) async {
    final image = FlakyImage(1);
    Thumbnail.debugProvider = (_) => image;

    await tester.pumpWidget(app(const Thumbnail(url: 'http://casa/a.jpg')));
    await wait(tester, Duration.zero);
    expect(placeholder, findsOneWidget);

    await wait(tester, const Duration(seconds: 1));

    expect(image.loads, 2);
    expect(placeholder, findsNothing);
  });

  testWidgets('si se rinde, lo intenta otra vez al volver a verse', (
    tester,
  ) async {
    final image = FlakyImage(4);
    Thumbnail.debugProvider = (_) => image;
    const thumbnail = Thumbnail(url: 'http://casa/b.jpg');

    await tester.pumpWidget(app(thumbnail));
    for (final seconds in [0, 1, 4, 15]) {
      await wait(tester, Duration(seconds: seconds));
    }
    // El primer intento y tres más; no insiste indefinidamente.
    await wait(tester, const Duration(minutes: 5));
    expect(image.loads, 4);
    expect(placeholder, findsOneWidget);

    // Se va a otra pestaña y vuelve.
    await tester.pumpWidget(app(thumbnail, visible: false));
    await tester.pumpWidget(app(thumbnail));
    await wait(tester, Duration.zero);

    expect(image.loads, 5);
    expect(placeholder, findsNothing);
  });
}
