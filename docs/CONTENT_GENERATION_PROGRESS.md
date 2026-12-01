# Content generation progress

_Generated 2026-12-01T09:00:45. Each `.lsn` file is one authored batch; this table is rebuilt from the files on every run, so it is always in sync with what is actually in the repository._

| Kind | Complete | Target | Remaining |
|---|---:|---:|---:|
| Speaking Part 1 | 204 | 250 | 46 |
| Speaking Part 2 | 27 | 100 | 73 |
| Speaking Part 3 | 29 | 150 | 121 |
| Writing Task 1 | 16 | 60 | 44 |
| Writing Task 2 | 13 | 120 | 107 |

## Batches (files)

| File | P1 | P2 | P3 | T1 | T2 | Complete |
|---|---:|---:|---:|---:|---:|---:|
| content/forecast/p1_fc_b01.lsn | 12 | 0 | 0 | 0 | 0 | 12 |
| content/forecast/p2_fc_b01.lsn | 0 | 6 | 0 | 0 | 0 | 6 |
| content/forecast/p2_fc_b02.lsn | 0 | 5 | 0 | 0 | 0 | 5 |
| content/forecast/p2_fc_b03.lsn | 0 | 5 | 0 | 0 | 0 | 5 |
| content/forecast/p2_fc_b04.lsn | 0 | 5 | 0 | 0 | 0 | 5 |
| content/forecast/p2_fc_b05.lsn | 0 | 5 | 0 | 0 | 0 | 5 |
| content/forecast/t2_fc_b01.lsn | 0 | 0 | 0 | 0 | 3 | 3 |
| content/forecast/t2_fc_b02.lsn | 0 | 0 | 0 | 0 | 3 | 3 |
| content/speaking/p1_b01_work_study_home.lsn | 22 | 0 | 0 | 0 | 0 | 22 |
| content/speaking/p1_b02_family_friends_routine_hobbies.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b03_reading_music_movies_food.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b04_cooking_shopping_tech_phones.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b05_social_weather_sports_exercise.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b06_transport_places_holidays_travel.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b07_clothes_photo_animals_plants.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_b08_art_languages_childhood_memories.lsn | 24 | 0 | 0 | 0 | 0 | 24 |
| content/speaking/p1_work_studies.lsn | 2 | 0 | 0 | 0 | 0 | 2 |
| content/speaking/p2_people.lsn | 0 | 1 | 0 | 0 | 0 | 1 |
| content/speaking/p3_b01.lsn | 0 | 0 | 10 | 0 | 0 | 10 |
| content/speaking/p3_b02.lsn | 0 | 0 | 8 | 0 | 0 | 8 |
| content/speaking/p3_b03.lsn | 0 | 0 | 10 | 0 | 0 | 10 |
| content/speaking/p3_education.lsn | 0 | 0 | 1 | 0 | 0 | 1 |
| content/writing/t1_b01.lsn | 0 | 0 | 0 | 5 | 0 | 5 |
| content/writing/t1_b02.lsn | 0 | 0 | 0 | 5 | 0 | 5 |
| content/writing/t1_b03.lsn | 0 | 0 | 0 | 5 | 0 | 5 |
| content/writing/t1_line.lsn | 0 | 0 | 0 | 1 | 0 | 1 |
| content/writing/t2_b02.lsn | 0 | 0 | 0 | 0 | 3 | 3 |
| content/writing/t2_b03.lsn | 0 | 0 | 0 | 0 | 3 | 3 |
| content/writing/t2_education.lsn | 0 | 0 | 0 | 0 | 1 | 1 |

## How to resume

1. Pick the kind with the largest gap and the thinnest topics in docs/LESSON_COVERAGE_MATRIX.md.
2. Write a new batch file (`content/speaking|writing/<kind>_bNN.lsn`, format in content/FORMAT.md) – never edit ids of shipped lessons.
3. `python tools/content/build_content.py --check --missing --quiet` → add missing keywords to a new `content/lexicon/*.lex` file.
4. `python tools/content/build_content.py` (packs + reports; pack versions bump automatically), `flutter test test/db/lessons_test.dart test/unit`.
5. Commit the batch.
