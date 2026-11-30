# Test report – IELTS Vocabulary Master 1.1.0 (testing build)

_Run 2026-12-01 on Windows 11 (host) and the Android 16 / API 36 emulator `IELTS_Test_API36`. Every result
below was produced by a command or check that actually ran; nothing is estimated._

## Static checks

| Check | Result |
|---|---|
| `dart format` (page width 140) | applied, no remaining changes |
| `flutter analyze` | **No issues found** |
| `python tools/content/build_content.py` | 289 complete lessons, 0 incomplete, 0 missing keywords |

## Automated tests (`flutter test`)

**115 passed, 1 skipped, 0 failed.** The skip is pre-existing (host SQLite has no FTS4; the fallback is tested).

New in 1.1.0:

| File | Tests | Covers |
|---|---:|---|
| `test/db/lessons_test.dart` | 11 | pack import + checksum, no-op resync, every shipped lesson parses and every keyword resolves, filters, tampered pack rejected, duplicate lessons skipped, user pack + lessons.db rebuild keeps progress, progress/phrases/FSRS phrase review/study queue, drafts & speaking sessions, **1.0.x backup restore keeps v2 data**, **user.db v1 → v2 migration with snapshot** |
| `test/unit/writing_and_lessons_test.dart` | 8 | IELTS word count (numbers count), paragraph split, Task 1/Task 2 rule-based checks, official criteria names, keyword-marker parsing, **Dart fingerprints = Python builder fingerprints for every lesson**, every Task 1 chart type renderable |
| `test/widget/lessons_widgets_test.dart` | 6 | Speaking hub counts → list; Part 2 cue card, reveal model answer, sentence-by-sentence mode, keyword sheet **saves a phrase to the DB**; Task 1 line chart in **dark mode**; editor live word count + **autosave**; forecast disclaimer/period/source class; Part 1 lesson on a **small 720×1280 screen** without overflow |

Bug found by these tests and fixed: the keyword-sheet section label could overflow on narrow screens (`_Label` now wraps).

## Device integration test

`flutter test integration_test/app_test.dart -d emulator-5554`: **passed** (onboarding, learning, close/reopen keeps
progress, quiz, backup & restore).

## Manual checks of the release APK on the emulator (airplane mode on)

| Scenario | Result |
|---|---|
| Fresh install of **v1.0.5**, learn 8 words, then `adb install -r` the 1.1.0 testing APK | **Pass** – versionName 1.1.0, dashboard still shows 8 learned words / 8 of 20 today |
| Speaking hub counts | Part 1 0/204, Part 2 0/27, Part 3 0/29 |
| Writing hub counts | Task 1 0/16, Task 2 0/13, forecast tile present |
| Speaking practice (Part 1) | microphone permission prompt appears only on "Bắt đầu nói"; timer + "Đang ghi âm (chỉ lưu trên máy)"; self-check saved; recording listed (14 s); delete asks for confirmation and removes it |
| Playback | the app created a local MediaPlayer for the file (Android audio dump); **sound was not checked by ear** |
| Earlier on rc1 (2026-11-30) | upgrade 1.0.5 → 1.1.0 kept 6 learned words, reviews, streak; lessons, keyword sheet, charts, editor, forecast worked offline |

## Not tested

* A **physical phone** (none available) – especially real microphone quality and audio output.
* iOS (cannot build on Windows; the iOS CI workflow was not run for this branch because nothing was pushed).
* Importing a user content pack through the system file picker UI (the import logic is unit-tested).
* .txt export through the system save dialog (dialog cannot be automated).
* Linguistic quality of the content – see CONTENT_REPORT.md.
