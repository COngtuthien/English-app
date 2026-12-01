import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import 'lesson_models.dart';

/// Schema version of the lesson content database (`lessons.db`, attached as schema `l`).
/// The lesson DB only holds re-importable content, so a schema change simply rebuilds it from the
/// bundled packs plus the user's imported pack files. User progress lives in user.db and is keyed by
/// stable lesson ids, so it survives every rebuild.
const int kLessonSchemaVersion = 1;

const String kPackFormat = 'ielts-lesson-pack';
const int kPackSchema = 1;

const List<String> lessonSchema = [
  'CREATE TABLE IF NOT EXISTS l.meta(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  '''CREATE TABLE IF NOT EXISTS l.packs(
       id TEXT PRIMARY KEY,
       version INTEGER NOT NULL,
       title_vi TEXT NOT NULL,
       title_en TEXT,
       published TEXT,
       origin TEXT NOT NULL,
       lessons INTEGER NOT NULL DEFAULT 0,
       duplicates INTEGER NOT NULL DEFAULT 0,
       checksum TEXT,
       imported_at INTEGER NOT NULL)''',
  'CREATE TABLE IF NOT EXISTS l.topics(code TEXT PRIMARY KEY, en TEXT NOT NULL, vi TEXT NOT NULL, area TEXT NOT NULL, icon TEXT)',
  '''CREATE TABLE IF NOT EXISTS l.sources(
       id TEXT PRIMARY KEY, name TEXT NOT NULL, url TEXT, cls TEXT NOT NULL,
       published TEXT, verified TEXT, rights TEXT, note TEXT)''',
  '''CREATE TABLE IF NOT EXISTS l.periods(
       code TEXT PRIMARY KEY, en TEXT NOT NULL, vi TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, status TEXT)''',
  '''CREATE TABLE IF NOT EXISTS l.lessons(
       id TEXT PRIMARY KEY,
       pack_id TEXT NOT NULL REFERENCES packs(id) ON DELETE CASCADE,
       kind TEXT NOT NULL,
       topic TEXT NOT NULL,
       title TEXT,
       question TEXT NOT NULL,
       question_vi TEXT NOT NULL,
       qtype TEXT,
       sources TEXT NOT NULL,
       source_class TEXT NOT NULL,
       periods TEXT NOT NULL DEFAULT '',
       fc_title TEXT,
       fingerprint TEXT NOT NULL UNIQUE,
       sort INTEGER NOT NULL,
       search TEXT NOT NULL,
       data TEXT NOT NULL)''',
  'CREATE INDEX IF NOT EXISTS l.idx_lessons_kind ON lessons(kind, topic)',
  'CREATE INDEX IF NOT EXISTS l.idx_lessons_pack ON lessons(pack_id)',
  '''CREATE TABLE IF NOT EXISTS l.keywords(
       key TEXT PRIMARY KEY, phrase TEXT NOT NULL, type TEXT NOT NULL, entry_id INTEGER, data TEXT NOT NULL)''',
  '''CREATE TABLE IF NOT EXISTS l.lesson_keywords(
       lesson_id TEXT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
       key TEXT NOT NULL,
       PRIMARY KEY(lesson_id, key))''',
  'CREATE INDEX IF NOT EXISTS l.idx_lk_key ON lesson_keywords(key)',
  // Lessons that shipped in an earlier build and were later removed. User data (progress, recordings, drafts)
  // refers to lessons by id, so history keeps the original question instead of a dead link. Created with
  // IF NOT EXISTS, so existing installs get the table without a lessons.db rebuild.
  '''CREATE TABLE IF NOT EXISTS l.retired_lessons(
       id TEXT PRIMARY KEY,
       pack_id TEXT NOT NULL REFERENCES packs(id) ON DELETE CASCADE,
       kind TEXT NOT NULL,
       title TEXT,
       question TEXT NOT NULL,
       question_vi TEXT,
       retired_in TEXT)''',
];

const List<String> _lessonTables = [
  'retired_lessons',
  'lesson_keywords',
  'keywords',
  'lessons',
  'periods',
  'sources',
  'topics',
  'packs',
  'meta',
];

class PackException implements Exception {
  final String messageVi;
  PackException(this.messageVi);
  @override
  String toString() => messageVi;
}

class ImportResult {
  final String packId;
  final int version;
  final int added;
  final int duplicates;
  final int keywords;
  final bool skipped; // same or newer version already installed
  const ImportResult(this.packId, this.version, this.added, this.duplicates, this.keywords, {this.skipped = false});
}

/// Owns the lesson content tables (schema `l`) and imports content packs.
class LessonStore {
  final Database db;
  LessonStore(this.db);

  /// Creates the tables, or rebuilds them when the lesson schema version changed.
  /// Returns true when the store is empty / was rebuilt (callers must re-import packs).
  Future<bool> ensureSchema() async {
    final exists = (await db.rawQuery("SELECT 1 FROM l.sqlite_master WHERE type='table' AND name='meta'")).isNotEmpty;
    var rebuilt = !exists;
    if (exists) {
      final r = await db.rawQuery("SELECT value FROM l.meta WHERE key='schema'");
      final v = r.isEmpty ? 0 : int.tryParse(r.first['value'] as String) ?? 0;
      if (v != kLessonSchemaVersion) {
        await db.transaction((txn) async {
          for (final t in _lessonTables) {
            await txn.execute('DROP TABLE IF EXISTS l.$t');
          }
        });
        rebuilt = true;
      }
    }
    await db.transaction((txn) async {
      for (final s in lessonSchema) {
        await txn.execute(s);
      }
      await txn.rawInsert("INSERT OR REPLACE INTO l.meta(key,value) VALUES('schema',?)", ['$kLessonSchemaVersion']);
    });
    return rebuilt;
  }

  Future<Map<String, int>> installedVersions() async {
    final rows = await db.rawQuery('SELECT id, version FROM l.packs');
    return {for (final r in rows) r['id'] as String: r['version'] as int};
  }

  static String fingerprint(String kind, String question) =>
      sha1.convert(utf8.encode('${kind[0]}|${normKey(question)}')).toString().substring(0, 16);

  /// Validates a decoded pack without touching the database. Throws [PackException].
  static void validatePack(Map<String, dynamic> pack, {Set<String> knownTopics = const {}, Set<String> knownKeywords = const {}}) {
    if (pack['format'] != kPackFormat) throw PackException('Tệp không phải gói bài học của IELTS Vocabulary Master.');
    final schema = pack['schema'];
    if (schema is! int || schema < 1) throw PackException('Gói bài học thiếu phiên bản định dạng.');
    if (schema > kPackSchema) throw PackException('Gói bài học dùng định dạng mới hơn ứng dụng. Hãy cập nhật ứng dụng.');
    if (pack['id'] is! String || (pack['id'] as String).isEmpty) throw PackException('Gói bài học thiếu mã (id).');
    if (pack['version'] is! int) throw PackException('Gói bài học thiếu số phiên bản.');
    if (pack['title_vi'] is! String) throw PackException('Gói bài học thiếu tiêu đề.');
    final checksum = pack['checksum'];
    if (checksum != null) {
      final copy = Map<String, dynamic>.of(pack)..remove('checksum');
      final actual = sha256.convert(utf8.encode(jsonEncode(copy))).toString();
      if (actual != checksum) throw PackException('Gói bài học bị hỏng hoặc đã bị chỉnh sửa (sai mã kiểm tra).');
    }
    final lessons = pack['lessons'];
    if (lessons is! List) throw PackException('Gói bài học không có danh sách bài.');
    final topics = {...knownTopics, for (final t in (pack['topics'] as List? ?? const [])) (t as Map)['code'] as String};
    final keywords = {...knownKeywords, for (final k in (pack['lexicon'] as List? ?? const [])) (k as Map)['key'] as String};
    for (final k in (pack['lexicon'] as List? ?? const [])) {
      final m = k as Map;
      for (final f in ['key', 'phrase', 'vi', 'en']) {
        if (m[f] is! String || (m[f] as String).isEmpty) throw PackException('Từ khóa trong gói thiếu trường "$f".');
      }
    }
    final ids = <String>{};
    for (final raw in lessons) {
      if (raw is! Map<String, dynamic>) throw PackException('Dữ liệu bài học không hợp lệ.');
      final id = raw['id'];
      if (id is! String || id.isEmpty) throw PackException('Có bài học thiếu mã.');
      if (!ids.add(id)) throw PackException('Mã bài học bị trùng trong gói: $id');
      final kind = raw['kind'];
      if (kind is! String || !LessonKind.values.any((k) => k.code == kind)) throw PackException('Bài $id có loại không hợp lệ.');
      for (final f in ['topic', 'q', 'vi']) {
        if (raw[f] is! String || (raw[f] as String).trim().isEmpty) throw PackException('Bài $id thiếu trường "$f".');
      }
      if (!topics.contains(raw['topic'])) throw PackException('Bài $id dùng chủ đề không xác định: ${raw['topic']}');
      final paras = raw['paras'];
      if (paras is! List || paras.isEmpty) throw PackException('Bài $id không có bài mẫu.');
      for (final p in paras) {
        if (p is! List || p.isEmpty) throw PackException('Bài $id có đoạn văn rỗng.');
        for (final s in p) {
          if (s is! Map || s['en'] is! String || s['vi'] is! String || (s['vi'] as String).trim().isEmpty) {
            throw PackException('Bài $id có câu thiếu bản dịch tiếng Việt.');
          }
          for (final m in Sentence.markRe.allMatches(s['en'] as String)) {
            final key = normKey(m.group(2) ?? m.group(1)!);
            if (!keywords.contains(key)) throw PackException('Bài $id dùng từ khóa chưa có giải thích: $key');
          }
        }
      }
    }
    final retired = pack['retired'];
    if (retired != null) {
      if (retired is! List) throw PackException('Danh sách bài đã gỡ trong gói không hợp lệ.');
      for (final r in retired) {
        if (r is! Map || r['id'] is! String || r['q'] is! String || r['kind'] is! String) {
          throw PackException('Danh sách bài đã gỡ trong gói không hợp lệ.');
        }
      }
    }
  }

  /// Imports a pack atomically. Lessons whose question duplicates a lesson from another pack are skipped.
  /// A pack whose installed version is the same or newer is skipped unless [force].
  Future<ImportResult> importPack(Map<String, dynamic> pack, {required String origin, bool force = false}) async {
    final knownTopics = (await db.rawQuery('SELECT code FROM l.topics')).map((r) => r['code'] as String).toSet();
    final knownKw = (await db.rawQuery('SELECT key FROM l.keywords')).map((r) => r['key'] as String).toSet();
    validatePack(pack, knownTopics: knownTopics, knownKeywords: knownKw);
    final id = pack['id'] as String;
    final version = pack['version'] as int;
    final installed = await installedVersions();
    if (!force && installed[id] != null && installed[id]! >= version) {
      return ImportResult(id, version, 0, 0, 0, skipped: true);
    }
    var added = 0, dups = 0, kws = 0;
    await db.transaction((txn) async {
      await txn.delete('l.packs', where: 'id=?', whereArgs: [id]); // cascades to lessons + lesson_keywords
      await txn.insert('l.packs', {
        'id': id,
        'version': version,
        'title_vi': pack['title_vi'],
        'title_en': pack['title_en'],
        'published': pack['published'],
        'origin': origin,
        'checksum': pack['checksum'],
        'imported_at': DateTime.now().millisecondsSinceEpoch,
      });
      for (final t in (pack['topics'] as List? ?? const [])) {
        final m = t as Map;
        await txn.insert('l.topics', {
          'code': m['code'],
          'en': m['en'],
          'vi': m['vi'],
          'area': m['area'] ?? 'both',
          'icon': m['icon'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final s in (pack['sources'] as List? ?? const [])) {
        final m = s as Map;
        await txn.insert('l.sources', {
          'id': m['id'],
          'name': m['name'],
          'url': m['url'],
          'cls': m['cls'],
          'published': m['published'],
          'verified': m['verified'],
          'rights': m['rights'],
          'note': m['note'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final p in (pack['periods'] as List? ?? const [])) {
        final m = p as Map;
        await txn.insert('l.periods', {
          'code': m['code'],
          'en': m['en'],
          'vi': m['vi'],
          'start_date': m['start'],
          'end_date': m['end'],
          'status': m['status'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      final kwBatch = txn.batch();
      for (final k in (pack['lexicon'] as List? ?? const [])) {
        final m = k as Map<String, dynamic>;
        kwBatch.insert('l.keywords', {
          'key': m['key'],
          'phrase': m['phrase'],
          'type': m['type'] ?? 'phrase',
          'entry_id': m['entry_id'],
          'data': jsonEncode(m),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        kws++;
      }
      await kwBatch.commit(noResult: true);
      final classes = {for (final r in await txn.rawQuery('SELECT id, cls FROM l.sources')) r['id'] as String: r['cls'] as String};
      final existingFp = {
        for (final r in await txn.rawQuery('SELECT fingerprint, id FROM l.lessons')) r['fingerprint'] as String: r['id'] as String,
      };
      final existingIds = existingFp.values.toSet();
      // One batch for all lessons and their keyword links: thousands of rows, so per-row platform calls
      // made the first launch after an update noticeably slow.
      final lessonBatch = txn.batch();
      var sort = 0;
      for (final raw in pack['lessons'] as List) {
        final m = raw as Map<String, dynamic>;
        final lid = m['id'] as String;
        final kind = m['kind'] as String;
        final q = m['q'] as String;
        final fp = fingerprint(kind, q);
        if (existingFp.containsKey(fp) || existingIds.contains(lid)) {
          dups++;
          continue;
        }
        existingFp[fp] = lid;
        existingIds.add(lid);
        final src = ((m['src'] as List?) ?? const ['orig']).cast<String>();
        final periods = ((m['period'] as List?) ?? const []).cast<String>();
        final cls = _strongestClass(src.map((s) => classes[s] ?? 'original'));
        lessonBatch.insert('l.lessons', {
          'id': lid,
          'pack_id': id,
          'kind': kind,
          'topic': m['topic'],
          'title': m['title'],
          'question': q,
          'question_vi': m['vi'],
          'qtype': m['qtype'],
          'sources': src.join(','),
          'source_class': cls,
          'periods': periods.isEmpty ? '' : ',${periods.join(',')},',
          'fc_title': m['fc_title'],
          'fingerprint': fp,
          'sort': sort++,
          'search': [q, m['vi'], m['title'] ?? '', m['title_vi'] ?? '', m['fc_title'] ?? ''].join(' ').toLowerCase(),
          'data': jsonEncode(m),
        });
        final keys = <String>{};
        for (final p in m['paras'] as List) {
          for (final s in p as List) {
            for (final mk in Sentence.markRe.allMatches((s as Map)['en'] as String)) {
              keys.add(normKey(mk.group(2) ?? mk.group(1)!));
            }
          }
        }
        for (final k in keys) {
          lessonBatch.insert('l.lesson_keywords', {'lesson_id': lid, 'key': k}, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        added++;
      }
      for (final raw in (pack['retired'] as List? ?? const [])) {
        final r = raw as Map;
        lessonBatch.insert('l.retired_lessons', {
          'id': r['id'],
          'pack_id': id,
          'kind': r['kind'],
          'title': r['title'],
          'question': r['q'],
          'question_vi': r['vi'],
          'retired_in': r['retired_in'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await lessonBatch.commit(noResult: true);
      await txn.update('l.packs', {'lessons': added, 'duplicates': dups}, where: 'id=?', whereArgs: [id]);
    });
    return ImportResult(id, version, added, dups, kws);
  }

  Future<void> removePack(String id) async {
    await db.delete('l.packs', where: 'id=?', whereArgs: [id]);
  }

  static String _strongestClass(Iterable<String> classes) {
    const order = ['reported', 'prediction', 'official', 'original'];
    final set = classes.toSet();
    for (final c in order) {
      if (set.contains(c)) return c;
    }
    return 'original';
  }
}
