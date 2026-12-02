# Build verification – IELTS Vocabulary Master v1.1.0 (official Android release)

_2026-12-02 · Windows 11 · Flutter 3.41.4 · Temurin JDK 21 · build-tools 37.0.0-rc2_

## Source

* Release commit: **`a05243d1b1b70d2066cd6b877a6c4fcabffd6217`** (`main`, merge of PR #1) – tagged `v1.1.0`.
* Clean working tree at build time (`git status --porcelain` empty); `pubspec.yaml` version `1.1.0+10`.
* Between the RC4 source commit `96e8176` and `a05243d` only documentation changed (README, CHANGELOG, status files,
  screenshots, release reports) – no code, content packs, pubspec or Android files.

## Build

`flutter build apk --release` on `a05243d` with the existing release signing configuration (key not changed, not
committed, not uploaded).

| Item | Value |
|---|---|
| File | `IELTS_Vocabulary_Master_v1.1.0.apk` |
| Size | 86,392,873 bytes |
| SHA-256 | `5cf4fecbf4823b1c810fb757e7c97b842d623feea6f1828c0026a18a73343100` |
| Reproducibility | **Byte-for-byte identical** to the RC4 APK built from `96e8176` (same SHA-256 and size) – verified |
| Package / version | `com.ieltsvocabulary.master`, versionName 1.1.0, versionCode 10, minSdk 24, targetSdk 36 |
| Signature | APK Signature Scheme v2 verified, 1 signer, certificate SHA-256 `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2` – identical to the published v1.0.5 APK (re-checked; v1.0.5 file hash `865edf4e…2385` matches its published `.sha256`) |
| Permissions | `RECORD_AUDIO` (Speaking recordings), `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, AndroidX dynamic-receiver permission; **no `INTERNET`** |
| Archive | 173 ZIP entries, all read completely, 0 errors |
| Bundled assets | `manifest.json`, `speaking-core.json` (462 lessons), `writing-core.json` (174), `forecast-2026-q4.json` (52), `vocab.db` – byte-identical to the files in `a05243d` |

## Validation on the release commit

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | 127 passed, 1 skipped (pre-existing FTS4 skip on host SQLite) – includes user.db v1 → v2 migration, lesson import, recovery and history tests |
| `tools/content/build_content.py --check` | 688 lessons (P1 250, P2 100, P3 150, T1 60, T2 128), 0 blocked, 0 missing keywords |
| Pack integrity (independent script) | 3 checksums valid, 688 unique ids, 5,048 / 5,048 sentences translated, every keyword marker resolves in its pack |
| `tools/data/validate_database.py` (vocab.db) | ok, 0 errors, 10,657 entries; vocab.db unchanged since 1.0.x |
| GitHub Actions on `a05243d` | Build Android APK: success · Build iOS: success |
| Emulator install (Android 16, airplane mode) | Fresh v1.0.5 (B2 · 7.5, 2 learned words) → `adb install -r` v1.1.0: success; goal and words kept; Part 1/2/3 250/100/150, Task 1/2 60/128; no crash |

Earlier device results for the identical binary (RC4): `release/1.1.0/candidate-4/TEST_REPORT.md`.
