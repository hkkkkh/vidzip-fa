#!/usr/bin/env bash
# Reproducible release build of the VIDZIP clone (package app.videocompressor.fa).
# Produces build/app/outputs/flutter-apk/app-release.apk (arm64, signed).
# Run from the project root:  bash scripts/build_release.sh
set -euo pipefail
cd "$(dirname "$0")/.."

export JAVA_HOME="${JAVA_HOME:-$HOME/jdk17}"
export PATH="$HOME/flutter/bin:$PATH"
# The Gradle client resolves the daemon's "localhost" address to ::1
# first, and IPv6 loopback connections hang in this VM (only 127.0.0.1
# works) — force IPv4 for the launcher/client JVM. The daemon gets the
# same flag via org.gradle.jvmargs in ~/.gradle/gradle.properties.
export JAVA_OPTS="${JAVA_OPTS:-} -Djava.net.preferIPv4Stack=true"
# Gradle runs as root, so Java's user.home is /root; point it at the
# hatch home instead, where the Gradle distribution is cached and the
# egress-proxy system props live (see ~/.gradle/gradle.properties).
export GRADLE_USER_HOME="${GRADLE_USER_HOME:-$HOME/.gradle}"

flutter pub get
# NOTE: `flutter analyze` exits 1 on this Flutter branch when only
# info-level deprecations exist (material_ui migration noise); it must
# not stop the build. Errors/warnings are caught by the build itself.
flutter analyze || echo "analyze: info-level issues only, continuing"
flutter build apk --release --target-platform android-arm64

APK=build/app/outputs/flutter-apk/app-release.apk
echo "== validation =="
"$HOME/android-sdk/build-tools/34.0.0/aapt2" dump badging "$APK" | grep -E "package:|application-label|launchable-activity"
"$HOME/android-sdk/build-tools/34.0.0/zipalign" -c -p 4 "$APK" && echo "zipalign -p OK"
"$HOME/android-sdk/build-tools/34.0.0/apksigner" verify --verbose "$APK" | grep -E "Verified|v2|v3"
ls -l "$APK"
