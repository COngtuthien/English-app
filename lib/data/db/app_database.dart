import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Version of the bundled vocabulary database (assets/db/vocab.db, table meta.content_version).
/// Bump together with CONTENT_VERSION in tools/data/build_database.py.
const int kContentVersion = 1;

/// Schema version of the user (progress) database.
const int kUserSchemaVersion = 2;

/// Opens the two databases used by the app:
///  * the read-only **content** database shipped inside the APK (copied once to app storage), and
///  * the **user** database holding progress, settings and history.
/// The content database is attached to the user connection as schema `c`, so queries can join
/// learning state with vocabulary. Replacing the content file on an app update never touches
/// user progress because entry ids are stable hashes of `headword|pos`.
class AppDatabase {
  final Database db;
  final String contentPath;
  final String userPath;

  final bool hasLessons;
  final String? lessonsPath;

  AppDatabase._(this.db, this.contentPath, this.userPath, {this.lessonsPath}) : hasLessons = lessonsPath != null;

  static Future<AppDatabase> openForApp() async {
    final dir = await getDatabasesPath();
    await Directory(dir).create(recursive: true);
    final userPath = p.join(dir, 'user.db');
    await _releaseStaleConnection(userPath);
    final contentPath = await _ensureContentDb(dir);
    await _snapshotBeforeMigration(userPath);
    return open(contentPath: contentPath, userPath: userPath, lessonsPath: p.join(dir, 'lessons.db'), factory: databaseFactory);
  }

  /// Android can destroy the Flutter engine while keeping the process alive (e.g. Back pressed on the
  /// splash during the first-launch lesson import). sqflite keeps its native connection per process, so
  /// the next engine would get the old connection back – possibly still inside a transaction whose owner
  /// is gone, which makes every later query wait forever (and in release builds sqflite does not roll it
  /// back by default). Re-opening with [rollbackActiveTransactionOnOpen] undoes that unfinished
  /// transaction (an interrupted pack import is simply redone), and closing it drops the stale
  /// connection with its locks and attachments, so this engine starts from a clean connection.
  static Future<void> _releaseStaleConnection(String userPath) async {
    if (!await File(userPath).exists()) return;
    try {
      final d = await databaseFactory.openDatabase(userPath, options: OpenDatabaseOptions(rollbackActiveTransactionOnOpen: true));
      await d.close();
    } catch (_) {
      // Nothing to release; the regular open below reports real problems.
    }
  }

  /// A private read-only connection for quick checks: never shares (or closes) the app's connection.
  static Future<Database> _openProbe(String path) =>
      databaseFactory.openDatabase(path, options: OpenDatabaseOptions(readOnly: true, singleInstance: false));

  /// Copies user.db to `user_backup_v<old>.db` before a schema upgrade, so a failed migration can be
  /// recovered by hand (rollback strategy). Only done once per old version.
  static Future<void> _snapshotBeforeMigration(String userPath) async {
    final f = File(userPath);
    if (!await f.exists()) return;
    Database? d;
    int version;
    try {
      d = await _openProbe(userPath);
      version = await d.getVersion();
    } catch (_) {
      return;
    } finally {
      await d?.close();
    }
    if (version >= kUserSchemaVersion || version < 1) return;
    final snap = File(p.join(p.dirname(userPath), 'user_backup_v$version.db'));
    if (!await snap.exists()) await f.copy(snap.path);
  }

