# Writing content sources

| Content | Source / classification | Notes |
|---|---|---|
| Task structure and requirements (Academic Writing 60 min; Task 1 ≥150 words, about 20 min, graphs/charts/tables or a diagram of an object/device/process/event; Task 2 ≥250 words, about 40 min, counts twice as much as Task 1) and the criteria names (Task achievement / Task response, Coherence and cohesion, Lexical resource, Grammatical range and accuracy) | Official – https://ielts.org/take-a-test/test-types/ielts-academic-test/ielts-academic-format-writing (read 2026-11-30) | Facts only; used for timers, word targets and the self-review checklist. No band descriptors are reproduced; the app never estimates a band. |
| Academic Task 1 lessons and their chart / table / process / map data (`content/writing/t1_*.lsn`) | **Original** – prompts and data invented for practice | Countries are anonymised ("Country A/B/C") or places fictional (e.g. "Brookton", "Northport") so invented figures are never presented as real statistics. Every number in a model answer is machine-checked against the chart data (or an explicit `derived:` calculation). Charts are rendered in the app from this data – no external images. |
| Task 2 lessons (`content/writing/t2_*.lsn`) | **Original** prompts and model essays | Typical IELTS-style prompts; not real exam questions. |
| Writing "trend" lessons (`content/forecast/t1_*`, `t2_*`) | Topic domains predicted by third-party sites – see docs/FORECAST_SOURCES.md | Prompts, data and essays are original; labelled as predictions, never as reported exam questions. |
| Essay-type and visual-type guides (`lib/features/writing/writing_guides.dart`) | **Original** Vietnamese explanations | |
| Rule-based writing assistance (`lib/domain/writing/writing_checker.dart`) | **Original** deterministic checks | Word count, paragraphs, repetition, overview/position/conclusion signals, contractions, very long sentences. Labelled "hỗ trợ viết (không phải chấm điểm)". |
| 1.0.x Writing vocabulary exercises | Unchanged (see DATASET_SOURCES.md) | Available under "Bài tập từ vựng Writing". |

General Training Task 1 letters are intentionally **not** mixed into the Academic Task 1 lessons.
Quality status: written and self-reviewed by the AI developer (Claude); **no human examiner or linguist review yet.**
