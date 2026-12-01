# Build report – IELTS Vocabulary Master 1.1.0 RC3 (testing candidate 3)

_Built 2026-12-01 on branch `feature/advanced-speaking-writing` (local only). Not merged, not tagged, not pushed,
not published as a GitHub Release. Source: commit `a353de3` – the APK was built from that exact working tree
(the bundled manifest, the three content packs and `vocab.db` inside the APK were compared byte-for-byte with the
committed files: all identical)._

| Item | Value |
|---|---|
| File | `IELTS_Vocabulary_Master_1.1.0_RC3.apk` (universal: arm64-v8a, armeabi-v7a, x86_64) |
| Size | 86,328,029 bytes (82.3 MB) |
| SHA-256 | `247ffe620cfb66fb3380c715a35bf73e0041241dc57a1eb3c84fb687241cc494` (also in `SHA256.txt`) |
| Package | `com.ieltsvocabulary.master` (unchanged) |
| versionName / versionCode | **1.1.0 / 9** (1.0.5 = 6, 1.1.0 testing build = 7, RC2 = 8) |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 |
| Toolchain | Flutter 3.41.4 (stable), Dart 3.11, Temurin JDK 21, Android build-tools 37.0.0-rc2 |
| Command | `flutter build apk --release` |

## Signature (`apksigner verify --verbose --print-certs`)

* Verified using v2 scheme: **true**; number of signers: 1.
* Signer certificate SHA-256: `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2`
  – **identical** to v1.0.0–v1.0.5, the 1.1.0 testing build and RC2, so RC3 installs as an update and keeps user data
  (confirmed on the emulator by `adb install -r` over all three older builds).
* The signing key was not changed, not copied into the repository and not uploaded anywhere.

## Permissions (`aapt2 dump badging` / `dump permissions`)

`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `RECORD_AUDIO` (Speaking practice, asked only when the
user starts recording) and the AndroidX-generated `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
**No `INTERNET` permission** – the app cannot go online. Same permission set as RC2.

## Bundled content (read from inside the APK)

| Asset | Size (bytes) |
|---|---:|
| `assets/db/vocab.db` (vocabulary database, unchanged since 1.0.x) | 33,046,528 |
| `assets/content/manifest.json` | 714 |
| `assets/content/packs/speaking-core.json` (**v8**, 462 lessons) | 2,072,126 |
| `assets/content/packs/writing-core.json` (**v7**, 166 lessons) | 1,775,097 |
| `assets/content/packs/forecast-2026-q4.json` (**v7**, 52 lessons) | 448,376 |

680 lessons in total. ZIP integrity: all 173 entries opened and read completely, 0 errors. Each pack carries a
SHA-256 checksum that the app verifies before import; every pack version is higher than in RC2 (7/6/6), so an
upgrade re-imports all three.

## Changes since RC2

* **Code: none.** `git diff 75b6cc2 a353de3 -- lib` is empty. The RC2 fixes ship unchanged: the start-up hang fix
  (`AppDatabase._releaseStaleConnection` + `rollbackActiveTransactionOnOpen: true`), the batched lesson import and
  the Speaking-only saved-phrase due count. Both interrupted-import scenarios were re-tested on RC3 (TEST_REPORT.md).
* **Content:** +115 new lessons (Part 2 +44, Task 1 +18, Task 2 +53) and one Part 1 duplicate replaced, 465 new
  keyword lexicon entries (1,983 → 2,448), entries with collocations 358 → 539; details in `CONTENT_REPORT.md`.
* **Tooling:** `build_content.py --missing` now also prints review warnings and unused lexicon entries.
* **Tests:** new `test/db/lessons_test.dart` case – lessons.db built from the bundled packs must hold at least
  P1 250 / P2 100 / P3 150 / T1 60 / T2 120 lessons with unique ids.
* `pubspec.yaml`: `1.1.0+8` → `1.1.0+9`.

No new dependencies. No Firebase, Supabase, cloud speech, online AI or translation, remote download or login.

## Older files

`release/1.1.0/candidate-2/IELTS_Vocabulary_Master_1.1.0_RC2.apk` (SHA-256 `8e8200ac…e609`, re-checked after the
RC3 build: unchanged), `release/1.1.0/IELTS_Vocabulary_Master_1.1.0_testing.apk`, `release/1.1.0/interim/` and all
`release/*v1.0.*.apk` files were not modified. RC3 was built once; the reported file is the only RC3 binary.
