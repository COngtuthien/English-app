# Content report – 1.1.0 RC4

_Numbers from `tools/content/build_content.py` / `quality_audit.py` (2026-12-01), matching the packs in the RC4 APK.
Regenerated details: `docs/CONTENT_QUALITY_AUDIT.md`, `docs/LESSON_COVERAGE_MATRIX.md`,
`docs/SPEAKING_WRITING_CONTENT_REPORT.md`._

## Lessons

| Module | RC3 | **RC4** | Target |
|---|---:|---:|---:|
| Speaking Part 1 | 250 | **250** | 250 |
| Speaking Part 2 | 100 | **100** | 100 |
| Speaking Part 3 | 150 | **150** | 150 |
| Writing Task 1 | 60 | **60** | 60 |
| Writing Task 2 | 120 | **128** | 120 |
| **Total unique ids** | 680 | **688** | 680 |

Forecast lessons: 52 (P1 12, P2 26, T1 6, T2 8) – included in the totals, not extra. No lesson was removed in RC4;
all ids are stable. The one id removed in RC3 (`p1-clothes-comfort-01`) is now registered in `content/retired.json`
so user history keeps its question.

## New lessons (Task 2 +8, underrepresented topics)

* **Water** (Task 2: 0 → 3): `t2-water-scarcity` (problems/solutions), `t2-water-pricing` (free vs pay-per-use,
  discuss), `t2-water-supply-public` (government vs private supply, opinion).
* **Energy** (Task 2: 1 → 3): `t2-household-energy-use` (causes + encouragement), `t2-fossil-fuel-transition`
  (fast vs gradual, discuss).
* **Social media** (Task 2: 1 → 4 incl. existing): `t2-social-media-mental-health` (opinion),
  `t2-social-media-relationships` (advantages vs disadvantages), `t2-social-media-oversharing` (two-part: why + risks).
  Misinformation was already covered (`t2-media-fake-news`), so no near-duplicate was added.

Coverage now (P1/P2/P3/T1/T2): Water 0/1/1/3/3 · Energy 0/0/2/3/3 · Social media 7/0/2/0/4. No topic in the
coverage matrix is "thin" or "none".

## Quality review of existing lessons (what was actually done)

A complete line-by-line expert review of 680 lessons was **not** possible in this round. Instead every lesson was
scanned by heuristics, and every flagged lesson was read and fixed or cleared by hand:

| Check (all lessons) | Flagged | Outcome |
|---|---:|---|
| Part 2 formulaic opener "The X I'd like to talk about/describe…" | 13 | 10 rewritten with varied, natural openings (EN + VI); 3 kept as examples of the standard opener |
| Essay-style "Firstly / Secondly" in Speaking | 5 | 4 Part 2 + 1 Part 3 rewritten with spoken signposting ("For one thing… On top of that…"); explanation notes updated |
| Identical story templates | 1 | `p2-book-useful` told the same "habit book" story as `p2-fc-book-enjoyed` → rewritten as a personal-finance book (new story, notes, plan, analysis, grammar) |
| Part 2 with very few contractions (written style) | 11 | Read: natural past-tense narratives – no change |
| Part 3 without reasoning markers | 4 | Read: all give reasons and examples – no change |
| Task 1 trend verb vs numbers ("rose from A to B" with A > B) | 0 | – |
| Task 1 map descriptions vs map coordinates (8 maps) | 1 | `t1-map-fishing-village`: houses "reduced to roughly half" but data shows < ⅓ → text and feature note corrected (data unchanged) |
| Task 1 process order vs diagram stages | 1 | Read: order correct (heuristic false positive) |
| Task 1 unit mismatches | 17 | Read: units live in sub-charts / table headers – correct |
| Task 2 thesis position vs conclusion | 0 | – |
| Task 2 repeated endings "A combination of…" | 4 | 2 varied |
| Untranslated / leftover English in Vietnamese | 1 | "Có, phim Inception." – a film title, correct |

Automated validation (blocking) still covers required fields, 100 % translations, keyword definitions, chart
numbers, Task 2 type vs wording, duplicates (Jaccard ≥ 0.85), unsupported statistics (0 found), reused sentences (0).
Remaining review warnings: 5 similar question pairs (0.60–0.67), each read and kept because they practise different
things (listed in `docs/CONTENT_QUALITY_AUDIT.md`).

## Keywords and collocations

| | RC3 | RC4 |
|---|---:|---:|
| Lexicon entries | 2,448 | **2,481** |
| Distinct keywords used in lessons | 2,447 | **2,477** (3,399 links) |
| Linked to the vocabulary database | 812 | **819** |
| Entries with collocations | 539 | **713** |
| Model-answer sentences translated | 4,945 / 4,945 | **5,048 / 5,048** |

* 147 frequent words and phrasal verbs received common collocations, matched by **headword and sense** (four lists
  whose sense did not match – *ease, connection, experience, delay* – were corrected; one overwritten line on
  *gain valuable experience* was restored). New entries include collocations, usage notes and synonyms where natural.
* Every highlighted expression is validated to exist in its model answer's marker and to resolve to a lexicon entry
  with Vietnamese meaning, English explanation and a bilingual example; the keyword sheet and saving were checked on
  the device. Saving the same keyword from several lessons creates one phrase, one card and one queue entry (test).
* New build guards: a keyword shipped in the bundled packs stays in the packs even if no lesson uses it any more
  (so saved phrases keep their definition), and a shipped lesson id cannot disappear unless it is registered as
  retired.

## What this content is and is not

Original material written with AI assistance for practice; not official IELTS material; not copied from commercial
books; **no answer has been officially graded**; no human IELTS teacher has reviewed it yet. Forecast items keep their
source, period and reliability labels and are never presented as official questions.
