# Test report – IELTS Vocabulary Master 1.1.0 RC3

_2026-12-01 · Windows 11 host · Flutter 3.41.4 · Android emulator `IELTS_Test_API36` (Android 16, API 36, x86_64,
airplane mode ON (`airplane_mode_on=1`) for every on-device check). No physical phone was available, and iOS was
not built for this branch._

Everything below was actually run on the final RC3 binary (SHA-256
`247ffe620cfb66fb3380c715a35bf73e0041241dc57a1eb3c84fb687241cc494`) unless stated otherwise; nothing is estimated.

## Static checks and automated tests (commit `a353de3`)

| Check | Result |
|---|---|
| `dart format --line-length 140 lib test integration_test` | 75 files, 0 changed |
| `flutter analyze` | **No issues found** |
| `flutter test` (unit + widget + DB) | **116 passed, 1 skipped** (the pre-existing FTS4 skip on host SQLite). Includes the new check that the bundled packs build a lessons.db with ≥ 250/100/150/60/120 lessons and unique ids |
| `flutter test integration_test -d emulator-5554` | **Passed** (first launch + DB copy, learn words, dictionary search, close/reopen keeps progress, quiz, backup & restore). Run last; it replaces the release app with a debug build |
| `python tools/content/build_content.py` (validators + quality audit) | **680** complete lessons, **0 blocked**, 0 missing keyword definitions, 5 review warnings (CONTENT_REPORT.md) |
| Host timing, RC2 packs → RC3 packs re-import (sqflite FFI) | 0.8 s; fresh RC3 import 1.4 s – the import itself is not slow |

## APK verification

| Check | Result |
|---|---|
| apksigner | v2 verified, 1 signer, certificate SHA-256 `e7f0e58a…c2b2` = 1.0.5 = 1.1.0 testing = RC2 |
| aapt2 badging | `com.ieltsvocabulary.master`, versionName 1.1.0, **versionCode 9**, minSdk 24, targetSdk 36 |
| Permissions | no `INTERNET`; `RECORD_AUDIO` present |
| ZIP | 173 entries, all readable |
| Embedded content | manifest + 3 packs + vocab.db present and byte-identical to commit `a353de3` |

## Upgrade and behaviour on the emulator

| # | Scenario | Result |
|---|---|---|
| 1 | Fresh **1.0.5** → onboarding (C1, 8.0) → learn 3 words → `adb install -r` RC3 | Update accepted (same signature). Home after **4.8 s**; goal **8.0 · C1** and **3 learned words** kept. Hubs: Part 1 **250**, Part 2 **100**, Part 3 **150**, Task 1 **60**, Task 2 **120** |
| 2 | Fresh **1.1.0 testing build (vc 7)** → B1 / 7.0, learn 2 words, **bookmark** a Part 3 question, **save the keyword** "cope with", write a **Task 2 draft** (7 words, auto-saved) → install RC3 | Goal, 2 words, bookmark (1), saved phrase (1, due), draft (text and word count) all kept; counts 250/100/150/60/120 |
| 3 | Fresh **RC2 (vc 8)** → B2 / 7.5, learn 4 words, bookmark a Part 2 card, **record a 20-second answer**, save the keyword "craftsman", write a **Task 1 draft** → install RC3 | Goal, 4 words, bookmark, saved phrase, **recording** ("Bản ghi âm của bạn" + delete button) and Task 1 draft all kept; counts 250/100/150/60/120 |
| 4a | RC2 with progress → RC3, **Back pressed on the import splash** (~10 s, screenshot confirmed the splash), reopen | Recovers: home after 16.4 s, goal 6.5 · B1 and 1 word kept; no `database is locked` in logcat |
| 4b | RC2 with progress → RC3, **process force-stopped 1.5 s into the import splash**, relaunch | The import is redone: splash 3.6–12.5 s, home at ≈ 14 s; goal 7.0 · B2, 3 words kept, all five counts complete. (A second run killed at ~11 s also recovered.) |
| 5 | First launch after an update, timed by screenshots (RC2 → RC3) | Native splash until ≈ 7 s, import splash "Đang chuẩn bị dữ liệu từ vựng và bài học…" ≈ 8–16 s, home between 16.3 and 18.1 s. Polling via UI dumps reported 24–25 s for the same step; those dumps stall while the spinner animates, so the screenshot timing is the reliable one. One-time cost, roughly proportional to the larger packs (3.1 MB → 4.3 MB) |
| 6 | Cold start (force-stop → `am start -W`), 3 runs | TotalTime **3.1 s / 2.2 s / 2.2 s** |
| 7 | Airplane mode | ON for all scenarios; every screen used worked offline |
| 8 | Crash buffer (`logcat -b crash`) | Empty after every scenario |

Feature checks on RC3 content:

* New Task 1 lesson "Advertising spending by medium (2010 and 2025)": two donut charts with legend, **Dạng bảng** and
  **Phóng to** buttons; the analysis figures (Online 10 % → 52 %, TV 45 % → 28 %…) match the chart.
* New Task 2 essay "Does advertising inform or manipulate?": model answer, **Song ngữ** mode shows each paragraph's
  Vietnamese translation; thesis and topic sentences are highlighted; keywords are tappable.
* Keyword sheet "social status": type, Vietnamese meaning, example + translation; **Lưu vào từ vựng & flashcard**
  → "Đã lưu"; **Cụm từ Writing đã lưu → Ôn tập cụm từ (1 đến hạn)**: card flips, graded "Dễ", "Hoàn thành!" (FSRS).
* Speaking practice: 1-minute prep → "Bắt đầu nói ngay" → recording indicator "Đang ghi âm (chỉ lưu trên máy)" →
  "Kết thúc" → self-assessment checklist and the saved recording.

## Not verified

* A physical Android phone (performance on low-end devices, real microphone/speaker quality); playback of
  recordings was not checked by ear.
* Android system share sheet for .txt export; iOS build of this branch.
* Content correctness by a human IELTS teacher – all lessons were written by AI and checked only by the automated
  validators described in `docs/CONTENT_QUALITY_AUDIT.md`. No answer has been officially graded.
* Every one of the 115 new lessons was validated automatically, but only a sample was opened on the device.
