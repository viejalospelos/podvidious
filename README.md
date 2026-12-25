# Podvidious

Cliente de Invidious para Android orientado a podcast: solo audio, primero descarga y luego reproduce. App personal.

## Requisitos

- Flutter 3.38.5 o posterior.
- SDK de Android con NDK 28.2.13676358 y CMake 3.22.1.
- Java 21.
- Python 3.13 en el `PATH` (lo usa Chaquopy al compilar).
- Un móvil de 64 bits con Android 7.0 o posterior.

## Después de clonar

El binario de QuickJS y el código generado no se guardan en git:

```bash
tool/build_qjs.sh
flutter pub get
dart run slang
dart run build_runner build --force-jit
```

`--force-jit` es necesario: sin él, `build_runner` falla con los *build hooks* de Dart 3.10.

Los dos últimos hay que repetirlos al cambiar las traducciones (`*.i18n.json`) o las clases de `freezed` y `drift`.

## Ejecutar

```bash
flutter run
```

## Tests

```bash
flutter test
python3 -B -m unittest discover -s test/python
```
