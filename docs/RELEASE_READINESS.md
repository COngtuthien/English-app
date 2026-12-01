# Release readiness – IELTS Vocabulary Master 1.1.0

_Status on 2026-12-01 for **1.1.0 RC4** (versionCode 10, SHA-256 `5cf4fecb…3100`, commit `96e8176`, branch
`feature/advanced-speaking-writing`). Latest published stable release: **v1.0.5** (GitHub Release verified)._

## Verdict

**Ready for owner testing on a physical phone. Not yet ready for official publication** – the items marked ⏳ below
need to be done or explicitly accepted by the owner first.

## Checklist

| Area | Status | Evidence |
|---|---|---|
| Content targets (P1 250 / P2 100 / P3 150 / T1 60 / T2 120) | ✅ 250 / 100 / 150 / 60 / **128** = 688 | `docs/CONTENT_QUALITY_AUDIT.md`, lessons_test target check |
| Automated content validation (translations, keywords, charts, types, duplicates, unsupported claims) | ✅ 0 blocked | `build_content.py` |
| Targeted QA of flagged lessons | ✅ done (see candidate-4/CONTENT_REPORT.md) | – |
| Human expert review of content | ⏳ **not done** | recommended: an IELTS teacher reviews a sample (e.g. 10 Part 2, 10 Part 3, 5 Task 1, 10 Task 2) |
| Signing certificate continuity | ✅ `e7f0e58a…c2b2` | apksigner |
| No INTERNET permission | ✅ | aapt2 |
| Upgrades keep progress (1.0.5, 1.1.0+7, RC2, RC3) | ✅ emulator | candidate-4/TEST_REPORT.md |
| Interrupted first-launch import (Back, process kill) | ✅ emulator | idem |
| Corrupted lessons.db / broken pack recovery | ✅ host tests only | `test/db/lessons_test.dart` |
| Historical recordings of removed lessons | ✅ emulator (RC2 → RC3 → RC4 chain) + tests | idem |
| Low-storage behaviour | ⏳ not tested | – |
| `flutter analyze` / `flutter test` / integration test | ✅ 0 issues / 127 passed, 1 skipped / passed | – |
| Physical Android phone (performance, microphone, **listening to playback**) | ⏳ **not done** | – |
| iOS build of 1.1.0 | ⏳ not built or validated | – |
| README, CHANGELOG, install guide | ✅ updated | – |
| LICENSE for the app source code | ⏳ **missing** – owner decision (README states that no licence is granted) | – |
| Owner approval → push branch, merge to `main`, tag `v1.1.0`, publish GitHub Release | ⏳ waiting | – |

## Known limitations

* First launch after an update takes about 10–25 s on the emulator (one-time import of 688 lessons, with progress
  screen; safe to interrupt).
* A bookmark made on a question that was later removed (only `p1-clothes-comfort-01` so far) stays in user.db but is
  not listed under *Câu hỏi đã lưu*, because the question has no lesson content any more; its recordings and practice
  history remain visible with the original question.
* Speaking recordings are not part of JSON backups (audio files stay on the device).
* Collocations exist for 713 of 2,481 keyword entries; synonyms for 302.
* 5 pairs of similar (not duplicate) questions remain listed as review warnings.
* The app is portrait-only.

## Suggested publication steps (after approval)

1. Test the RC4 APK on a real phone: install over 1.0.5, record and **listen** to a Speaking answer, write and export
   a draft, check performance on first launch.
2. Decide on a LICENSE (or keep "all rights reserved").
3. Push `feature/advanced-speaking-writing`, open a PR to `main`, merge.
4. Tag `v1.1.0` on the merge commit, build/verify with the same key, publish the GitHub Release with the APK and its
   `.sha256`, then update the README download table.
