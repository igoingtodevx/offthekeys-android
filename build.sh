#!/usr/bin/env bash
# Prepare or build the exact upstream version used by Offthekeys.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMIT=f77871bd97b9441b3315a1abe4ce22986937923a
TAG=v6.4.0
MODE="${1:---unsigned}"
case "$MODE" in --prepare-only|--unsigned) ;; *) echo "Usage: $0 [--prepare-only|--unsigned]" >&2; exit 2;; esac
WORK="${OFFTHEKEYS_BUILD_DIR:-$ROOT/work}"
mkdir -p "$WORK" "$ROOT/dist"
# Always start from a new checkout. Never overwrite an existing working tree.
SRC="$(mktemp -d "$WORK/source-XXXXXX")"
git clone --quiet --depth 1 --branch "$TAG" https://github.com/DevEmperor/DictateKeyboard.git "$SRC"
cd "$SRC"
[ "$(git rev-parse HEAD)" = "$COMMIT" ] || { echo "Unexpected upstream commit" >&2; exit 1; }
git apply --check "$ROOT/patches/offthekeys-6.4.0.patch"
git apply "$ROOT/patches/offthekeys-6.4.0.patch"
echo "Prepared source: $SRC"
[ "$MODE" = --prepare-only ] && exit 0

: "${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK directory}"
export ANDROID_HOME
SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
NDK_VERSION="$(grep '^ndk ' gradle/tools.versions.toml | sed -E 's/.*"(.*)".*/\1/')"
CMAKE_VERSION="$(grep '^cmake ' gradle/tools.versions.toml | sed -E 's/.*"(.*)".*/\1/')"
BUILD_TOOLS="$(grep '^buildTools ' gradle/tools.versions.toml | sed -E 's/.*"(.*)".*/\1/')"
"$SDKMANAGER" --install "platforms;android-36" "build-tools;$BUILD_TOOLS" "ndk;$NDK_VERSION" "cmake;$CMAKE_VERSION"
printf 'sdk.dir=%s\n' "$ANDROID_HOME" > local.properties
bash tools/fetch-sherpa-onnx.sh
bash tools/bergamot/build-android.sh arm64-v8a
./gradlew --no-daemon --console=plain --max-workers=2 -Dorg.gradle.jvmargs="-Xmx5g -XX:+UseParallelGC" \
  -Pkotlin.compiler.execution.strategy=in-process :app:assembleRelease
mapfile -t APK < <(find app/build/outputs/apk/release -maxdepth 1 -name '*-unsigned.apk')
[ "${#APK[@]}" = 1 ] || { echo "Expected exactly one unsigned APK" >&2; exit 1; }
OUT="$ROOT/dist/Offthekeys-6.4.0-offthekeys.1-arm64-unsigned.apk"
cp "${APK[0]}" "$SRC/stripped.apk"
zip -q -d "$SRC/stripped.apk" 'lib/armeabi-v7a/*' 'lib/x86_64/*' || true
"$ANDROID_HOME/build-tools/$BUILD_TOOLS/zipalign" -P 16 -f 4 "$SRC/stripped.apk" "$OUT"
(cd "$ROOT/dist" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256")
echo "Unsigned APK: $OUT"
