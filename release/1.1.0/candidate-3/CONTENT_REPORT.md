# Content report – 1.1.0 RC3

_All numbers are produced by `tools/content/build_content.py` / `quality_audit.py` on 2026-12-01 and match the
packs inside the RC3 APK. Comparisons with RC2 were computed from the RC2 packs in commit `75b6cc2`. Detailed,
regenerated documents: `docs/CONTENT_QUALITY_AUDIT.md`, `docs/LESSON_COVERAGE_MATRIX.md`,
`docs/CONTENT_GENERATION_PROGRESS.md`, `docs/SPEAKING_WRITING_CONTENT_REPORT.md`._

## Lessons shipped vs targets

| Module | RC2 (vc 8) | **RC3 (vc 9)** | New | Target | Gap |
|---|---:|---:|---:|---:|---:|
| Speaking Part 1 | 250 | **250** | 1 replaced | 250 | 0 ✅ |
| Speaking Part 2 (cue cards) | 56 | **100** | +44 | 100 | 0 ✅ |
| Speaking Part 3 | 150 | **150** | – | 150 | 0 ✅ |
| Writing Task 1 | 42 | **60** | +18 | 60 | 0 ✅ |
| Writing Task 2 | 67 | **120** | +53 | 120 | 0 ✅ |
| **Total (unique lesson ids)** | 565 | **680** | **+115** | 680 | **0** |

* All RC2 lessons were preserved except `p1-clothes-comfort-01`, which asked essentially the same thing as the
  existing "comfortable shoes" question; it was replaced by `p1-clothes-weekdays-01` (Part 1 total unchanged).
* The 52 forecast / recent-topic lessons keep their ids, sources, dates and labels. Only the opening sentence of
  four forecast Part 2 answers was rewritten (see "Style review"); no forecast question or source was changed and
  no new "predicted" questions were added.
* User progress is keyed by lesson id, so progress, bookmarks, drafts and recordings for all preserved lessons
  carry over (verified on upgrades from 1.0.5, 1.1.0+7 and RC2).

## Quality evidence (automated validation)

* Lessons blocked by validation (not shipped): **0**. Every shipped lesson passed the required-field, length,
  translation, keyword, duplicate, essay-type and chart-integrity rules in `docs/CONTENT_QUALITY_AUDIT.md`.
* Model-answer sentences: **4,945** (RC2 3,537), all with a Vietnamese translation (**100 %**). Writing sentences
  with sentence-level commentary: 2,057 of 2,057; every Task 1/Task 2 answer has paragraph-by-paragraph analysis.
* Answer length (words) – Part 2: 220–338, median 264 · Task 1: 150–226, median 189 · Task 2: 250–336, median 286.
* Interactive keywords: **2,447** distinct (3,327 keyword links). Lexicon **2,448** entries (RC2 1,983), each with
  Vietnamese meaning, English explanation and a bilingual example; **812** linked to a vocabulary-database entry
  (RC2 676), so saving them also feeds the normal flashcard queue. One lexicon entry is unused.
* Collocations: **539** entries (RC2 358) – 109 of the most frequently used keywords received common collocations
  in this round. Synonyms 299, usage notes/patterns 203. Enrichment is still incomplete (≈ 22 % of entries).
* Words used in a different sense got their own entries (e.g. *competition* = rivalry, *suspects* = people,
  *spoil* = ruin vs *spoil (a child)*), so the meaning shown always matches the sentence.
* Task 1: every number in every model answer is present in the chart data or a declared `derived:` value.
* Task 2: the declared essay type must match the question wording; two-part questions need two question marks;
  every essay has ≥ 3 paraphrasing alternatives, a tagged thesis and ≥ 2 tagged topic sentences.
* No statistics are presented as real facts: research/percentage claims in Speaking and Task 2 are flagged unless
  clearly hedged; the audit reports **0** such claims. Illustrative numbers in essays are written as examples.
