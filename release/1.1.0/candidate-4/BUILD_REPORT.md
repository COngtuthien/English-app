# Build report – IELTS Vocabulary Master 1.1.0 RC4 (testing candidate 4)

_Built 2026-12-01 on branch `feature/advanced-speaking-writing` (local only). Not merged, not tagged, not pushed,
not published as a GitHub Release. Source: commit `96e8176` – the APK was built from that exact working tree; the
bundled manifest, the three content packs and `vocab.db` inside the APK were compared byte-for-byte with the
committed files (identical)._

| Item | Value |
|---|---|
| File | `IELTS_Vocabulary_Master_1.1.0_RC4.apk` (universal: arm64-v8a, armeabi-v7a, x86_64) |
| Size | 86,392,873 bytes (82.4 MB) |
| SHA-256 | `5cf4fecbf4823b1c810fb757e7c97b842d623feea6f1828c0026a18a73343100` (also in `SHA256.txt`) |
| Package | `com.ieltsvocabulary.master` (unchanged) |
| versionName / versionCode | **1.1.0 / 10** (1.0.5 = 6, 1.1.0 testing = 7, RC2 = 8, RC3 = 9) |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 |
| Toolchain | Flutter 3.41.4, Dart 3.11, Temurin JDK 21, Android build-tools 37.0.0-rc2 |
| Command | `flutter build apk --release` |

## Signature (`apksigner verify --verbose --print-certs`)

* Verified using v2 scheme: **true**; 1 signer.
* Certificate SHA-256 `e7f0e58a4854d365fecf97fff7d82bfaee4739a0b8d6a6ac466e440ebccdc2b2` – identical to
  1.0.0–1.0.5, the 1.1.0 testing build, RC2 and RC3 (update installs confirmed with `adb install -r`).
* The signing key was not changed, copied into the repository or uploaded.

## Permissions (`aapt2 dump badging` / `dump permissions`)

`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `RECORD_AUDIO`, AndroidX
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. **No `INTERNET`.** Same set as RC2/RC3.

## Bundled content

| Asset | Bytes |
|---|---:|
| `assets/db/vocab.db` (unchanged since 1.0.x) | 33,046,528 |
| `assets/content/manifest.json` | 715 |
| `assets/content/packs/speaking-core.json` (v10, 462 lessons, retired-lesson registry) | 2,081,072 |
| `assets/content/packs/writing-core.json` (v8, 174 lessons) | 1,875,414 |
| `assets/content/packs/forecast-2026-q4.json` (v8, 52 lessons) | 450,580 |

688 lessons. ZIP integrity: 173 entries, all read completely, 0 errors. Every pack version is higher than in RC3
(8/7/7), so an upgrade re-imports all three.

## Changes since RC3 (`a353de3` → `96e8176`)

**Code**
1. **History of lessons removed in a content update** (RC3 known issue): recordings and practice sessions of
   `p1-clothes-comfort-01` showed the raw id, and the practice screen was blank, so those recordings could not be
   played or deleted. Now: packs carry a `retired` registry (`content/retired.json` → `l.retired_lessons`, created
   with `IF NOT EXISTS`, no lessons.db rebuild, no user.db migration); history and recordings show the original
   question (or *"Câu hỏi cũ (không còn trong thư viện)"*); Speaking history lists every recording with play/delete;
   the practice route of a removed lesson shows the question, practice count and recordings. Nothing is reassigned.
2. **Start-up can no longer be blocked by lesson content**: an unreadable lessons.db is replaced and re-imported;
   a bundled pack that fails validation is skipped (others load, retried next launch); if the sync still fails,
   lessons.db is rebuilt once and the app starts anyway. user.db is never touched. RC2's stale-transaction fix
   (`_releaseStaleConnection`, `rollbackActiveTransactionOnOpen`) is unchanged.
3. **Large font sizes**: hub tiles and the home goal row clipped/overflowed at ≥ 1.3× system font; tiles now grow with
   the text scale and long labels ellipsize.

**Content / tooling** – see `CONTENT_REPORT.md`: Task 2 +8 (water, energy, social media), QA rewrites, 147 more
collocations; build guards so a shipped lesson id or keyword can never disappear silently.

**Tests** – 127 host tests (RC3: 116): retired-lesson history, migration-free table creation, malformed retired list,
corrupted lessons.db recovery, broken pack isolation, no duplicate phrase cards, hub layouts at text scale 1.3/2.0.

## Builds in this round

1. `interim/IELTS_Vocabulary_Master_1.1.0_RC4_build1.apk` – SHA-256 `5d6c88ec…f4d9`, commit `7c840f7`. Built before
   the large-font fix was found during device testing; kept (not deleted) for traceability, **not** the candidate.
2. **Final RC4** (above) – commit `96e8176`; differs from build 1 only by the UI layout fix.

Older APKs (RC3 `247ffe62…c494`, RC2 `8e8200ac…e609`, the testing build and all 1.0.x files) were re-hashed after
the build: unchanged.
