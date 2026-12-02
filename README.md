<div align="center">

<img src="docs/screenshots/banner.png" alt="IELTS Vocabulary Master" width="100%" />

# IELTS Vocabulary Master

**An offline IELTS learning companion for Vocabulary, Speaking and Academic Writing – built for Vietnamese learners.**

[![Build Android APK](https://github.com/COngtuthien/English-app/actions/workflows/android-apk.yml/badge.svg)](https://github.com/COngtuthien/English-app/actions/workflows/android-apk.yml)
[![Build iOS](https://github.com/COngtuthien/English-app/actions/workflows/ios.yml/badge.svg)](https://github.com/COngtuthien/English-app/actions/workflows/ios.yml)
[![Latest release](https://img.shields.io/github/v/release/COngtuthien/English-app?label=latest%20release&color=4338CA)](https://github.com/COngtuthien/English-app/releases/latest)
![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Offline](https://img.shields.io/badge/internet-not%20required-16A34A)

### [⬇️ Download Latest Android APK – v1.1.0](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/IELTS_Vocabulary_Master_v1.1.0.apk)

<sub>86.4 MB · Android 7.0+ · SHA-256 `5cf4fecb…3100` ([SHA256.txt](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/SHA256.txt)) · [release notes](https://github.com/COngtuthien/English-app/releases/tag/v1.1.0)</sub>

[Download](#%EF%B8%8F-download) ·
[Screenshots](#-screenshots) ·
[Features](#-features) ·
[Content](#-learning-content) ·
[Install](#-installation) ·
[Tiếng Việt](#-giới-thiệu-tiếng-việt) ·
[Build](#-build-from-source) ·
[Privacy](#-privacy--permissions) ·
[Changelog](CHANGELOG.md)

</div>

---

IELTS Vocabulary Master is a Flutter app that works **entirely on the phone**: a 10,657-entry IELTS dictionary with
spaced-repetition flashcards, plus guided Speaking (Parts 1–3) and Academic Writing (Task 1 & 2) lessons with
bilingual model answers, interactive keywords, practice timers, local recordings and a writing editor. No account,
no ads, no analytics and – on Android – no internet permission at all.

## ⬇️ Download

| Version | Status | Download |
|---|---|---|
| **1.1.0** | **Latest stable** (2026-12-02) – vocabulary + IELTS Speaking & Academic Writing (688 lessons) | [**IELTS_Vocabulary_Master_v1.1.0.apk**](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/IELTS_Vocabulary_Master_v1.1.0.apk) (86,392,873 bytes) · [SHA256.txt](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/SHA256.txt) · [release notes](https://github.com/COngtuthien/English-app/releases/tag/v1.1.0) |
| 1.0.5 | Previous release (vocabulary, flashcards, quizzes, dictionary) | [IELTS_Vocabulary_Master_v1.0.5.apk](https://github.com/COngtuthien/English-app/releases/download/v1.0.5/IELTS_Vocabulary_Master_v1.0.5.apk) · [SHA-256](https://github.com/COngtuthien/English-app/releases/download/v1.0.5/IELTS_Vocabulary_Master_v1.0.5.apk.sha256) · [release notes](https://github.com/COngtuthien/English-app/releases/tag/v1.0.5) |

SHA-256 of the v1.1.0 APK: `5cf4fecbf4823b1c810fb757e7c97b842d623feea6f1828c0026a18a73343100`.
Older versions (1.0.0–1.0.4) remain available on the [Releases page](https://github.com/COngtuthien/English-app/releases).

All builds are signed with the same key, so a newer version installs **over** an older one and keeps your progress.

## 📱 Screenshots

> Real screenshots from the Android emulator (Android 16). Speaking & Writing screens show version 1.1.0; the rest of
> the UI is unchanged since 1.0.5.

**Speaking**

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/speaking_hub.png" width="190"/><br/><sub><b>Speaking hub</b></sub></td>
    <td align="center"><img src="docs/screenshots/speaking_cue_card.png" width="190"/><br/><sub><b>Part 2 cue card + source note</b></sub></td>
    <td align="center"><img src="docs/screenshots/speaking_model_answer.png" width="190"/><br/><sub><b>Bilingual model answer</b></sub></td>
    <td align="center"><img src="docs/screenshots/keyword_sheet.png" width="190"/><br/><sub><b>Keyword sheet</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/speaking_practice.png" width="190"/><br/><sub><b>Timed practice + recording</b></sub></td>
    <td align="center"><img src="docs/screenshots/speaking_history.png" width="190"/><br/><sub><b>History & recordings</b></sub></td>
    <td align="center"><img src="docs/screenshots/speaking_list.png" width="190"/><br/><sub><b>Part 2 lesson list</b></sub></td>
    <td align="center"><img src="docs/screenshots/forecast.png" width="190"/><br/><sub><b>Forecast topics</b></sub></td>
  </tr>
</table>

**Academic Writing**

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/writing_hub.png" width="190"/><br/><sub><b>Writing hub</b></sub></td>
    <td align="center"><img src="docs/screenshots/writing_task1_chart.png" width="190"/><br/><sub><b>Task 1 chart from data</b></sub></td>
    <td align="center"><img src="docs/screenshots/writing_task2_outline.png" width="190"/><br/><sub><b>Task 2 outline</b></sub></td>
    <td align="center"><img src="docs/screenshots/writing_task2_sentences.png" width="190"/><br/><sub><b>Sentence-by-sentence essay</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/writing_editor.png" width="190"/><br/><sub><b>Editor: timer, word count, autosave</b></sub></td>
    <td align="center"><img src="docs/screenshots/dark_writing_chart.png" width="190"/><br/><sub><b>Dark mode</b></sub></td>
    <td align="center"><img src="docs/screenshots/practice.png" width="190"/><br/><sub><b>Practice tab</b></sub></td>
    <td></td>
  </tr>
</table>

**Vocabulary, flashcards & progress**

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="190"/><br/><sub><b>Home</b></sub></td>
    <td align="center"><img src="docs/screenshots/topics.png" width="190"/><br/><sub><b>Topics & skills</b></sub></td>
    <td align="center"><img src="docs/screenshots/flashcard_front.png" width="190"/><br/><sub><b>Flashcard</b></sub></td>
    <td align="center"><img src="docs/screenshots/flashcard_back.png" width="190"/><br/><sub><b>Answer & FSRS grading</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/quiz.png" width="190"/><br/><sub><b>Quiz</b></sub></td>
    <td align="center"><img src="docs/screenshots/dictionary.png" width="190"/><br/><sub><b>Dictionary search</b></sub></td>
    <td align="center"><img src="docs/screenshots/word_detail.png" width="190"/><br/><sub><b>Word details</b></sub></td>
    <td align="center"><img src="docs/screenshots/statistics.png" width="190"/><br/><sub><b>Statistics</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/achievements.png" width="190"/><br/><sub><b>Achievements</b></sub></td>
    <td align="center"><img src="docs/screenshots/profile.png" width="190"/><br/><sub><b>Profile</b></sub></td>
    <td align="center"><img src="docs/screenshots/dark_home.png" width="190"/><br/><sub><b>Dark mode</b></sub></td>
    <td align="center"><img src="docs/screenshots/dark_flashcard.png" width="190"/><br/><sub><b>Dark flashcard</b></sub></td>
  </tr>
</table>

## ✨ Features

### Vocabulary
- **Offline dictionary** of 10,657 IELTS entries – words, phrasal verbs, idioms, collocations, Writing & Speaking
  expressions – with Vietnamese meanings, English definitions, UK/US IPA, examples, collocations, synonyms/antonyms.
- Search in **English or Vietnamese, with or without diacritics** (`moi truong` finds *environment*), SQLite FTS4.
- **Flashcards** in four modes (EN→VI, VI→EN, definition→word, cloze) with tap-to-reveal and swipe navigation.
- **FSRS-6 spaced repetition** decides what to review and when; daily goal and review queue.
- **Quizzes**: 9 question types plus a mixed test, matching, typing and listening practice.
- 50 IELTS topics plus skill groups, favourites, difficult words, statistics, achievements, study calendar, reminder.

### Speaking (1.1.0)
- **Part 1, Part 2 (cue cards) and Part 3** lessons: question + Vietnamese translation → task analysis →
  brainstorming → answer directions / one-minute plan → outline → original Band 7–8-*style* model answer.
- Display as **English, Vietnamese, bilingual or sentence by sentence**, with adjustable font size.
- **Highlighted keywords**: tap for the Vietnamese meaning, English explanation, example + translation,
  collocations and usage notes; **save** them as FSRS phrase flashcards (linked words also join the vocabulary queue).
- **Practice mode**: 1-minute preparation and 2-minute speaking timers, **recording kept only on the device**,
  playback and deletion, self-check against the four public Speaking criteria (no automatic score), practice history.

### Academic Writing (1.1.0)
- **Task 1**: line, bar, pie, table, process, map and mixed charts **drawn from data**, with table view and zoom;
  key features, overview planning, paragraph and sentence analysis; every number in a model answer matches the chart.
- **Task 2**: question type, thesis, outline, body-paragraph development, model essay with Vietnamese translation,
  sentence-by-sentence commentary, grammar points, paraphrasing alternatives, common mistakes.
- **Writing editor**: timer, live word count, **autosaved drafts**, plan panel, rule-based hints (clearly not a score),
  self-assessment checklist, compare with the model answer, export to a `.txt` file.

### Forecast topics (1.1.0)
- Bundled, offline topic packs for Sep–Dec 2026 and Jan–Apr 2027, each with **source name, period and check date**.
- Every item is labelled *reported by candidates*, *third-party prediction* or *practice prompt*.
- IELTS does not publish its questions: **no forecast topic is guaranteed to appear in a real test**. Questions,
  model answers and translations are written for this app.

## 📊 Learning content

Counts from the content packs bundled in v1.1.0 (`assets/content/manifest.json`) and the
vocabulary database (`assets/db/vocab.db`):

| Module | Lessons |
|---|---:|
| Speaking Part 1 | 250 |
| Speaking Part 2 (cue cards) | 100 |
| Speaking Part 3 | 150 |
| Academic Writing Task 1 | 60 |
| Academic Writing Task 2 | 128 |
| **Total unique lessons** | **688** |
| …of which forecast / recent-topic lessons (already included above, not extra) | 52 (P1 12 · P2 26 · T1 6 · T2 8) |

| Other content | Count |
|---|---:|
| Vocabulary entries | 10,657 |
| Model-answer sentences with a Vietnamese translation | 5,048 of 5,048 (100 %) |
| Writing sentences with sentence-level commentary | 2,161 of 2,161 |
| Interactive keyword definitions | 2,481 (819 linked to the dictionary; 713 with collocations) |

> **About the model answers.** They are original educational examples written with AI assistance and checked by
> automated validators (translations, keywords, chart numbers, essay type, duplicates, unsupported statistics). They
> show Band 7–8-style features but **have not been officially graded**, and no IELTS teacher has reviewed them yet.
> Details: [`docs/CONTENT_QUALITY_AUDIT.md`](docs/CONTENT_QUALITY_AUDIT.md) ·
> [`docs/LESSON_COVERAGE_MATRIX.md`](docs/LESSON_COVERAGE_MATRIX.md).

## 🧭 Offline architecture

```mermaid
flowchart LR
  UI["Flutter UI · Material 3"] --> P["Riverpod providers"]
  P --> R["Repositories"]
  R --> U[("user.db<br/>progress · reviews · bookmarks<br/>saved phrases · drafts · settings")]
  U -. ATTACH .-> V[("vocab_v1.db<br/>10,657 entries + FTS4<br/>copied from the APK")]
  U -. ATTACH .-> L[("lessons.db<br/>688 lessons<br/>built from bundled packs")]
  R --> F[("recordings/<br/>local audio files")]
```

- **Flutter / Dart** with Riverpod and GoRouter; storage in **SQLite** (`sqflite`).
- `vocab.db` ships inside the APK and is copied on first launch. `lessons.db` is built from checksummed JSON content
  packs in the APK; it holds content only and is rebuilt automatically if it is ever unreadable.
- `user.db` holds everything personal (progress, reviews, bookmarks, saved phrases, drafts, practice history).
  It is snapshotted before schema upgrades and never reset by content updates.
- Speaking recordings are audio files in the app's private storage; they are never uploaded and are not included
  in backups.
- No mandatory internet access, no account registration, no cloud service.

## 📦 Installation

**Requirements:** Android **7.0 (API 24) or later**. The APK is about 82 MB; on first launch the app also copies its
33 MB vocabulary database and builds a ~6 MB lesson database, so keep roughly 200 MB free.

1. Download [`IELTS_Vocabulary_Master_v1.1.0.apk`](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/IELTS_Vocabulary_Master_v1.1.0.apk) and
   check its SHA-256 against [`SHA256.txt`](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/SHA256.txt) (optional but recommended).
2. Open the file on your phone and allow "install unknown apps" for your browser or file manager if asked.
3. Tap **Install**.

**Updating:** install the new APK **over** the existing app – **do not uninstall first**, uninstalling deletes your
progress. For extra safety, make a backup first (*Cá nhân → Sao lưu & khôi phục*).

**First launch after installing or updating:** a screen *"Đang chuẩn bị dữ liệu từ vựng và bài học…"* appears while
the lessons are imported (about 10–25 seconds on the emulator, once). If the app is closed during this step, simply
open it again – the import is redone and no progress is lost.

## 🚀 Getting started

**Vocabulary → Speaking → Writing → Review**

1. **Vocabulary** – on *Trang chủ*, tap **Học từ mới** for today's words, then **Ôn tập** when reviews are due.
2. **Speaking** – *Luyện tập → Speaking* → choose **Part 1, Part 2 or Part 3** → open a question → read the analysis
   and ideas, try answering aloud, then tap **Hiện bài mẫu** and switch between *Tiếng Anh / Tiếng Việt / Song ngữ /
   Từng câu*. Tap **Luyện nói** for the timer and recording (the microphone permission is asked the first time).
3. **Keywords** – tap any highlighted phrase → **Lưu vào từ vựng & flashcard**; review them under
   *Cụm từ đã lưu*.
4. **Writing** – *Luyện tập → Writing* → Task 1 or Task 2 → study the outline and model answer → **Luyện viết** to
   write with a timer; drafts save automatically and can be exported as `.txt` from the ⋮ menu.
5. **Forecast** – *Speaking → Dự đoán & đề gần đây* or *Writing → Xu hướng đề*, filtered by period and part.
6. **Review** – keep your streak with due flashcards and saved phrases; check the statistics screen for progress.

## 🇻🇳 Giới thiệu tiếng Việt

**IELTS Vocabulary Master** là ứng dụng luyện IELTS **hoạt động hoàn toàn ngoại tuyến** dành cho người Việt:

- **Từ vựng:** 10.657 mục từ IELTS có nghĩa tiếng Việt, định nghĩa tiếng Anh, phiên âm, ví dụ; flashcard và lặp lại
  ngắt quãng FSRS; quiz nhiều dạng; tra từ không dấu.
- **Speaking (1.1.0):** 250 câu Part 1, 100 cue card Part 2, 150 câu Part 3 – phân tích đề, ý tưởng, dàn ý, bài mẫu
  song ngữ, từ khóa bấm được để lưu thành flashcard, hẹn giờ luyện nói và ghi âm chỉ lưu trên máy.
- **Writing (1.1.0):** 60 bài Task 1 với biểu đồ vẽ từ dữ liệu và 128 bài Task 2 – dàn ý, bài mẫu, giải thích từng
  câu, trình soạn thảo có hẹn giờ, đếm từ, tự lưu bản nháp và xuất tệp .txt.
- **Dự đoán đề:** có nguồn và ngày kiểm tra, ghi rõ là đề thí sinh báo cáo hay dự đoán của bên thứ ba – **không đảm
  bảo sẽ xuất hiện trong kỳ thi thật**.

**Cài đặt / cập nhật:** tải APK, mở và chọn *Cài đặt*. Khi cập nhật, **không gỡ ứng dụng cũ** – cài đè để giữ tiến
độ. Lần mở đầu tiên sau khi cập nhật, ứng dụng cần khoảng 10–25 giây để nạp bài học. Hướng dẫn chi tiết cho bản ổn
định: [`release/INSTALL_GUIDE_VI.md`](release/INSTALL_GUIDE_VI.md).

**Lưu ý:** bài mẫu do AI hỗ trợ biên soạn để luyện tập, đã qua kiểm tra tự động nhưng **chưa được giáo viên IELTS
duyệt và không phải điểm chấm chính thức**. Phiên bản **1.1.0 đã phát hành chính thức** (bản ổn
định mới nhất): [tải APK](https://github.com/COngtuthien/English-app/releases/download/v1.1.0/IELTS_Vocabulary_Master_v1.1.0.apk) · [ghi chú phát hành](https://github.com/COngtuthien/English-app/releases/tag/v1.1.0). **iOS:** bản 1.1.0 build được và qua test tự động trên máy ảo iPhone (CI), nhưng phần Speaking/Writing
và ghi âm chưa được kiểm tra trên iOS; Android là nền tảng chính của bản này.

## 🛠️ Technology stack

| Area | Technology |
|---|---|
| Framework | Flutter 3.41 · Dart 3.11 · Material 3 |
| State & navigation | flutter_riverpod 2 · go_router |
| Storage | sqflite (SQLite, FTS4) · path_provider |
| Learning | fsrs (FSRS-6 scheduler) |
| Charts | fl_chart |
| Audio | record (local recording) · audioplayers (playback) · flutter_tts (offline device voices) |
| Other | file_picker (backup / export) · flutter_local_notifications + timezone (daily reminder) · crypto (pack checksums) · intl |
| Content pipeline | Python 3 (`tools/content/build_content.py`, `tools/data/build_database.py`) |

## 🗂️ Project structure

```
lib/
├── main.dart, app.dart       # start-up (database copy/attach, lesson import), routes, theme
├── core/                     # theme, shared widgets, Vietnamese text utilities
├── data/
│   ├── db/                   # user.db open/attach/migrations, lesson DB recovery
│   ├── lessons/              # lesson models, content packs → lessons.db, repository
│   ├── repositories/         # vocabulary, learning (FSRS), quiz, achievements, settings
│   └── services/             # TTS, notifications, backup, recording
├── domain/                   # FSRS wrapper, quiz generation, answer checking
└── features/                 # screens: home, learn, quiz, dictionary, speaking, writing, lessons, …
content/                      # lesson sources (.lsn), keyword lexicon (.lex), sources, retired lesson ids
assets/content/packs/         # generated, checksummed lesson packs (bundled)
assets/db/vocab.db            # bundled vocabulary database
tools/content/                # lesson validator, quality audit, pack builder
tools/data/                   # vocabulary dataset build & validation
docs/                         # architecture, content audit, coverage matrix, release readiness, screenshots
test/  integration_test/      # unit, database, widget and end-to-end tests
release/                      # build/test/content reports per version (APKs are not committed)
```

## 🔧 Build from source

```bash
git clone https://github.com/COngtuthien/English-app.git
cd English-app
flutter pub get
flutter run                          # debug build on a device or emulator

python tools/content/build_content.py --check --missing   # validate lesson content
python tools/content/build_content.py                     # rebuild content packs + reports
flutter analyze && flutter test
flutter build apk --release
```

Release signing reads `android/key.properties`, which is git-ignored and never committed. Without it the build is
**debug-signed**: such an APK cannot be installed over a published (release-signed) version – Android rejects the
different signature – so use it only for development. On Windows, `scripts\setup_environment.ps1` and
`scripts\build_release.ps1` automate the setup and the verified release build.

<details>
<summary><b>iOS</b></summary>

The app builds for iOS 14+ (Xcode on macOS, or the unsigned IPA from the
[Build iOS workflow](https://github.com/COngtuthien/English-app/actions/workflows/ios.yml)).

**iOS status for 1.1.0 (2026-12-02):** on pull request #1 the CI **unsigned iOS build** and the **integration test on
an iPhone simulator** both passed (the first attempt was cancelled by GitHub because no macOS runner was available,
the re-run passed). The simulator test covers the vocabulary journey (first launch, flashcards, search, quiz, backup);
the new Speaking & Writing screens and microphone recording have **not been tested on iOS** – neither on a simulator
by hand nor on a real iPhone – and no signed iOS build is distributed. Android is the supported platform for 1.1.0;
iOS is best-effort until it is validated.

</details>

## 🔒 Privacy & permissions

Checked against the source code and the built APK (`aapt2 dump permissions`):

| Permission | Why |
|---|---|
| `RECORD_AUDIO` | Speaking practice recordings – asked only when you start recording; recordings stay in the app's private storage and can be deleted at any time |
| `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` | Optional local daily study reminder |
| **no `INTERNET`** | The Android app cannot go online |

- No account, no ads, no analytics, no crash reporting, no cloud services, no remote downloads.
- All progress is stored in local SQLite databases. Backups are JSON files you save yourself (recordings are not
  included in backups).

## 🚦 Development & release status

| | |
|---|---|
| Latest stable | **v1.1.0** (versionCode 10), released 2026-12-02 – [GitHub Release](https://github.com/COngtuthien/English-app/releases/tag/v1.1.0); tag `v1.1.0` → commit `a05243d` |
| Android testing | Android 16 emulator: fresh install, upgrades from 1.0.5 / 1.1.0 test builds, interrupted first start, offline, dark mode, large fonts, small screen; the published APK was re-downloaded and verified (SHA-256) and installed over v1.0.5 with progress kept |
| iOS | CI build + iPhone-simulator integration test only – not part of the Android release |
| Still open | Testing on physical phones (incl. listening to recordings), Speaking & Writing on iOS, human review of a content sample |

### Release history

| Version | Date | Highlights |
|---|---|---|
| [v1.1.0](https://github.com/COngtuthien/English-app/releases/tag/v1.1.0) | 2026-12-02 | IELTS Speaking (500 lessons) & Academic Writing (188 lessons), recording, writing editor, offline forecast topics |
| [v1.0.5](https://github.com/COngtuthien/English-app/releases/tag/v1.0.5) | 2026-11-19 | iOS support; last vocabulary-only release |
| [v1.0.0 – v1.0.4](https://github.com/COngtuthien/English-app/releases) | 2026-11-19 | Vocabulary app, flashcards (FSRS), quizzes, dictionary, fixes |

Details: [`CHANGELOG.md`](CHANGELOG.md) · [`docs/RELEASE_READINESS.md`](docs/RELEASE_READINESS.md) · [`PROJECT_STATUS.md`](PROJECT_STATUS.md).

## ✅ Testing

```bash
flutter analyze
flutter test                                              # unit + database + widget tests
flutter test integration_test/app_test.dart -d <device>   # end-to-end on a device or emulator
```

Latest run (v1.1.0 release commit `a05243d`): `flutter analyze` – no issues; `flutter test` – **127 passed, 1 skipped** (an FTS4
check that needs the platform SQLite); integration test – **passed** on the Android emulator in airplane mode.
Tests cover the FSRS scheduler, flashcard sessions, repositories against the real bundled databases, lesson-pack
import and validation, upgrade migrations, recovery from a corrupted lesson database, history of removed lessons,
widget flows and layouts at large font sizes. Device results are in `release/1.1.0/candidate-4/TEST_REPORT.md`.
CI on pull request #1: Android build (analyze, tests, release APK, no-INTERNET check) passed; iOS unsigned build and
iPhone-simulator integration test passed; both workflows also passed on `main` at the release commit.
**No physical-device testing (Android or iPhone) has been done for 1.1.0 yet.**

## 🗺️ Roadmap

- Human (IELTS teacher) review of the Speaking & Writing content, starting with a sample.
- More offline content packs (new forecast periods, more Task 2 topics).
- Richer collocation and synonym support in the keyword lexicon.
- Better offline practice tools (e.g. comparing a recording with model-answer keywords).
- iOS validation and distribution of the 1.1.0 features.

## ⚠️ Disclaimer

This is an **independent study app**. It is **not affiliated with, endorsed by or connected to** IELTS, the British
Council, IDP or Cambridge University Press & Assessment. Forecast topics are reports and predictions from third
parties, **not confirmed future exam questions**. Band-style model answers are learning examples, **not official
scores**.

## 📄 License & attribution

- **App source code:** the repository currently has **no LICENSE file**, so no open-source licence is granted; all
  rights are reserved by the repository owner until the owner chooses a licence.
- **Vocabulary database:** CC BY-SA 4.0 – contains material from English and Vietnamese Wiktionary (CC BY-SA 4.0),
  Tatoeba (CC BY 2.0 FR), Octanove, NAWL and NGSL (CC BY-SA 4.0), CEFR-J levels (used with citation) and ipa-dict
  (MIT). Required citations: [`DATASET_SOURCES.md`](DATASET_SOURCES.md); quality report:
  [`release/VOCABULARY_REPORT.md`](release/VOCABULARY_REPORT.md).
- **Font:** [Be Vietnam Pro](https://fonts.google.com/specimen/Be+Vietnam+Pro), SIL Open Font License 1.1.

<div align="center">
<sub>Made with Flutter for Vietnamese IELTS learners.</sub>
</div>