* Duplicates: 0 exact or near-duplicate questions (Jaccard ≥ 0.85 blocks). Reused sentences across lessons: 0.

## Style review done in this round

* **Part 2 openings:** the nine answers that began with "I'd like to …" (in `p2_b06/b07`, `p2_people` and four
  forecast cards) were rewritten with varied openings. Repeated-opener warnings: **0**.
* **Similar question pairs** (audit warnings, 0.6–0.67 similarity) were reviewed by reading both lessons:
  * `p1-clothes-comfort-01` vs comfortable shoes – same idea → replaced (see above);
  * kept, because they practise different things: `p1-phone-change-01` / `p1-phones-01` (changing phones vs
    phone habits), `p2-late-important` / `p2-lost-something` (being late vs losing an object),
    `p2-advert-remember` / `p2-lesson-memorable` (an advert vs a lesson), `t1-process-bottles-to-clothing` /
    `t1-process-glass` and `t1-process-coffee` / `t1-process-green-tea` (different processes and stages).
  These 5 pairs remain listed as review warnings; they are not errors.

## Type balance (all shipped lessons)

* Task 1 visuals: line 10, bar 8, pie 7, table 10, process 10, map 8, mixed 5, multi 2.
* Task 2 essays: opinion 26, discuss 23, advantages/disadvantages 15, positive/negative 14, cause 14, problem 13,
  two-part 11, mixed 4. New in RC3: opinion 11, discuss 10, adv/dis 7, pos/neg 7, cause 6, problem 6, two-part 4,
  mixed 2.

## Topic coverage

The 115 new lessons deliberately targeted the topics that were thin in RC2:

| Topic | RC2 lessons | New in RC3 | RC3 (P1/P2/P3/T1/T2) |
|---|---:|---:|---|
| Social development | 0 | 7 | 0 / 2 / 0 / 1 / 4 |
| Migration | 2 | 8 | 0 / 1 / 2 / 2 / 5 |
| Public policy | 2 | 7 | 0 / 1 / 0 / 1 / 7 |
| Agriculture & food production | 2 | 10 | 0 / 1 / 1 / 5 / 5 |
| Advertising | 3 | 7 | 0 / 1 / 2 / 1 / 6 |

Other new Task 2 topics: employment (automation, job security vs salary, after-hours messages), health (apps and
wearables, sugar tax, smoking ban, prevention vs treatment), crime (surveillance, community service, teen
cybercrime), culture (free museums, commercial festivals), family (grandparents raising children), reading,
environment and economy. New Part 2 cue cards span ~40 everyday topics (neighbours, gifts, photos, plants, weather,
time management …). No topic in the matrix is now "thin" or "none".

Still weaker: Hometown, Daily routine and Accommodation exist only as Speaking topics (natural for IELTS); Water &
resources and Energy have few Task 2 essays (0 and 1); Social media and Festivals have one Task 2 essay each.

## What this content is and is not

* Original material written by AI for practice. It is **not** official IELTS material, it was **not** copied from
  commercial books, and **no answer has been officially graded**. Band 7–8 is the intended style, not a score.
* "Automated validation" above means the rules were checked by scripts. **No human expert (IELTS teacher or
  examiner) has reviewed this content yet**; that review is recommended before a public release, especially for
  naturalness of the Vietnamese translations and for the argument quality of the Task 2 essays.
* Forecast lessons stay labelled reported / prediction / practice prompt with sources and dates and are never
  presented as official exam questions.

## How to continue

Write a batch in `content/speaking/*.lsn` or `content/writing/*.lsn` plus `content/lexicon/*.lex` (format:
`content/FORMAT.md`), run `python tools/content/build_content.py --check --missing` (it lists missing keywords,
review warnings and unused lexicon entries), fix what it reports, then `python tools/content/build_content.py`
(pack versions bump automatically), `flutter test`, rebuild the APK. Suggested next steps: human review of a
sample, more collocations/synonyms in the lexicon, Task 2 essays on water/energy/social media.