  /// Opens with explicit paths (used by tests with sqflite_common_ffi).
  static Future<AppDatabase> open({
    required String contentPath,
    required String userPath,
    String? lessonsPath,
    required DatabaseFactory factory,
  }) async {
    final db = await factory.openDatabase(
      userPath,
      options: OpenDatabaseOptions(
        version: kUserSchemaVersion,
        // see _releaseStaleConnection: never continue inside a transaction left behind by a dead engine
        rollbackActiveTransactionOnOpen: true,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          final batch = db.batch();
          for (final stmt in [...userSchemaV1, ...userSchemaV2]) {
            batch.execute(stmt);
          }
          await batch.commit(noResult: true);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          for (var v = oldVersion + 1; v <= newVersion; v++) {
            for (final stmt in userMigrations[v] ?? const <String>[]) {
              await db.execute(stmt);
            }
          }
        },
      ),
    );
    // sqflite returns the same connection if the user DB is opened again (e.g. when Android re-creates
    // the activity in a living process), so only attach the content DB once.
    final names = (await db.rawQuery('PRAGMA database_list')).map((r) => r['name']).toSet();
    if (!names.contains('c')) {
      await db.execute('ATTACH DATABASE ? AS c', [contentPath]);
    }
    // Lesson content (Speaking & Writing) – a separate, rebuildable database (see LessonStore).
    if (lessonsPath != null && !names.contains('l')) {
      if (!await _attachLessons(db, lessonsPath)) {
        // lessons.db only holds bundled/imported content (user progress lives in user.db), so an unreadable
        // file is replaced by an empty one and ContentSync re-imports the packs. Never blocks start-up.
        await deleteLessonFiles(lessonsPath);
        await db.execute('ATTACH DATABASE ? AS l', [lessonsPath]);
      }
    }
    return AppDatabase._(db, contentPath, userPath, lessonsPath: lessonsPath);
  }

  /// Attaches lessons.db as `l` and checks that it can be read. Returns false (and leaves nothing attached)
  /// when the file is not a usable SQLite database.
  static Future<bool> _attachLessons(Database db, String lessonsPath) async {
    try {
      await db.execute('ATTACH DATABASE ? AS l', [lessonsPath]);
    } catch (_) {
      return false;
    }
    try {
      await db.rawQuery('SELECT COUNT(*) FROM l.sqlite_master');
      return true;
    } catch (_) {
      try {
        await db.execute('DETACH DATABASE l');
      } catch (_) {}
      return false;
    }
  }

  /// Replaces lessons.db with an empty file (content only; user progress is in user.db). Callers re-import packs.
  Future<void> resetLessons() async {
    final path = lessonsPath;
    if (path == null) return;
    await db.execute('DETACH DATABASE l');
    await deleteLessonFiles(path);
    await db.execute('ATTACH DATABASE ? AS l', [path]);
  }

  /// Deletes lessons.db and its journal files (rebuildable content only).
  static Future<void> deleteLessonFiles(String lessonsPath) async {
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      final f = File('$lessonsPath$suffix');
      if (await f.exists()) await f.delete();
    }
  }

  Future<void> close() => db.close();

  static Future<String> _ensureContentDb(String dir) async {
    final target = p.join(dir, 'vocab_v$kContentVersion.db');
    final file = File(target);
    if (await file.exists() && await file.length() > 0 && await _contentVersionOk(target)) {
      return target;
    }
    final data = await rootBundle.load('assets/db/vocab.db');
    final tmp = File('$target.tmp');
    await tmp.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
    if (await file.exists()) await file.delete();
    await tmp.rename(target);
    // remove previous content versions
    for (final f in Directory(dir).listSync()) {
      final name = p.basename(f.path);
      if (f is File && name.startsWith('vocab_v') && name != p.basename(target)) {
        try {
          f.deleteSync();
        } catch (_) {}
      }
    }
    return target;
  }

  static Future<bool> _contentVersionOk(String path) async {
    Database? d;
    try {
      d = await _openProbe(path);
      final r = await d.rawQuery("SELECT value FROM meta WHERE key='content_version'");
      return r.isNotEmpty && int.tryParse(r.first['value'] as String) == kContentVersion;
    } catch (_) {
      return false;
    } finally {
      await d?.close();
    }
  }
}

