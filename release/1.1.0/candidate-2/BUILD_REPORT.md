# Build report – IELTS Vocabulary Master 1.1.0 RC2 (testing candidate 2)

_Built 2026-12-01 on branch `feature/advanced-speaking-writing` (local only). Not merged, not tagged, not pushed,
not published as a GitHub Release. Source: commit `75b6cc2` – the APK was built from that exact working tree
(the commit only added these report files on top)._

| Item | Value |
|---|---|
| File | `IELTS_Vocabulary_Master_1.1.0_RC2.apk` (universal: arm64-v8a, armeabi-v7a, x86_64) |
| Size | 85,987,593 bytes |
| SHA-256 | `8e8200ac4be4548fcae93bf727fc4465529c1988ac098e9fd02e82541d92e609` (also in `SHA256.txt`) |
| Package | `com.ieltsvocabulary.master` (unchanged) |
| versionName / versionCode | **1.1.0 / 8** (1.0.5 = 6, 1.1.0 testing build = 7) |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 |
| Toolchain | Flutter 3.41.4 (stable), Dart 3.11, Temurin JDK 21, Android build-tools 37.0.0-rc2 |
| Command | `flutter build apk --release` |

## Signature (`apksigner verify --verbose --print-certs`)

* Verified using v2 scheme: **true**; number of signers: 1.
* Signer certificate SHA-256: `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2`
  – **identical** to v1.0.0–v1.0.5 and to the 1.1.0 testing build (checked on both files the same day),
  so RC2 installs as an update and keeps user data.
* The signing key was not changed, not copied into the repository and not uploaded anywhere.

## Permissions (`aapt2 dump badging` / `dump permissions`)

`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `RECORD_AUDIO` (Speaking practice, asked only when the
user starts recording) and the AndroidX-generated `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
**No `INTERNET` permission** – the app cannot go online. Same permission set as the 1.1.0 testing build.

## Bundled content (read from inside the APK)

| Asset | Size (bytes) |
|---|---:|
| `assets/db/vocab.db` (vocabulary database, unchanged since 1.0.x) | 33,046,528 |
| `assets/content/manifest.json` | 713 |
| `assets/content/packs/speaking-core.json` (v7, 418 lessons) | 1,677,603 |
| `assets/content/packs/writing-core.json` (v6, 95 lessons) | 1,038,975 |
| `assets/content/packs/forecast-2026-q4.json` (v6, 52 lessons) | 445,843 |

ZIP integrity: all 173 entries opened and read completely, 0 errors. Each pack carries a SHA-256 checksum that
the app verifies before import; pack versions are higher than in the testing build, so an upgrade re-imports them.

## Code changes since the 1.1.0 testing build

1. **Fix – app could stay on the splash screen forever after an update.** If the user pressed Back (or Android
   destroyed the screen) while the first launch after an update was importing lessons, the process stayed alive
   with an unfinished SQLite transaction; on the next launch every query waited for it. Release builds of sqflite
   do not roll such a transaction back by default. `AppDatabase.openForApp` now re-opens the user database with
   `rollbackActiveTransactionOnOpen: true` and closes it before anything else (the interrupted import is simply
   redone), and the two read-only start-up checks use private, non-shared connections.
   Reproduced on the emulator with the unfixed build (still on the splash after 90 s) and verified fixed.
2. **Faster lesson import** – lessons and their keyword links are inserted in one batch instead of one platform
   call per row. First launch after upgrading from 1.0.5 on the emulator: about 32 s before → 13–15 s after.
3. **Speaking hub "Cụm từ đã lưu" tile** – the "due" line counted phrases saved from Writing lessons too, so the
   tile could say "0 saved · 1 due". It now counts Speaking phrases only (the review screen still covers all).
   Regression assertions added to `test/db/lessons_test.dart`.
4. Content: 276 lessons more than the testing build (see `CONTENT_REPORT.md`), stricter validators and the
   generated audit documents in `docs/`.

No new dependencies. No Firebase, Supabase, cloud speech, online AI or translation, remote download or login.

## Older files

`release/1.1.0/IELTS_Vocabulary_Master_1.1.0_testing.apk`, `release/1.1.0/interim/` and all `release/*v1.0.*.apk`
files were not modified. During this session the RC2 file in this folder was rebuilt three times before any report
was written (each time after a fix found in testing); only the final binary above was reported and it is the one
all final checks in `TEST_REPORT.md` ran on.
