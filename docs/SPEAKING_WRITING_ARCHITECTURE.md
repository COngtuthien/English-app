# Speaking & Writing expansion – architecture (v1.1.0)

## Goals and constraints
* Fully offline: no network permission, no remote content, no online AI/translation/speech services.
* Never touch the vocabulary content DB (`vocab_v1.db`) or reset learning progress.
* Separate bundled lesson content from user progress; content must be updatable by APK updates or by
  importing a pack file, without data loss.

## Storage

| File (app storage) | Attached as | Contents | Lifecycle |
|---|---|---|---|
| `user.db` | main | progress, settings, history (+ v2 tables below) | migrated in place, never recreated |
| `vocab_v1.db` | `c` | vocabulary (unchanged) | replaced only when `kContentVersion` changes |
| `lessons.db` | `l` | Speaking/Writing lessons, keyword lexicon, topics, sources, forecast periods, installed packs | rebuildable at any time from bundled + imported packs |

Before a user-schema upgrade the app copies `user.db` to `user_backup_v<old>.db` (rollback point).

### user.db schema v2 (migration 1 → 2, additive only)
`lesson_progress`, `lesson_bookmarks`, `saved_phrases`, `phrase_cards` (FSRS state, FK → saved_phrases,
cascade), `phrase_reviews`, `speaking_sessions`, `speaking_recordings`, `writing_drafts`.
Lesson ids are stable strings from the packs (e.g. `p1-work-01`), so progress survives every content rebuild.
Backups now include the v2 tables (not the audio files). Restoring a 1.0.x backup replaces only the tables
the backup contains – Speaking/Writing data is kept.

### lessons.db (schema `l`, `kLessonSchemaVersion`)
`packs`, `topics`, `sources`, `periods`, `lessons` (indexed columns + full lesson JSON in `data`;
`fingerprint` UNIQUE), `keywords` (lexicon, JSON in `data`, optional `entry_id` → vocabulary entry),
`lesson_keywords` (which lessons use which keyword). Lessons are stored document-style because a lesson
is a deep tree (paragraphs → sentences → keyword markers, outlines, chart data); relational columns exist
for everything that is filtered or joined.

## Content packs
* Authoring sources: `content/` (see `content/FORMAT.md`). `tools/content/build_content.py` parses,
  validates (per-kind completeness rules, bilingual sentences, keyword resolution, Task 1 number/chart
  consistency, duplicates, forecast metadata), links keywords to the vocabulary DB, and writes
  `assets/content/packs/*.json` + `assets/content/manifest.json` + the content report.
* Pack JSON: `{format: "ielts-lesson-pack", schema: 1, id, version, title_vi, published, topics, sources,
  periods, lexicon, lessons, checksum}`. `checksum` = SHA-256 of the compact JSON without the checksum
  (verified by the app – cross-language test in `test/db/lessons_test.dart`).
* Startup (`ContentSync.syncBundled`): bundled packs are imported when missing or when the manifest
  version is higher. Import is one transaction: replace the pack's rows, skip lessons whose question
  fingerprint (or id) already exists in another pack (counted as duplicates).
* User import (Content packs screen): validate → atomic import → copy the file to `content_packs/` so a
  future lesson-schema rebuild can re-import it.
* Forecast updates therefore arrive through APK updates or pack files – the app never claims to update
  forecasts automatically.

## Keywords → vocabulary
Model answers mark keywords inline: `[[surface]]` or `[[surface|lexicon key]]`. Every key must exist in the
lexicon (`content/lexicon/*.lex`, one definition per phrase, aliases via `forms:`). At build time a key that
equals a vocabulary headword gets `entry_id`. Saving a keyword:
* always creates a `saved_phrases` row + an FSRS `phrase_cards` row (phrase review session, same scheduler);
* if it has `entry_id` and the word is not learned yet, it is also queued in the existing `study_queue`, so it
  appears in the normal "learn new words" flashcards (no duplicate vocabulary rows).

## UI map
Speaking hub `/speaking` · Writing hub `/writing` · lesson list `/lessons?kinds=&topic=&qtype=&period=&bookmarked=`
· lesson `/lesson/:id` · topics `/lesson-topics/:area` · forecast `/forecast/:area` · speaking practice
`/speaking/practice/:id` · history `/speaking/history` · editor `/writing/editor?lesson=&draft=` · drafts
`/writing/drafts` · type guides `/writing/types` · structures `/writing/structures` · saved phrases `/phrases`
· phrase review `/phrases/review` · progress `/lesson-progress/:area` · packs `/content-packs`.
The 1.0.x Speaking vocabulary packs moved to `/speaking-packs`, the Writing vocabulary quiz to `/writing/vocab`.

## Honesty rules built into the product
* No automatic band score or pronunciation grading. Speaking/Writing self-checks use the official criteria
  *names* only; the rule-based writing checker is labelled "hỗ trợ viết (không phải chấm điểm)".
* Forecast items show class (reported / prediction), source, published and verified dates and a disclaimer.
* Model answers are labelled as original app content illustrating band 7–8 features, not official scores.
