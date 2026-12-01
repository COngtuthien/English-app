# Forecast & recent-topic sources

All sources were opened and read on **2026-11-30** (verification date). Raw notes:
`content/forecast/RESEARCH_NOTES_2026-11-30.md` and `content/forecast/WRITING_RESEARCH_NOTES_2026-11-30.md`.
The machine-readable registry used by the app is `content/sources.txt` (shown in the app with each forecast lesson).

**IELTS does not publish its question bank.** No source below is official, and no topic is guaranteed to appear.
From every third-party source **only short topic titles / topic domains** were taken (facts about what was reported
or predicted). Every question wording, cue-card bullet, Part 3 question, Task 1 data set, essay prompt, model answer,
translation and explanation in the app is **original** work written for the app. No sample answers were copied.

| ID | Source | URL | Class in app | Published / updated | Verified | Period | Rights / usage |
|---|---|---|---|---|---|---|---|
| sf_2026q4 | Scorefactory – IELTS Speaking Forecast & Recent Topics (Sep–Dec 2026) | https://en.scorefactory.io/ielts_speaking_forecast | Third-party candidate reports | forecast 2026-09-29; last report 2026-11-29 | 2026-11-30 | Sep–Dec 2026 | © Scorefactory, all rights reserved – titles only |
| dep_2026q4 | Daily English Pro – Speaking Predictions (Nov–Dec 2026 reported themes) | https://www.dailyenglishpro.com/en/guides/ielts-speaking-predictions | Third-party candidate reports (via ielts.jp list) | updated 2026-11-27 | 2026-11-30 | Sep–Dec 2026 | © 2026 Daily English Pro – titles only |
| dep_2027q1 | Daily English Pro – January to April 2027 preview | same page, section "January to April 2027 …" | Third-party prediction | updated 2026-11-27 | 2026-11-30 (section text read directly) | Jan–Apr 2027 | © 2026 Daily English Pro – titles + status labels only |
| jur_2026q4 | JurassicIELTS – Speaking forecast Sep–Dec 2026: topic families | https://jurassicielts.com/speaking/articles/ielts-speaking-forecast-september-december-2026/ | Third-party prediction | 2026-10-14 (reviewed 2026-11-09) | 2026-11-30 | Sep–Dec 2026 | © 2026 JurassicIELTS – used only as organising background |
| cat_2026 | Cathoven – IELTS Writing Task 2 Topics 2026 | https://resources.cathoven.com/ielts-writing-task-2/topics-2026 | Third-party prediction | updated 2026-04-29 | 2026-11-30 | Writing trends 2026–2027 | © 2026 Cathoven – topic ideas only |
| dep_w2026 | Daily English Pro – IELTS Writing Predictions Task 1 and Task 2 (2026) | https://www.dailyenglishpro.com/en/guides/ielts-writing-predictions | Third-party prediction | updated 2026-11-09 | 2026-11-30 | Writing trends 2026–2027 | © 2026 Daily English Pro – topic domains only |

## Classification rules used in the app
* **Thí sinh báo cáo (bên thứ ba)** – the topic title appears in a third-party list that says it is built from candidate
  reports. Shown with the source name, publication and verification date.
* **Dự đoán (bên thứ ba)** – the topic appears only in a prediction / forecast list.
* **Đề luyện tập gốc** – everything else (questions written for the app).
* Writing: no source provided verifiable, month-dated, candidate-reported Academic Writing questions after April 2026
  (one site returned HTTP 403 to automated access and was not accessed further; another returned 404). Therefore the app
  contains **no Writing item labelled as a verified recent exam question**; Writing "trend" lessons are original prompts on
  predicted topic domains and say so.

## Periods
* `2026-09_12` Sep–Dec 2026 – current season, candidate reports + forecasts.
* `2027-01_04` Jan–Apr 2027 – upcoming season, predictions only (no candidate reports exist before January).
* `2026-2027_w` Writing trends 2026–2027 – predicted domains, original prompts.

## Updating forecasts
The app is offline and never downloads forecasts by itself. New forecasts arrive through a new APK (bundled pack version
bump) or through a content-pack JSON file imported on the "Gói nội dung bài học" screen. To update: re-check the sources,
update `content/sources.txt` (dates) and the forecast `.lsn` files, run `python tools/content/build_content.py`.