/// User database schema (version 1).
const List<String> userSchemaV1 = [
  '''CREATE TABLE learning_cards(
       entry_id INTEGER PRIMARY KEY,
       state INTEGER NOT NULL,
       step INTEGER,
       stability REAL,
       difficulty REAL,
       due INTEGER NOT NULL,
       last_review INTEGER,
       reps INTEGER NOT NULL DEFAULT 0,
       lapses INTEGER NOT NULL DEFAULT 0,
       last_rating INTEGER,
       created_at INTEGER NOT NULL)''',
  'CREATE INDEX idx_cards_due ON learning_cards(due)',
  '''CREATE TABLE review_history(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       entry_id INTEGER NOT NULL,
       rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 4),
       mode TEXT NOT NULL,
       reviewed_at INTEGER NOT NULL,
       local_day TEXT NOT NULL,
       duration_ms INTEGER,
       state_before INTEGER,
       interval_days REAL,
       is_new INTEGER NOT NULL DEFAULT 0)''',
  'CREATE INDEX idx_review_day ON review_history(local_day)',
  'CREATE INDEX idx_review_entry ON review_history(entry_id)',
  '''CREATE TABLE quiz_sessions(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       quiz_type TEXT NOT NULL,
       topic_code TEXT,
       started_at INTEGER NOT NULL,
       finished_at INTEGER,
       total INTEGER NOT NULL DEFAULT 0,
       correct INTEGER NOT NULL DEFAULT 0,
       local_day TEXT NOT NULL)''',
  'CREATE INDEX idx_quiz_day ON quiz_sessions(local_day)',
  '''CREATE TABLE quiz_answers(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       session_id INTEGER NOT NULL REFERENCES quiz_sessions(id) ON DELETE CASCADE,
       entry_id INTEGER,
       question_type TEXT NOT NULL,
       prompt TEXT NOT NULL,
       user_answer TEXT,
       correct_answer TEXT NOT NULL,
       is_correct INTEGER NOT NULL,
       answered_at INTEGER NOT NULL)''',
  'CREATE INDEX idx_answers_entry ON quiz_answers(entry_id)',
  'CREATE TABLE favorites(entry_id INTEGER PRIMARY KEY, created_at INTEGER NOT NULL)',
  'CREATE TABLE study_queue(entry_id INTEGER PRIMARY KEY, added_at INTEGER NOT NULL)',
  'CREATE TABLE achievements(code TEXT PRIMARY KEY, unlocked_at INTEGER NOT NULL)',
  'CREATE TABLE user_settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  '''CREATE TABLE study_activity(
       local_day TEXT PRIMARY KEY,
       new_words INTEGER NOT NULL DEFAULT 0,
       reviews INTEGER NOT NULL DEFAULT 0,
       correct INTEGER NOT NULL DEFAULT 0,
       answers INTEGER NOT NULL DEFAULT 0,
       study_ms INTEGER NOT NULL DEFAULT 0)''',
];

/// Version 2 (app 1.1.0): Speaking & Writing learning progress. Lesson ids are stable string ids
/// from the lesson content packs; the content itself lives in lessons.db (schema `l`).
const List<String> userSchemaV2 = [
  '''CREATE TABLE IF NOT EXISTS lesson_progress(
       lesson_id TEXT PRIMARY KEY,
       status INTEGER NOT NULL DEFAULT 1 CHECK(status IN (1,2)),
       open_count INTEGER NOT NULL DEFAULT 0,
       first_opened INTEGER,
       last_opened INTEGER,
       completed_at INTEGER)''',
  'CREATE TABLE IF NOT EXISTS lesson_bookmarks(lesson_id TEXT PRIMARY KEY, created_at INTEGER NOT NULL)',
  '''CREATE TABLE IF NOT EXISTS saved_phrases(
       phrase_key TEXT PRIMARY KEY,
       phrase TEXT NOT NULL,
       meaning_vi TEXT,
       lesson_id TEXT,
       area TEXT NOT NULL CHECK(area IN ('speaking','writing')),
       entry_id INTEGER,
       created_at INTEGER NOT NULL)''',
  '''CREATE TABLE IF NOT EXISTS phrase_cards(
       phrase_key TEXT PRIMARY KEY REFERENCES saved_phrases(phrase_key) ON DELETE CASCADE,
       state INTEGER NOT NULL,
       step INTEGER,
       stability REAL,
       difficulty REAL,
       due INTEGER NOT NULL,
       last_review INTEGER,
       reps INTEGER NOT NULL DEFAULT 0,
       lapses INTEGER NOT NULL DEFAULT 0,
       last_rating INTEGER,
       created_at INTEGER NOT NULL)''',
  'CREATE INDEX IF NOT EXISTS idx_phrase_due ON phrase_cards(due)',
  '''CREATE TABLE IF NOT EXISTS phrase_reviews(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       phrase_key TEXT NOT NULL,
       rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 4),
       reviewed_at INTEGER NOT NULL,
       local_day TEXT NOT NULL)''',
  '''CREATE TABLE IF NOT EXISTS speaking_sessions(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       lesson_id TEXT NOT NULL,
       part INTEGER NOT NULL,
       started_at INTEGER NOT NULL,
       prep_seconds INTEGER NOT NULL DEFAULT 0,
       speak_seconds INTEGER NOT NULL DEFAULT 0,
       checklist TEXT,
       note TEXT,
       recording_id INTEGER,
       local_day TEXT NOT NULL)''',
  'CREATE INDEX IF NOT EXISTS idx_speaking_sessions_lesson ON speaking_sessions(lesson_id)',
  '''CREATE TABLE IF NOT EXISTS speaking_recordings(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       lesson_id TEXT NOT NULL,
       file_name TEXT NOT NULL,
       duration_ms INTEGER NOT NULL DEFAULT 0,
       created_at INTEGER NOT NULL)''',
  '''CREATE TABLE IF NOT EXISTS writing_drafts(
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       lesson_id TEXT,
       task INTEGER NOT NULL CHECK(task IN (1,2)),
       prompt TEXT NOT NULL DEFAULT '',
       body TEXT NOT NULL DEFAULT '',
       word_count INTEGER NOT NULL DEFAULT 0,
       elapsed_seconds INTEGER NOT NULL DEFAULT 0,
       status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','submitted')),
       checklist TEXT,
       created_at INTEGER NOT NULL,
       updated_at INTEGER NOT NULL)''',
  'CREATE INDEX IF NOT EXISTS idx_drafts_lesson ON writing_drafts(lesson_id)',
];

/// Schema migrations: version -> statements (applied in order on upgrade).
const Map<int, List<String>> userMigrations = {2: userSchemaV2};

/// Tables included in backups, in restore order.
const List<String> backupTables = [
  'learning_cards',
  'review_history',
  'quiz_sessions',
  'quiz_answers',
  'favorites',
  'study_queue',
  'achievements',
  'user_settings',
  'study_activity',
  // v2 – Speaking & Writing (recording audio files are not part of backups)
  'lesson_progress',
  'lesson_bookmarks',
  'saved_phrases',
  'phrase_cards',
  'phrase_reviews',
  'speaking_sessions',
  'writing_drafts',
];
