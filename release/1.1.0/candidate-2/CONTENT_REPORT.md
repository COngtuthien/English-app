# Content report – 1.1.0 RC2

_All numbers are produced by `tools/content/build_content.py` / `quality_audit.py` on 2026-12-01 and match the
packs inside the RC2 APK. Detailed, regenerated documents: `docs/CONTENT_QUALITY_AUDIT.md`,
`docs/LESSON_COVERAGE_MATRIX.md`, `docs/CONTENT_GENERATION_PROGRESS.md`, `docs/SPEAKING_WRITING_CONTENT_REPORT.md`._

## Lessons shipped vs targets

| Module | Testing build (vc 7) | **RC2 (vc 8)** | Added | Target | Gap |
|---|---:|---:|---:|---:|---:|
| Speaking Part 1 | 204 | **250** | +46 | 250 | 0 ✅ |
| Speaking Part 2 (cue cards) | 27 | **56** | +29 | 100 | **44** |
| Speaking Part 3 | 29 | **150** | +121 | 150 | 0 ✅ |
| Writing Task 1 | 16 | **42** | +26 | 60 | **18** |
| Writing Task 2 | 13 | **67** | +54 | 120 | **53** |
| **Total** | 289 | **565** | **+276** | 680 | **115** |

The counts include the 52 forecast / recent-topic lessons (P1 12, P2 26, T1 6, T2 8), which were **not changed**
in this round: no newer sources were researched, and nothing was fabricated to refresh them.
Targets for Part 2, Task 1 and Task 2 were **not reached**. The authoring speed allowed by the quality rules (each
lesson fully bilingual, every keyword defined, Task 1 numbers checked against the chart) is the limiting factor.
The gaps are exact and the pipeline is ready to continue (see "How to continue").

## Quality evidence

* Lessons blocked by validation (not shipped): **0**. Every shipped lesson passed the required-field, length,
  translation, keyword, duplicate, type and chart-integrity rules listed in `docs/CONTENT_QUALITY_AUDIT.md`.
* Model-answer sentences: **3,537**, all with a Vietnamese translation (100 %). Writing sentences with
  sentence-level commentary: 1,221 of 1,221. Every Task 1/Task 2 answer has paragraph-by-paragraph analysis.
* Interactive keywords: **1,980** distinct keywords used (2,460 keyword links); lexicon **1,983** entries, each with
  Vietnamese meaning, English explanation and a bilingual example; **676** linked to an existing vocabulary-database
  entry (saving them also adds the word to the normal flashcard queue). Collocations exist for 358 entries,
  synonyms for 261, usage notes for 184 – enrichment is incomplete.
* Task 1: every number in every model answer is present in the chart data or a declared derived value.
* Task 2: the declared essay type must match the question wording; ≥ 3 paraphrasing alternatives per essay.
* No statistics are presented as real facts: Speaking/Task 2 sentences with research or percentage claims are
  flagged unless clearly hypothetical; the audit currently reports 0 such claims.
* Duplicates: exact and near-duplicate questions are blocked. One new Part 2 card that matched an existing forecast
  card in substance was removed by hand. 3 similar-but-different pairs remain listed as review warnings
  (e.g. "comfortable clothes" vs "comfortable shoes"). Also listed: 9 Part 2 answers open with "I'd like to …"
  (a style warning, not an error).

## Type balance

* Task 1 visuals: line 7, bar 5, pie 5, table 7, process 7, map 6, mixed 3, multi 2.
* Task 2 essays: opinion 15, discuss 13, advantages/disadvantages 8, cause 8, problem 7, positive/negative 7,
  two-part 7, mixed 2.
* Part 3 question types: evaluate 41, compare 28, explain 25, opinion 21, solution 19, cause 8, predict 7,
  hypothetical 1.

## Topic coverage (from docs/LESSON_COVERAGE_MATRIX.md)

70 topics have content. Still thin or missing: **social development (none)**, migration (2), public policy (2),
agriculture & food production (2), advertising (3), energy (no Task 2), water (no Task 2); several Speaking-only
everyday topics have no Part 3 or Writing lesson (hometown, accommodation, daily routine).

## What this content is and is not

* Original material written by AI for practice. It is **not** official IELTS material, it was **not** copied from
  commercial books, and **no answer has been officially graded**. Band 7–8 is the intended style, not a score.
* Forecast lessons are labelled reported / prediction / practice prompt with their sources and dates and are never
  presented as official exam questions.
* No human IELTS teacher has reviewed this content yet. That review is recommended before a public release.

## How to continue

Write a batch in `content/speaking/*.lsn` or `content/writing/*.lsn` plus `content/lexicon/*.lex` (format:
`content/FORMAT.md`), run `python tools/content/build_content.py --check --missing`, fix what it reports, then
`python tools/content/build_content.py` (pack versions bump automatically), `flutter test`, rebuild the APK.
Priorities: Part 2 (+44, vary openings), Task 2 (+53, more two-part/mixed/cause and the thin topics above),
Task 1 (+18, more multi/mixed and bar charts).
