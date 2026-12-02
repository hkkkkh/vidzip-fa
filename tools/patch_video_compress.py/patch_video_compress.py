#!/usr/bin/env python3
"""Patch video_compress 3.1.4's Android build for AGP 9 / Gradle 9.

The plugin ships a Groovy build.gradle pinned to AGP 8.1.1, Kotlin
1.9.10, compileSdk 34, the error-deprecated kotlinOptions DSL and
the removed lintOptions DSL. Under the Flutter 3.50 template
(AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0) that build fails at
configuration time, so patch it in CI after `flutter pub get`:

- AGP 8.1.1 -> 9.3.1, Kotlin 1.9.10 -> 2.4.20
- compileSdk 34 -> 36
- kotlinOptions { jvmTarget = "1.8" } -> kotlin { compilerOptions
  { jvmTarget = JvmTarget.JVM_1_8 } } (kotlinOptions is an error
  in KGP 2.x, same as the app's own kotlinOptions was)
- lintOptions { disable ... } -> lint { disable ... }
  (lintOptions was removed in AGP 9)

Fails loudly if any anchor is missing or the plugin dir is absent.
"""

import glob
import os
import sys

HOME = os.path.expanduser("~")


def patch_file(path, subs, label):
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()
    orig = text
    for old, new in subs:
        if old not in text:
            sys.exit(f"PATCH FAIL [{label}]: anchor not found in {path}:\n{old!r}")
        text = text.replace(old, new, 1)
    if text != orig:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        print(f"patched {label}: {path}")
    else:
        print(f"no change {label}: {path}")


def main():
    pub_cache = os.path.join(HOME, ".pub-cache", "hosted", "pub.dev")
    cands = sorted(glob.glob(os.path.join(pub_cache, "video_compress-*")))
    if not cands:
        sys.exit("PATCH FAIL: video_compress not found in pub cache")
    plugin = cands[-1]
    gradle = os.path.join(plugin, "android", "build.gradle")
    if not os.path.isfile(gradle):
        sys.exit(f"PATCH FAIL: no build.gradle in {plugin}/android")

    patch_file(
        gradle,
        [
            (
                "classpath 'com.android.tools.build:gradle:8.1.1'",
                "classpath 'com.android.tools.build:gradle:9.3.1'",
            ),
            ("ext.kotlin_version = '1.9.10'", "ext.kotlin_version = '2.4.20'"),
            ("compileSdk 34", "compileSdk 36"),
            (
                '    kotlinOptions {\n        jvmTarget = "1.8"\n    }',
                "    kotlin {\n"
                "        compilerOptions {\n"
                "            jvmTarget = "
                "org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_1_8\n"
                "        }\n"
                "    }",
            ),
            (
                "    lintOptions {\n        disable 'InvalidPackage'\n    }",
                "    lint {\n        disable 'InvalidPackage'\n    }",
            ),
        ],
        "video_compress build.gradle",
    )

    with open(gradle, "r", encoding="utf-8") as f:
        after = f.read()
    for bad in ("8.1.1", "1.9.10", "kotlinOptions", "lintOptions"):
        if bad in after:
            sys.exit(f"PATCH FAIL: leftover {bad!r} in {gradle}")
    print("video_compress patch OK")


if __name__ == "__main__":
    main()
