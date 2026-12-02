# Project status – IELTS Vocabulary Master

_Last updated: 2026-12-01_

## Summary
| Area | Status |
|---|---|
| Development environment | Ready: Flutter 3.41.4 (C:\flutter), Temurin JDK 21 (user-scoped), Android SDK 36, build-tools 35/36, NDK 28.2, emulator AVD `IELTS_Test_API36` |
| Vocabulary database | **10,657 validated entries**, validation PASSED (0 errors) – see release/VOCABULARY_REPORT.md |
| App features (25 screens) | Implemented – see TASKS.md for per-feature status and evidence |
| Automated tests (v1.0.x) | 67 passed, 1 skipped (host SQLite lacks FTS4; fallback verified) + integration test passed on emulator – see release/TEST_REPORT.md |
| Release APK | **Built & verified**: release/IELTS_Vocabulary_Master.apk, 78,397,944 bytes, SHA-256 89f49bc4…e414, signed (v2) with local release key |
| Device verification | Release APK installed & used offline (airplane mode) on Android 16 emulator; no physical phone available |

## v1.1.0 – RELEASED 2026-12-02 (latest stable)
* GitHub Release https://github.com/COngtuthien/English-app/releases/tag/v1.1.0 – asset `IELTS_Vocabulary_Master_v1.1.0.apk`
  (86,392,873 bytes, SHA-256 `5cf4fecb…3100`, byte-identical to RC4) + `SHA256.txt`; re-downloaded and verified.
