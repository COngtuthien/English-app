# Build report – IELTS Vocabulary Master 1.1.0 (testing build)

_Built 2026-12-01 from branch `feature/advanced-speaking-writing`, commit `4df7c36`. Not merged, not tagged, not published._

| Item | Value |
|---|---|
| File | `IELTS_Vocabulary_Master_1.1.0_testing.apk` |
| Size | 85,411,005 bytes |
| SHA-256 | `c0d51c4b30458613701b53ae12abf88a5ba55e145b7dd913f55577478be885ed` |
| Package | `com.ieltsvocabulary.master` |
| versionName / versionCode | 1.1.0 / 7 (1.0.5 was versionCode 6) |
| compileSdk / target | 36 |
| Toolchain | Flutter 3.41.4 (stable), Temurin JDK 21, Android build-tools 37.0.0-rc2 |
| Command | `flutter build apk --release` |

## Signature (apksigner verify --verbose --print-certs)

* Verified using v2 scheme: **true**; number of signers: 1
* Signer certificate SHA-256: `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2`
  – **identical to v1.0.0–v1.0.5**, so the APK installs as an update and keeps user data.
* The signing key was not changed, copied into the repository or uploaded anywhere.

## Permissions (aapt2 dump badging)

`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` (unchanged from 1.0.5), **`RECORD_AUDIO` (new, for
Speaking practice; asked only when the user taps "Bắt đầu nói")**, and the AndroidX-generated
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. **No `INTERNET` permission** – the app cannot go online.

## Bundled content (checked inside the APK)

| Asset | Size |
|---|---:|
| `assets/db/vocab.db` (vocabulary DB, unchanged) | 33,046,528 |
| `assets/content/manifest.json` | 713 |
| `assets/content/packs/speaking-core.json` | 673,707 |
| `assets/content/packs/writing-core.json` | 165,494 |
| `assets/content/packs/forecast-2026-q4.json` | 441,934 |

ZIP integrity test: OK. Each pack carries a SHA-256 checksum that the app verifies before import.

## New dependencies

`record ^6.2.1` (local microphone recording to app storage), `audioplayers ^6.7.1` (local playback).
No Firebase, Supabase, cloud speech, online translation, remote download or login.

## Earlier interim build

`interim/IELTS_Vocabulary_Master_1.1.0_rc1.apk` (2026-11-30, SHA-256 `b584ea1d…8436`, fewer lessons) is kept
for reference. Older APKs in `release/` were not touched.
