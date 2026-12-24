#!/usr/bin/env bash
# Compila QuickJS-NG para Android y lo deja como jniLibs/arm64-v8a/libqjs.so.
# Uso: tool/build_qjs.sh
# Requiere el NDK y el cmake del SDK de Android.
set -euo pipefail

QJS_VERSION=0.18.0
NDK_VERSION=28.2.13676358
CMAKE_VERSION=3.22.1
ABI=arm64-v8a
MIN_API=24

SDK="${ANDROID_HOME:-$HOME/Android}"
NDK="$SDK/ndk/$NDK_VERSION"
CMAKE="$SDK/cmake/$CMAKE_VERSION/bin/cmake"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/android/app/src/main/jniLibs/$ABI"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/src" "$WORK/build"

curl -fsSL "https://github.com/quickjs-ng/quickjs/archive/refs/tags/v$QJS_VERSION.tar.gz" \
  | tar -xz -C "$WORK/src" --strip-components=1

# max-page-size: Android 15+ puede usar páginas de 16 KB.
"$CMAKE" -S "$WORK/src" -B "$WORK/build" \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI="$ABI" \
  -DANDROID_PLATFORM="android-$MIN_API" \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_EXE_LINKER_FLAGS="-Wl,-z,max-page-size=16384"
"$CMAKE" --build "$WORK/build" --target qjs_exe -j "$(nproc)"

mkdir -p "$OUT"
cp "$WORK/build/qjs" "$OUT/libqjs.so"
"$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" "$OUT/libqjs.so"
echo "OK: $OUT/libqjs.so"
