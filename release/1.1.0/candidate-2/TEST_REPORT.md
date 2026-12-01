# Test report – IELTS Vocabulary Master 1.1.0 RC2

_2026-12-01 · Windows 11 host · Flutter 3.41.4 · Android emulator `IELTS_Test_API36` (Android 16, API 36, x86_64,
airplane mode ON for every on-device check). No physical phone was available, and iOS was not built for this branch._

Everything below was actually run; nothing is estimated. "Final binary" = the APK whose SHA-256 is
`8e8200ac4be4548fcae93bf727fc4465529c1988ac098e9fd02e82541d92e609`.

## Static checks and automated tests (final source)

| Check | Result |
|---|---|
| `dart format --line-length 140 lib test integration_test` | 74–75 files, 0 changed |
| `flutter analyze` | **No issues found** |
| `flutter test` (unit + widget + DB) | **115 passed, 1 skipped** (the pre-existing FTS4 skip on host SQLite) |
| `flutter test integration_test -d emulator-5554` | **Passed** (first launch + DB copy, learn words, dictionary search, close/reopen keeps progress, quiz, backup & restore) |
| `python tools/content/build_content.py` (validator + quality audit) | 565 complete lessons, **0 blocked**, 0 missing keyword definitions; 4 review warnings (see CONTENT_REPORT.md) |

## APK verification (final binary)

| Check | Result |
|---|---|
| apksigner | v2 verified, 1 signer, certificate SHA-256 `e7f0e58a…c2b2` = 1.0.5 = 1.1.0 testing build |
| aapt2 badging | `com.ieltsvocabulary.master`, versionName 1.1.0, **versionCode 8** |
| Permissions | no `INTERNET`; `RECORD_AUDIO` present |
| ZIP | 173 entries, all readable |
| Embedded content | manifest + 3 packs + vocab.db present, sizes in BUILD_REPORT.md |

## Upgrade and behaviour on the emulator (final binary)

| # | Scenario | Result |
|---|---|---|
| 1 | Fresh **1.0.5** → onboarding (C1, target 8.0) → learn 3 words → `adb install -r` RC2 | Update accepted (same signature). First launch: home after **15.2 s**. 3 learned words kept (the goal line was not captured in this run; goal/level retention was seen in scenarios 2–3 and in the same test on the previous build: 8.0 · C1 kept). Hubs: Part 1 **250**, Part 2 **56**, Part 3 **150**, Task 1 **42**, Task 2 **67** |
| 2 | Fresh **1.1.0 testing build (vc 7)** → B1 / 7.0, learn 2 words, bookmark a Part 3 question → install RC2 | First launch: home after **13.5 s**. Goal, 2 learned words and the **bookmark** kept; counts updated from 204/27/29/16/13 to 250/56/150/42/67 |
| 3 | 1.0.5 → RC2, **Back pressed on the splash during the first-launch import**, reopen (same process) | Recovers: home after **7.1 s**, goal B2 · 7.5 kept, all counts complete. (Same steps on the *unfixed* build: still on the splash after 90 s, logcat `database is locked`.) |
| 4 | Cold start (force-stop → start), 2 runs | `am start -W` TotalTime **2.6 s / 2.1 s**; home visible ≈ 5 s including UI-dump overhead |
| 5 | Airplane mode | ON (`airplane_mode_on=1`) for all scenarios; all lessons, charts and keyword sheets work offline |

Checked on the build just before the final one (identical code; the final build only removed one duplicate cue
card from the content packs):

* New Task 1 lesson "Bicycle trips…" renders its bar chart + donut chart with legend, table view and zoom buttons.
* Model answer display modes **Tiếng Anh / Tiếng Việt / Song ngữ** switch correctly (Part 3 farming lesson).
* Tapping highlighted keywords opens the sheet (VI meaning, EN explanation, example + translation, "Có trong từ
  điển" when linked); **Lưu vào từ vựng & flashcard** → "Đã lưu"; Speaking tile then shows "1 · 1 cụm đến hạn ôn"
  and the saved-phrases screen lists it with "Ôn tập cụm từ (1 đến hạn)".
* No entries in the Android crash buffer after any scenario.

## Bugs found during this test round (all fixed before the final build)

1. Splash hang after an interrupted first-launch import (see BUILD_REPORT.md, fix 1) – **reproduced, fixed, re-tested**.
2. First launch after update slow (~32 s) – batched import, now 13–15 s on the emulator.
3. Speaking "Cụm từ đã lưu" tile showed a due count that included Writing phrases – fixed + unit-test assertions.
4. New Part 2 card `p2-saved-money` duplicated the forecast card "a time you saved money to buy something" –
   removed (Part 2 total 57 → 56).

## Not verified

* A physical Android phone (performance on low-end devices, real microphone/speaker quality).
* Audio playback of recordings checked by ear; Android system share sheet for .txt export.
* iOS build of this branch.
* Content correctness by a human IELTS teacher – all lessons were written by AI and checked only by the automated
  validators described in `docs/CONTENT_QUALITY_AUDIT.md`. No answer has been officially graded.
