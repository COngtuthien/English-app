# Test report – IELTS Vocabulary Master 1.1.0 RC4

_2026-12-01 · Windows 11 host · Flutter 3.41.4 · Android emulator `IELTS_Test_API36` (Android 16, API 36, x86_64),
airplane mode ON (`airplane_mode_on=1`) for every on-device check. No physical phone was available; iOS was not
built for this branch. Everything listed was actually run; "final" = SHA-256 `5cf4fecb…3100`, "build 1" =
`5d6c88ec…f4d9` (same code except the large-font layout fix)._

## Static checks and automated tests (commit `96e8176`)

| Check | Result |
|---|---|
| `dart format --line-length 140 lib test integration_test` | 76 files, 0 changed |
| `flutter analyze` | **No issues found** |
| `flutter test` | **127 passed, 1 skipped** (pre-existing FTS4 skip on host SQLite) |
| `flutter test integration_test -d emulator-5554` | **Passed** on the final source (first launch + DB copy, learn words, dictionary search, reopen keeps progress, quiz, backup & restore) |
| `python tools/content/build_content.py` | **688** lessons, **0 blocked**, 0 missing keywords, guards for shipped ids/keywords pass, 5 similar-question review warnings |
| Lessons DB integrity (host) | lessons.db built from the packs: counts per module ≥ targets, unique ids, all keywords resolve, pack checksums verify |

## APK verification (final)

apksigner v2 ✓ · 1 signer · certificate `e7f0e58a…c2b2` (same as all earlier versions) · versionName 1.1.0 ·
versionCode 10 · no INTERNET · 173 ZIP entries readable · packs + vocab.db byte-identical to the commit.

## Upgrades and start-up on the emulator

| # | Scenario | Binary | Result |
|---|---|---|---|
| 1 | Fresh install | final | Native splash ≈ 0–10 s (vocab.db copy), import splash ≈ 12–21 s, onboarding at ≈ 22 s; onboarding, learning, all screens below work |
| 2 | 1.0.5 (C1 · 8.0, 3 words) → `install -r` | build 1 | Goal and 3 words kept; Part 1 **250**, Part 2 **100**, Part 3 **150**, Task 1 **60**, Task 2 **128** |
| 3 | 1.1.0+7 (B1 · 7.0, 2 words, bookmark, saved phrase, Task 2 draft) → RC4 | build 1 | All kept (bookmark 1, phrase 1 due, draft text + word count); counts 250/100/150/60/128 |
| 4 | **RC2 → RC3 → RC4 historical data**: on RC2, bookmarked and recorded a 25 s answer for `p1-clothes-comfort-01` (removed in RC3) | build 1 | RC3 reproduced the bug (history title `p1-clothes-comfort-01`, blank practice screen). After RC4: history shows *"Do you prefer comfortable clothes or fashionable clothes?"* for the recording and the session; **Nghe lại** played it (button → "Dừng" → back at the end, MediaPlayer/AudioTrack active); the practice route shows "Speaking Part 1 • câu hỏi cũ", the question, "Đã luyện 1 lần" and the recording; **Xóa bản ghi → Đồng ý** deleted it, the session stayed |
| 5 | RC2 (C1 · 8.0, 2 words, recording on the retired question) → RC4 | **final** | Goal/words kept, counts complete, history shows the original question with play/delete |
| 6 | RC3 → RC4, **process force-stopped 1.5 s into the import splash**, relaunch | build 1 | Import redone (splash 3.4–12.5 s), home ≈ 14 s, goal B2 · 7.0 and 3 words kept, counts complete |
| 7 | RC3 → RC4, **Back pressed during the import splash**, reopen | build 1 | Reopened to home (the activity was backgrounded, import continued); goal B1 · 6.5 and 1 word kept, counts complete |
| 8 | First launch after update, screenshot timing | final | RC3 → RC4: import splash ≈ 11–22 s, home ≈ 24 s; RC2 → RC4 ≈ 25 s. Same session baseline RC2 → RC3: ≈ 23 s, so no regression – the emulator was slower than in the RC3 session (17 s then) |
| 9 | Cold start, 3 runs (`am start -W`) | build 1 | 2.6 / 2.2 / 2.2 s; home visible at 3 s – no re-import on normal launches |
| 10 | Crash buffer, `database is locked`, `lesson import failed` in logcat | both | None after any scenario |

Recovery from a **corrupted lessons.db** and from a **bundled pack with a wrong checksum** was tested only in host
tests (`test/db/lessons_test.dart`), not on the device (release builds do not allow writing into app storage).
**Low-storage conditions were not tested.**

## Feature regression on the emulator

| Area | Checked | Result |
|---|---|---|
| Vocabulary | onboarding, learn words (reveal + grade), home stats; dictionary search, flashcards, quiz, backup/restore via the integration test | ✓ |
| Speaking | Part 2 cue card with forecast source note, model answer in Song ngữ, keyword sheet + save, prep/speaking timers, recording (permission granted), save session, history, playback, deletion | ✓ (audio not listened to) |
| Writing | Task 1 donut charts + Dạng bảng/Phóng to, Task 2 outline and Từng câu mode, editor timer/word count/autosave, draft resume after upgrade, **Xuất tệp .txt** (file written to Downloads with question, word count and text) | ✓ |
| Phrase review | Saved phrase → *Ôn tập cụm từ* → flip → grade → FSRS summary (RC3 round, unchanged code) | ✓ |
| Dark mode | system night mode → Task 1 chart and lesson screens | ✓ |
| Font scale 1.3 | home, Speaking hub, Writing hub | **Bug found** (tile text clipped) → fixed → final build verified |
| Small screen | 720 × 1280 @ 320 dpi (360 × 640 dp): home, Task 1 (pies stack vertically) | ✓ |
| Rotation | App is portrait-only by design (`setPreferredOrientations`) | n/a |
| Resume | screen off/on, app stays in foreground | ✓ |
| Offline | airplane mode for everything | ✓ |

## Not verified

* A physical Android phone (performance, real microphone/speaker); recording playback was not checked by ear.
* Low-storage behaviour; Android share sheet; iOS.
* Educational quality by a human expert – content was reviewed by automated validators plus targeted manual reading
  of flagged lessons (see `CONTENT_REPORT.md`); no answer has been officially graded.