* Tag `v1.1.0` (annotated) → `a05243d` (merge of PR #1 into main). Build verification:
  release/1.1.0/official/BUILD_VERIFICATION.md.
* Open: physical-phone testing, Speaking & Writing on iOS, human content review, LICENSE decision.

## v1.1.0 RC4 – Advanced Speaking & Writing (merged via PR #1, released as v1.1.0)
* APK `release/1.1.0/candidate-4/IELTS_Vocabulary_Master_1.1.0_RC4.apk` – versionCode 10, 86,392,873 bytes, SHA-256
  `5cf4fecb…3100`, same certificate as all earlier versions, no INTERNET permission. Source commit `96e8176`.
* Tests (2026-12-01): `flutter analyze` clean; `flutter test` 127 passed / 1 pre-existing skip; integration test
  passed; emulator upgrades from 1.0.5, 1.1.0+7, RC2 and RC3 keep goals, words, bookmarks, phrases, drafts and
  recordings; Back / process kill during the import recovers; recordings of the question removed in RC3 show the
  original question and can be played and deleted. See candidate-4/TEST_REPORT.md.
* Content (0 blocked): P1 250, P2 100, P3 150, T1 60, T2 128 = 688; 52 forecast lessons; 2,481 keyword entries
  (713 with collocations). AI-assisted, automated validation + targeted QA, no human expert review yet.
* Readiness: docs/RELEASE_READINESS.md – pending physical-phone test (incl. listening to recordings), human content
  review, LICENSE decision, owner approval before push / merge / tag / GitHub Release.

## v1.1.0 RC3 (superseded by RC4)
* APK `release/1.1.0/candidate-3/IELTS_Vocabulary_Master_1.1.0_RC3.apk` – versionCode 9, 86,328,029 bytes, SHA-256
  `247ffe62…c494`, same certificate as 1.0.x, the testing build and RC2, no INTERNET permission. Source commit `a353de3`.
* Tests (2026-12-01): `flutter analyze` clean; `flutter test` 116 passed / 1 pre-existing skip; integration test
  passed on the emulator; upgrades 1.0.5 → RC3, 1.1.0+7 → RC3 and RC2 → RC3 keep goals, learned words, bookmarks,
  saved phrases, writing drafts and recordings; Back or a process kill during the first-launch import recovers.
  See candidate-3/TEST_REPORT.md.
* Content (validated, 0 blocked): Part 1 250, Part 2 100, Part 3 150, Task 1 60, Task 2 120 = **680 – all targets
  reached**; 52 forecast lessons kept; lexicon 2,448 entries. Written by AI, checked by automated validators only,
  no human review yet. Details: candidate-3/CONTENT_REPORT.md, docs/CONTENT_QUALITY_AUDIT.md.
* Not verified: physical phone, recordings checked by ear, iOS build of this branch.
* Waiting for the owner's testing and approval before push / merge / tag / GitHub Release.

## v1.1.0 RC2 (superseded by RC3)
* APK `release/1.1.0/candidate-2/IELTS_Vocabulary_Master_1.1.0_RC2.apk` – versionCode 8, 85,987,593 bytes, SHA-256
  `8e8200ac…e609`, same certificate as 1.0.x and the testing build, no INTERNET permission.
* Tests (2026-12-01): `flutter analyze` clean; `flutter test` 115 passed / 1 pre-existing skip; integration test
  passed on the emulator; upgrades 1.0.5 → RC2 and testing build → RC2 keep progress, goals and bookmarks; an
  interrupted first-launch import now recovers (bug found and fixed in this round). See candidate-2/TEST_REPORT.md.
* Content (validated, 0 blocked): Part 1 250, Part 2 56, Part 3 150, Task 1 42, Task 2 67 = 565 (targets
  250/100/150/60/120 – **gaps: P2 44, T1 18, T2 53**); 52 forecast lessons unchanged; lexicon 1,983 entries.
  Written by AI, no human review yet. Details: candidate-2/CONTENT_REPORT.md, docs/CONTENT_QUALITY_AUDIT.md.
* Not verified: physical phone, recordings checked by ear, iOS build of this branch.
* Waiting for the owner's testing and approval before push / merge / tag / GitHub Release.

### Earlier: v1.1.0 testing build
* APK `release/1.1.0/IELTS_Vocabulary_Master_1.1.0_testing.apk` – versionCode 7, 85,411,005 bytes, SHA-256
  `c0d51c4b…85ed`, same certificate as 1.0.x, no INTERNET permission, new RECORD_AUDIO.
* Tests: `flutter analyze` clean; `flutter test` 115 passed / 1 pre-existing skip; integration test passed on the
  emulator; upgrade 1.0.5 → 1.1.0 keeps progress (emulator, airplane mode). See release/1.1.0/TEST_REPORT.md.
* Content (validated, complete): Part 1 204, Part 2 27, Part 3 29, Task 1 16, Task 2 13 (targets 250/100/150/60/120
  **not met** for P2, P3, T1, T2); 52 forecast lessons; 904-entry lexicon. Written by AI, no human review yet.
* Not verified: physical phone, real microphone/speaker, iOS build of this branch.
* Waiting for the owner's testing and approval before merge / tag / GitHub Release.

## v1.0.5 (main) – iOS support
* `ios/` Runner project: bundle id `com.ieltsvocabulary.master`, iOS 14.0+ (required by
  file_picker_darwin), portrait, display name "IELTS Vocab", Files-app access for backups,
  icon + launch screen generated from the existing artwork, explicit Podfile.
* Notifications initialised for iOS (Darwin settings, permission on demand, AppDelegate delegate);
  TTS uses a playback audio session on iOS (audible with the silent switch on).
* CI: new `Build iOS` workflow (macOS) – unsigned release build + IPA artifact, integration test
  on an iPhone simulator. The Android workflow, which had been failing at `setup-android` since the
  first push, now passes.
* Topic header buttons no longer wrap; the card under the top card is hidden at rest.
* README rewritten in English with screenshots (`docs/screenshots/`).
* Android APK: `release/IELTS_Vocabulary_Master_v1.0.5.apk` (versionCode 6, same signing key).
* iOS cannot be built on this Windows machine; it is built and tested by GitHub Actions on macOS.
* Data note: the entry "project" (verb) mixes senses (Vietnamese "suy bụng ta ra bụng người",
  definition "To extend beyond a surface", noun example) – needs curation.

## v1.0.4
* Swipe direction corrected: swipe LEFT = next card, swipe RIGHT = previous card.
* Card-deck animation: the top card follows the finger with a slight tilt (pivot below the card),
  flies off with a light spin when released past ~22% of the width (or a fast fling); the next /
  previous card waits underneath and grows into place; short drags spring back (elastic); the first
  card rubber-bands to the right. Grading uses the same fly-off; the session advances immediately.
* APK: `release/IELTS_Vocabulary_Master_v1.0.4.apk` (versionCode 5, same signing key).

## v1.0.3
* Flashcards: tap the card or "Hiện đáp án" to show the answer; swipe = navigate (direction swapped
  in 1.0.4; vertical drags scroll). Swiping past a card does not grade it (counted as skipped);
  a revisited graded card shows "Đã chấm" and cannot be graded twice; summary has "Xem lại thẻ trước".
* APK: `release/IELTS_Vocabulary_Master_v1.0.3.apk` (versionCode 4, same signing key).

## v1.0.2
* (superseded) swipe in any direction flipped the card.
* Choose the number of cards/questions before: topic "Học chủ đề", topic Flashcard, topic Quiz,
  random flashcards, difficult-word review, favourites review (5/10/15/20/30/50, custom 1–200, or "Tất cả").
* APK: `release/IELTS_Vocabulary_Master_v1.0.2.apk` (versionCode 3, same signing key).

## Flashcard navigation fix – `fix/flashcard-next-navigation` (merged into main with v1.0.2)
* Version 1.0.1+2, APK `release/IELTS_Vocabulary_Master_flashcard_fix.apk` (same signing key as 1.0.0).
* Root cause: in-session requeue of learning-step cards inserted the card right after itself when
  ≤3 cards remained (always for 1-card sessions and at the end of every session), so grading showed
  the same word again; plus the UI only advanced after DB write + achievement queries finished.
* Fix: `FlashcardSession` controller (pure Dart, unit-tested) – immediate advance, card always
  face-down, never the same card twice in a row, duplicate-grade guard; background ordered save chain;
  outgoing card ignores taps; instruction "Chọn mức độ ghi nhớ để chuyển sang từ tiếp theo."
* Baseline is preserved: tag `v1.0.0-baseline` (commit d76af7f) on GitHub, original APK unchanged.

## How to resume
1. `scripts\setup_environment.ps1` (idempotent) – checks/installs toolchain and the signing key.
2. `scripts\run_tests.ps1 -Device emulator-5554` – analysis, host tests, integration test.
3. `scripts\build_release.ps1` – produces release/IELTS_Vocabulary_Master.apk + SHA256.txt.
4. Data changes: edit `tools/data/curated/*.json` → `scripts\validate_vocabulary.ps1 -Rebuild`
   (bump `CONTENT_VERSION` in build_database.py **and** `kContentVersion` in lib/data/db/app_database.dart).

## Next steps (optional improvements)
* Extend curated Vietnamese meanings for more B2–C1 words whose open-source first gloss is weak.
* More example sentences with Vietnamese translations (currently 42.7% of entries).
* Grow thin IELTS topics (Globalization, Migration, Population, Urbanization) with more curated seeds.
* Bundle licensed human pronunciation audio (currently device TTS only).
