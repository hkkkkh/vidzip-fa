# VIDZIP clone — build notes

Clean-room Persian clone of "Compress Video - Video Reducer" 1.0.2
(Dev Nascimento, `com.nascimento.compress_video`). Built from scratch in
Flutter; no code or binary assets copied from the original. The patched
build of the original is blocked by its PairIP licence check, so this
clone exists instead — see `../video-reducer-fa/investigation.md` §11.

## Identity

- Display name: **VIDZIP** (launcher label, AndroidManifest).
- Version: **1.0.0** (versionName), **versionCode 1** (`pubspec.yaml`:
  `version: 1.0.0+1`).
- Package id: **app.videocompressor.fa** — deliberately NOT the old
  VIDZIP app's package, so the two apps can sit side by side.
- Deliverable: `~/workspace/your_files/compress-video-fa-clone-1.0.0.apk`
  (single .apk, arm64, signed).

## What it is

- Flutter 3.50.0, Dart 3.14.0 (`~/flutter`), JDK 17 (`~/jdk17`),
  Android SDK `~/android-sdk` (build-tools 34.0.0 used for validation).
- Engine: `ffmpeg_kit_flutter_full_gpl` 6.0.3 (libx264) — real on-device
  compression, two-pass for target file size.
- UI: Persian only, RTL, Vazirmatn font bundled (`assets/fonts/`).
- Screens (faithful to the original, per its string catalogue in
  libapp.so + Play screenshots + the user's own screenshots):
  Home (hero card, stats card when history exists, History pill),
  compression page (preview card with size badge, tabs Quick / File
  size / Resolution, Low/Medium/High, 25/16/10 MB presets + Custom,
  144/240/360/480/720/1080p, Save pill, progress dialog, result
  dialog), Saved Files history (cards with play/rename/save/share/
  delete, Share All / Delete All / Rate App), video player + detail
  (name, sizes, path, same five actions), Settings (Theme System/Light/
  Dark, Language = فارسی only, Privacy Policy, Rate App, Share App,
  Version, Reset Settings). Dialogs: delete confirmations, rename,
  custom size, theme/language pickers, privacy text, permission-denied
  and error snackbars.
- Omitted by design (clone has no ads / no paid tier): the Premium
  banner on Home, the PREMIUM card in Settings, the ad banner, and all
  purchase/billing strings.
- Launcher icon: redrawn fresh with PIL (`tools/make_icons.py`) —
  green circle, white rounded-square camera + triangle lens + green
  double-headed arrow; same composition as the original's icon,
  drawn from scratch, no copied pixels.

## Build

```sh
bash scripts/build_release.sh   # pub get + analyze + release apk + validation
```

- Signing: `android/videocompressor-fa.keystore` (alias
  `videocompressorfa`), credentials in `android/keystore.properties`.
  SHA-256 cert fingerprint:
  `97:42:42:9D:0F:B7:DE:B8:8C:1E:D6:69:25:51:C6:EE:19:02:25:17:82:1C:20:CE:5E:6F:40:14:FE:65:EF:63`
- Gradle heap is capped at `-Xmx2g` in `android/gradle.properties`
  (VM has ~8 GB RAM; the template's `-Xmx8G` would thrash).
- minSdk 24 (ffmpeg_kit requirement), targetSdk = Flutter default.
- Validation after build: `aapt2 dump badging` (package, version,
  label VIDZIP), `zipalign -c -p 4` (Flutter sets
  extractNativeLibs=false, so .so files must be 4096-byte aligned),
  `apksigner verify` (v2+v3).

## GitHub Actions build (2026-12-02)

Local Gradle builds are blocked on this VM (Kotlin Gradle Plugin
2.2.20's `ProjectIsolationStartParameterAccessorG76` calls
`StartParameterInternal.getIsolatedProjects()` returning
`BuildOption$Value`, which no longer exists in Gradle 9.x — verified
by javap on the canonical jars; the FUS metrics guard
`kotlin.collectFusMetrics.enabled` is the only in-code kill-switch).
So the release APK is built on GitHub Actions instead (same route as
Mornye): repo `hkkkkh/vidzip-fa` (public), workflow
`.github/workflows/build-apk.yml`, trigger push to `main` (or manual
dispatch). The workflow:

- checks out, sets up Temurin JDK 17 + Flutter stable,
- downloads the 3 Vazirmatn TTFs from upstream master and verifies
  their sha256 (Regular b69fd4c6…, Medium b986623e…, Bold f635fdbe…),
- regenerates all launcher icons with `tools/make_icons.py`
  (pip install pillow),
- installs Gradle 9.5.0, regenerates the wrapper, installs
  `platforms;android-36`, `build-tools;36.0.0`, `ndk;28.2.13676358`,
- `flutter pub get`, `flutter build apk --release
  --target-platform android-arm64`, verifies with apksigner +
  `zipalign -c -p 4`, publishes `vidzip-fa-1.0.0-arm64.apk` as the
  `v1.0.0` release asset.

The repo holds NO secrets: no keystore, no `keystore.properties`
(the release signing config falls back to the debug signing config
when `keystore.properties` is absent — see
`android/app/build.gradle.kts`). The CI APK is therefore
debug-signed; after download it is re-signed locally with
`android/videocompressor-fa.keystore` (fingerprint above) via
zipalign + apksigner before delivery.

## Audit 2026-12-02 (screen-by-screen review vs the original)

Before the GitHub build, every page/widget was re-checked against
the original's string catalogue (raw `libapp.so` grep — the earlier
10,023-string walk had missed short labels), its resources and the
two user screenshots + five Play screenshots. Fixes applied:

- `formatBytesShort` returned Latin "20.7 MB" — now full Persian
  units + Persian digits (delegates to `formatBytes`); affects the
  preview badge, history-card sizes and the stats card.
- Settings rows used hardcoded white text/icons — invisible in the
  light theme; now theme-aware (white/black87, icon colours, section
  header accentLight in dark / brand in light).
- Result dialog never re-appeared on a second compression in the
  same page session (`_resultShown` never reset) — fixed.
- Stale cancel flag: `_cancelRequested` was never cleared at the
  start of `startCompression` — fixed.
- Theme picker showed short labels; the original's dialog options
  are the full sentences ("Follow system theme" / "Always use dark
  theme" / "Always use light theme") — now full sentences, and
  `S.alwaysUseLightTheme` was added.
- File-size pills row could overflow on narrow phones (Persian
  "۲۵ مگابایت" is wider than the original's "25 mB") — now a Wrap.
- Save pill 220 → 160 wide (matches the Play screenshot).
- Preview centre play: circle button → bare white triangle (as in
  the original's preview).
- History-card filename: 1 line + ellipsis → wraps to 2 lines (as
  in the original's Saved Files screenshot).
- Controller error strings now use the `S` constants (were hardcoded
  Persian literals).
- Settings "Share App" used deprecated `Share.share` — now SharePlus.
- Quick compress and target-file-size no longer downscale the video
  (only the Resolution tab scales); default Quick level is Low
  (the original's Play screenshot shows Low selected) and its
  estimate factor is 0.70 (20.7 MB → ~14.5 MB in that screenshot).
- Tapping "Compress Videos" now offers the original's choice
  ("Select Video" / "Select Multiple" — both strings exist in the
  original's l10n); the controller threads `allowMultiple` through.
- `flutter analyze`: 0 errors, 0 warnings (27 info-level only:
  this Flutter branch's `material.dart` deprecation notices).

## Compression proof

The app's exact ffmpeg commands were run with system ffmpeg on a
generated test video (see `scripts/` output / the delivery report):
quick CRF 30 + scale, and two-pass target-size (16 MB preset math).
Outputs verified with ffprobe: smaller file, correct resolution,
playable.

## Known differences from the original (unrecoverable, noted)

- Exact paddings/spacings are close visual matches from screenshots,
  not measured values (compiled Dart has no layout constants to read).
- Light-theme exact colours were never screenshotted: white
  background + green primary used as the closest faithful equivalent.
- Settings rows below the fold (Share App, Version, Reset) are inferred
  from the string catalogue, not seen in the screenshot.
- The stats card ("N Total videos / X Total space saved") shows only
  when history is non-empty — inferred by reconciling the feature
  graphic (which shows it) with the user's fresh-install screenshot
  (which does not).
- The post-compression result dialog (sizes + Save to gallery / Share /
  Play / View in history) follows the brief + the original's action
  set; the original's exact completion UI was not screenshotted.
- Rate App opens the Play URL for `app.videocompressor.fa`, which is
  not published yet (dead link until published).
- No separate "history detail" page file exists in the original's code
  (only VideoHistoryPage + VideoHistoryCard); the detail view is the
  full-screen player with the same five actions, which is what the
  clone implements.
- The video picker is the Android system picker (same as the original's
  file-picker flow); batch selection shows a thumbnail strip above the
  preview.
