#!/usr/bin/env python3
"""Patch ffmpeg_kit_flutter_full_gpl 6.0.3 for Flutter >= 3.22.

Flutter removed the v1 embedding (PluginRegistry.Registrar) and the
6.0.3 plugin still references it, so its Java code no longer compiles.
This script removes the v1-only code from the plugin's Java source in
the pub cache after `flutter pub get`:

1. Delete the registerWith(Registrar) v1 entry point.
2. Drop the Registrar parameter from init() and keep only the v2
   activityBinding path.
3. Update the onAttachedToActivity caller to the new init() signature.

Fails loudly if any anchor is missing, so a different plugin version
never passes silently unpatched.
"""

import glob
import os
import sys

OLD_REGISTER_WITH = '''    @SuppressWarnings("deprecation")
    public static void registerWith(final io.flutter.plugin.common.PluginRegistry.Registrar registrar) {
        final Context context = (registrar.activity() != null) ? registrar.activity() : registrar.context();
        if (context == null) {
            Log.w(LIBRARY_NAME, "FFmpegKitFlutterPlugin can not be registered without a context.");
            return;
        }
        FFmpegKitFlutterPlugin plugin = new FFmpegKitFlutterPlugin();
        plugin.init(registrar.messenger(), context, registrar.activity(), registrar, null);
    }

'''

OLD_INIT_SIG = ("    protected void init(final BinaryMessenger messenger, final Context context, "
                "final Activity activity, final io.flutter.plugin.common.PluginRegistry.Registrar registrar, "
                "final ActivityPluginBinding activityBinding) {")
NEW_INIT_SIG = ("    protected void init(final BinaryMessenger messenger, final Context context, "
                "final Activity activity, final ActivityPluginBinding activityBinding) {")

OLD_BRANCH = '''        if (registrar != null) {
            // V1 embedding setup for activity listeners.
            registrar.addActivityResultListener(this);
        } else {
            // V2 embedding setup for activity listeners.
            activityBinding.addActivityResultListener(this);
        }'''
NEW_BRANCH = '''        // V2 embedding setup for activity listeners.
        activityBinding.addActivityResultListener(this);'''

OLD_CALLER = ("init(flutterPluginBinding.getBinaryMessenger(), flutterPluginBinding.getApplicationContext(), "
              "activityPluginBinding.getActivity(), null, activityPluginBinding);")
NEW_CALLER = ("init(flutterPluginBinding.getBinaryMessenger(), flutterPluginBinding.getApplicationContext(), "
              "activityPluginBinding.getActivity(), activityPluginBinding);")


def find_plugin_file() -> str:
    pub_cache = os.environ.get("PUB_CACHE") or os.path.join(os.path.expanduser("~"), ".pub-cache")
    pattern = os.path.join(
        pub_cache, "hosted", "pub.dev", "ffmpeg_kit_flutter_full_gpl-*",
        "android", "src", "main", "java", "com", "arthenica", "ffmpegkit",
        "flutter", "FFmpegKitFlutterPlugin.java",
    )
    matches = sorted(glob.glob(pattern))
    if not matches:
        sys.exit(f"ffmpeg_kit plugin file not found under {pub_cache}")
    return matches[-1]


def main() -> None:
    path = find_plugin_file()
    src = open(path, encoding="utf-8").read()

    for label, old, new in [
        ("registerWith", OLD_REGISTER_WITH, ""),
        ("init signature", OLD_INIT_SIG, NEW_INIT_SIG),
        ("init branch", OLD_BRANCH, NEW_BRANCH),
        ("onAttachedToActivity caller", OLD_CALLER, NEW_CALLER),
    ]:
        if old not in src:
            sys.exit(f"PATCH FAILED: anchor not found for {label} in {path}")
        src = src.replace(old, new, 1)

    if "Registrar" in src:
        sys.exit(f"PATCH FAILED: Registrar still present in {path}")

    open(path, "w", encoding="utf-8").write(src)
    print(f"Patched {path}: v1 embedding removed.")


if __name__ == "__main__":
    main()
