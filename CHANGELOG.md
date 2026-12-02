# Changelog

All Android APKs are signed with the same release key
(certificate SHA-256 `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2`),
so every version installs as an update over the previous one and keeps learning progress.

## [1.1.0] – 2026-12-02 · versionCode 10 · tag `v1.1.0`
Official Android release of the Speaking & Writing expansion (merged in PR #1, tag `v1.1.0` → `a05243d`).
APK `IELTS_Vocabulary_Master_v1.1.0.apk` – SHA-256 `5cf4fecbf4823b1c810fb757e7c97b842d623feea6f1828c0026a18a73343100`
(byte-identical to the RC4 test build). The entries below and those of the 1.1.0 test builds (RC3, RC2, testing build)
together describe everything new since 1.0.5.

### 1.1.0 RC4 · versionCode 10
### Added
- Task 2 **128** (+8): water scarcity, water pricing, public vs private water supply, household energy use, fossil
  fuel transition, social media and mental health / relationships / oversharing – 688 lessons in total.
- 147 more keywords with collocations (713 entries), matched by headword and sense.
- Speaking history lists every recording (play / delete), including recordings of lessons removed in a content update.
- `content/retired.json` + build guards: a shipped lesson id or keyword can no longer disappear silently.
- `docs/RELEASE_READINESS.md`; redesigned README with new Speaking & Writing screenshots.
### Fixed
- Recordings and practice history of the Part 1 question replaced in RC3 showed a raw id and a blank practice screen
  (recordings could not be played or deleted). They now show the original question; nothing is reassigned or deleted.
- An unreadable lessons.db, or a bundled pack failing validation, could block start-up; lesson content is now
  rebuilt or skipped and the app always starts (user data untouched).
- Hub tiles and the home goal row clipped or overflowed with large system font sizes.
- Content QA: 10 formulaic Part 2 openings, essay-style "Firstly/Secondly" in 5 Speaking answers, a Part 2 story that
  duplicated another card, an incorrect area claim in a Task 1 map answer.
### Changed
- Pack versions: speaking-core 10, writing-core 8, forecast-2026-q4 8.

## 1.1.0 RC3 · versionCode 9 · branch `feature/advanced-speaking-writing` (not merged, not tagged)
### Added
- Content targets reached: Speaking Part 1 **250**, Part 2 **100** (+44), Part 3 **150**; Writing Task 1 **60**
  (+18), Task 2 **120** (+53) – **680** lessons (RC2: 565). New lessons focus on the topics that were thin in RC2:
  social development, migration, public policy, agriculture, advertising; plus employment, health, crime, culture,
  family and reading essays. Lexicon 2,448 entries (812 linked to the vocabulary database); collocations on 539
  entries (RC2: 358).
- `build_content.py --missing` also lists review warnings and unused lexicon entries.
- Test: lessons.db built from the bundled packs must reach the per-module targets with unique lesson ids.
### Changed
- Nine Part 2 model answers no longer open with "I'd like to …" (4 of them forecast cards; questions and sources
  unchanged). Part 1 `p1-clothes-comfort-01` (same idea as the comfortable-shoes question) replaced by
  `p1-clothes-weekdays-01`.
- Pack versions: speaking-core 8, writing-core 7, forecast-2026-q4 7 (re-imported on upgrade; progress untouched).
- No app code changes since RC2.

## 1.1.0 RC2 · versionCode 8 · branch `feature/advanced-speaking-writing` (not merged, not tagged)
### Added
- Content: Speaking Part 1 **250** (+46), Part 2 **56** (+29), Part 3 **150** (+121); Writing Task 1 **42** (+26),
  Task 2 **67** (+54) – 565 lessons in total (289 in the testing build). Lexicon 1,983 entries (676 linked to the
  vocabulary database). Targets for Part 2 (100), Task 1 (60) and Task 2 (120) are not reached yet.
- Content quality audit (`tools/content/quality_audit.py`): near-duplicate questions, Task 2 type vs wording,
  numbers preserved in translations, unsupported statistic claims, reused sentences, repeated openers; Task 1
  paragraph analysis and Task 2 paraphrasing alternatives are now required. Generates
  `docs/CONTENT_QUALITY_AUDIT.md`, `docs/LESSON_COVERAGE_MATRIX.md`, `docs/CONTENT_GENERATION_PROGRESS.md`.
### Fixed
- The app could stay on "Đang chuẩn bị dữ liệu…" forever when the first launch after an update was interrupted
  (Back pressed / screen destroyed during the lesson import): an unfinished SQLite transaction stayed open in the
  living process. The user database is now re-opened with rollback of such a transaction and closed before start-up;
  start-up probes use private connections.
- Speaking hub "Cụm từ đã lưu": the due count included phrases saved from Writing lessons.
### Changed
- Lesson import uses one batch for lessons and keyword links: first launch after an update about 2× faster
  (emulator: ~32 s → 13–15 s).
- Pack versions: speaking-core 7, writing-core 6, forecast-2026-q4 6 (re-imported on upgrade; progress untouched).

## 1.1.0 testing build · versionCode 7 · branch `feature/advanced-speaking-writing` (not merged, not tagged)
### Added
- **IELTS Speaking learning system** (Part 1, Part 2 cue cards, Part 3): question + Vietnamese translation, task
  analysis, brainstorming, answer directions, outline, original Band 7–8-style model answer with full Vietnamese
  translation, grammar points, why it works, alternatives, common mistakes, practice tasks.
- **Academic Writing Task 1 & Task 2**: charts rendered from data (line, bar, pie, table, process, map, mixed) with
  table view and full-screen zoom, sentence-by-sentence and paragraph analysis, essay types and structure guides.
- Interactive highlighted keywords: bottom sheet with VI/EN meaning, usage, example, collocations, synonyms;
  "Lưu" creates FSRS phrase cards and adds linked words to the vocabulary study queue. Phrase review screen.
- Display modes EN / VI / bilingual / sentence-by-sentence, adjustable font size (remembered).
- Speaking practice: preparation and speaking timers, **local-only** recording, playback, delete, self-check on the
  four official criteria (no automatic scoring), history.
- Writing editor: timer, live word count, autosave and resume of drafts, plan panel, rule-based assistance (clearly
  labelled as not a score), self-review checklist, compare with the model answer, export to .txt.
- Forecast / recent topics (Sep–Dec 2026, Jan–Apr 2027 preview, writing trends 2026–2027) with source, URL,
  verification date and classification (reported / prediction / original prompt) and a non-official disclaimer.
- Versioned, checksummed offline content packs (speaking-core, writing-core, forecast-2026-q4), import of user packs,
  content-packs screen. Content: 204 Part 1, 27 Part 2, 29 Part 3, 16 Task 1, 13 Task 2 lessons; 904-entry lexicon.
### Changed
- User database schema v2 (new tables for lesson progress, bookmarks, phrases, phrase reviews, speaking sessions,
  recordings, writing drafts); a copy `user_backup_v1.db` is made before migrating. Backups include the new data;
  1.0.x backups still restore without wiping it. Recordings are never included in backups.
- Lesson content lives in a separate rebuildable `lessons.db`; the vocabulary database is unchanged.
- New permission `RECORD_AUDIO` (requested only when recording starts). Still no `INTERNET` permission.
### Fixed
- Keyword-sheet section labels no longer overflow on narrow screens.

APK `release/1.1.0/IELTS_Vocabulary_Master_1.1.0_testing.apk` – SHA-256 `c0d51c4b30458613701b53ae12abf88a5ba55e145b7dd913f55577478be885ed` (testing build, not a Release)

## [1.0.5] – 2026-11-19 · versionCode 6 · tag `v1.0.5`
### Added
- **iOS support** (iOS 14.0+): Xcode project (bundle id `com.ieltsvocabulary.master`), app icon and
  launch screen, local daily-reminder notifications, pronunciation audible with the silent switch on,
  backups visible in the Files app.
- GitHub Actions workflow **Build iOS**: unsigned release build + IPA artifact, integration test on an
  iPhone simulator.
- English README with screenshots.
### Fixed
- Android CI (failed at the SDK setup step since the first push) now builds and tests successfully.
- Topic page buttons ("Học chủ đề / Flashcard / Quiz") no longer wrap onto two lines.
- The next card no longer shows through behind a revealed (shorter) card.

APK `IELTS_Vocabulary_Master_v1.0.5.apk` – SHA-256 `865edf4eea36bb8131fa7a627cbca68a73fd86056bebd12f79df3fa059b22385`

## [1.0.4] – 2026-11-19 · versionCode 5 · tag `v1.0.4`
### Changed
- Flashcards: **swipe left = next card, swipe right = previous card**.
- Card-deck animation: the card follows the finger with a slight tilt and flies off with a light spin;
  the next card waits underneath and grows into place; short drags spring back.

APK `IELTS_Vocabulary_Master_v1.0.4.apk` – SHA-256 `f69026abf581efe38ae7f0477bd015d9db91dcf391d7a1702857943a4a778f2f`

## [1.0.3] – 2026-11-19 · versionCode 4 · tag `v1.0.3`
### Changed
- Flashcards: tap the card or "Hiện đáp án" to reveal; horizontal swipes move between cards.
- Swiping past a card does not grade it (shown as skipped in the summary); a graded card revisited
  cannot be graded twice; "Xem lại thẻ trước" on the summary screen.

APK `IELTS_Vocabulary_Master_v1.0.3.apk` – SHA-256 `88c966e153d8c999fb56d32d163feb10b96df5ca5352466707b0e96b2afeb6a7`

## [1.0.2] – 2026-11-19 · versionCode 3 · tag `v1.0.2`
### Added
- Choose the number of cards/questions before topic lessons, topic flashcards, topic quizzes,
  random flashcards, difficult-word and favourite reviews (presets, custom 1–200, or "Tất cả").
- Swipe the card to flip it (replaced in 1.0.3).

APK `IELTS_Vocabulary_Master_v1.0.2.apk` – SHA-256 `24b23abb058c6689879d2dab393ecdf87de0f782d70a7f7ba3aeb58eb988fafb`

## [1.0.1] – 2026-11-19 · versionCode 2 · tag `v1.0.1`
### Fixed
- Flashcards: grading always advances to the next card (a learning-step card could be re-queued
  directly after itself, so the same word appeared again); the UI no longer waits for the database.

APK `IELTS_Vocabulary_Master_flashcard_fix.apk` – SHA-256 `c6e7a8ffc8557453befaf43bf133ede6cc06cf0502e3d199c4279b8ecd01aa42`

## [1.0.0] – 2026-11-19 · versionCode 1 · tags `v1.0.0`, `v1.0.0-baseline`
- First offline Android release: 10,657 validated entries, FSRS spaced repetition, flashcards,
  9 quiz types, matching, typing, listening, Writing and Speaking practice, dictionary, statistics,
  achievements, backup/restore, dark mode.

APK `IELTS_Vocabulary_Master.apk` – SHA-256 `89f49bc453659dd6e458e7e5e189c62194d631f26111ea5e53462a26af16e414`

[1.1.0]: https://github.com/COngtuthien/English-app/releases/tag/v1.1.0
[1.0.5]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.5
[1.0.4]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.4
[1.0.3]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.3
[1.0.2]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.2
[1.0.1]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.1
[1.0.0]: https://github.com/COngtuthien/English-app/releases/tag/v1.0.0
