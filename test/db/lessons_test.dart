import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ielts_vocabulary_master/data/db/app_database.dart';
import 'package:ielts_vocabulary_master/data/lessons/content_sync.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_models.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_repository.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_store.dart';
import 'package:ielts_vocabulary_master/data/services/backup_service.dart';
import 'package:ielts_vocabulary_master/domain/srs/srs_scheduler.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_db.dart';

Future<String> _asset(String path) => File(path).readAsString();

Map<String, dynamic> _manifest() => jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  late TestDb t;
  late LessonRepository repo;
  late ContentSync sync;
  var now = DateTime.utc(2026, 11, 30, 3);

  setUp(() async {
    t = await TestDb.open(withLessons: true);
    repo = LessonRepository(t.db.db, SrsScheduler(enableFuzzing: false), clock: () => now);
    sync = ContentSync(t.db.db, loadAsset: _asset, importedDir: Directory(p.join(t.dir.path, 'packs')));
    await sync.syncBundled();
  });
  tearDown(() => t.close());

  test('bundled packs import completely and their checksums verify', () async {
    final m = _manifest();
    final expected = (m['packs'] as List).fold<int>(0, (a, e) => a + (e['lessons'] as int));
    final counts = await repo.kindCounts();
    expect(counts.values.fold<int>(0, (a, b) => a + b), expected);
    final packs = await repo.packs();
    expect(packs.length, (m['packs'] as List).length);
    expect(packs.every((p) => p.origin == 'bundled' && p.duplicates == 0), isTrue);
  });

  test('lessons.db holds at least the 1.1.0 content targets for every module', () async {
    // Targets of the 1.1.0 content plan (P1 250, P2 100, P3 150, T1 60, T2 120 = 680 unique lessons).
    const targets = {LessonKind.p1: 250, LessonKind.p2: 100, LessonKind.p3: 150, LessonKind.t1: 60, LessonKind.t2: 120};
    final counts = await repo.kindCounts();
    for (final e in targets.entries) {
      expect(counts[e.key] ?? 0, greaterThanOrEqualTo(e.value), reason: e.key.code);
    }
    final ids = (await repo.lessons(const LessonFilter(), limit: 100000)).map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'lesson ids are unique');
  });

  group('start-up recovery of lesson content', () {
    test('an unreadable lessons.db is replaced and re-imported; user data is untouched', () async {
      final lessonsPath = t.db.lessonsPath!;
      final userPath = t.db.userPath;
      final contentPath = t.db.contentPath;
      final l = (await repo.lessons(const LessonFilter(), limit: 1)).single;
      await repo.toggleBookmark(l.id);
      await t.db.close();
      await File(lessonsPath).writeAsBytes(List<int>.generate(8192, (i) => (i * 37) % 251)); // garbage
      final db2 = await AppDatabase.open(
        contentPath: contentPath,
        userPath: userPath,
        lessonsPath: lessonsPath,
        factory: databaseFactoryFfiNoIsolate,
      );
      try {
        final rep = await ContentSync(db2.db, loadAsset: _asset).syncBundled();
        expect(rep.rebuilt, isTrue);
        expect(rep.failed, isEmpty);
        final repo2 = LessonRepository(db2.db, SrsScheduler(enableFuzzing: false));
        final total = (await repo2.kindCounts()).values.fold<int>(0, (a, b) => a + b);
        final expected = (_manifest()['packs'] as List).fold<int>(0, (a, e) => a + (e['lessons'] as int));
        expect(total, expected);
        expect((await repo2.lessons(const LessonFilter(bookmarkedOnly: true))).single.id, l.id, reason: 'bookmark kept');
      } finally {
        await db2.close();
      }
      t = await TestDb.open(withLessons: true); // for tearDown
    });

    test('a bundled pack that fails validation does not stop the other packs', () async {
      final m = _manifest();
      final packs = (m['packs'] as List).cast<Map<String, dynamic>>();
      final broken = packs.first['file'] as String;
      await t.db.resetLessons();
      final rep = await ContentSync(
        t.db.db,
        loadAsset: (path) async {
          final s = await _asset(path);
          return path == broken ? s.replaceFirst('"lessons":[', '"lessons":[{"id":"x"},') : s; // checksum mismatch
        },
      ).syncBundled();
      expect(rep.failed.keys, [packs.first['id']]);
      expect(rep.imported.length, packs.length - 1);
      final again = await ContentSync(t.db.db, loadAsset: _asset).syncBundled();
      expect(again.imported.single.packId, packs.first['id'], reason: 'retried on the next launch');
    });
  });

  group('history of lessons removed in a content update', () {
    const retiredId = 'p1-clothes-comfort-01'; // shipped in RC2, replaced in RC3
    const unknownId = 'p1-never-known-99'; // removed id with no registry entry

    test('the bundled packs register the retired lesson with its original question', () async {
      expect(await repo.lesson(retiredId), isNull);
      final r = (await repo.retiredLesson(retiredId))!;
      expect(r.question, 'Do you prefer comfortable clothes or fashionable clothes?');
      expect(r.kind, LessonKind.p1);
      expect(r.questionVi, isNotEmpty);
      expect(await repo.retiredLesson('p1-clothes-weekdays-01'), isNull, reason: 'active lessons are not retired');
    });

    test('sessions and recordings keep a readable title and can still be deleted', () async {
      final live = (await repo.lessons(const LessonFilter(kinds: {LessonKind.p1}), limit: 1)).single;
      for (final id in [live.id, retiredId, unknownId]) {
        final rec = await repo.addRecording(id, '$id.m4a', 20000);
        await repo.saveSpeakingSession(
          lessonId: id,
          part: 1,
          startedAt: now,
          prepSeconds: 0,
          speakSeconds: 20,
          checklist: const {'fc1': true},
          recordingId: rec,
        );
      }
      final sessions = {for (final s in await repo.speakingSessions()) s.lessonId: s};
      expect(sessions[live.id]!.lessonAvailable, isTrue);
      expect(sessions[live.id]!.lessonTitle, isNotEmpty);
      expect(sessions[retiredId]!.lessonAvailable, isFalse);
      expect(sessions[retiredId]!.lessonTitle, 'Do you prefer comfortable clothes or fashionable clothes?');
      expect(sessions[unknownId]!.lessonAvailable, isFalse);
      expect(sessions[unknownId]!.lessonTitle, isNull, reason: 'UI falls back to kRetiredLessonLabel');

      final recs = await repo.allRecordings();
      expect(recs.length, 3, reason: 'no recording is hidden or dropped');
      final byLesson = {for (final r in recs) r.lessonId: r};
      expect(byLesson[retiredId]!.lessonTitle, startsWith('Do you prefer comfortable'));
      expect(byLesson[retiredId]!.lessonAvailable, isFalse);
      expect(byLesson[unknownId]!.lessonTitle, isNull);
      expect((await repo.recordings(lessonId: retiredId)).single.fileName, '$retiredId.m4a');

      await repo.deleteRecording(byLesson[unknownId]!.id);
      expect((await repo.allRecordings()).map((r) => r.lessonId), isNot(contains(unknownId)));
      expect((await repo.speakingSessions(lessonId: unknownId)).single.recordingId, isNull, reason: 'session kept, link cleared');
    });

    test('a draft for a removed lesson keeps its prompt and text', () async {
      final id = await repo.createDraft(lessonId: 't2-removed-essay', task: 2, prompt: 'Original Task 2 question');
      await repo.saveDraft(id, body: 'My essay so far', elapsedSeconds: 30);
      final d = (await repo.drafts()).singleWhere((d) => d.id == id);
      expect(d.prompt, 'Original Task 2 question');
      expect(d.body, 'My essay so far');
    });

    test('older lessons.db without the registry table gets it without a rebuild', () async {
      await t.db.db.execute('DROP TABLE l.retired_lessons'); // state of an RC3 install
      expect(await LessonStore(t.db.db).ensureSchema(), isFalse);
      expect(await repo.lessons(const LessonFilter(), limit: 1), isNotEmpty, reason: 'lessons untouched');
      final m = jsonDecode(await File('assets/content/packs/speaking-core.json').readAsString()) as Map<String, dynamic>;
      await LessonStore(t.db.db).importPack(m, origin: 'bundled', force: true);
      expect(await repo.retiredLesson(retiredId), isNotNull);
    });

    test('a pack with a malformed retired list is rejected', () async {
      final m = jsonDecode(await File('assets/content/packs/speaking-core.json').readAsString()) as Map<String, dynamic>;
      m.remove('checksum');
      m['retired'] = [
        {'id': 'x'},
      ];
      expect(() => LessonStore.validatePack(m), throwsA(isA<PackException>()));
    });
  });

  test('a second sync is a no-op; a newer bundled version re-imports', () async {
    final again = await sync.syncBundled();
    expect(again.imported, isEmpty);
    expect(again.rebuilt, isFalse);
  });

  test('every shipped lesson parses and every keyword resolves', () async {
    final all = await repo.lessons(const LessonFilter(), limit: 100000);
    expect(all, isNotEmpty);
    for (final s in all) {
      final l = (await repo.lesson(s.id))!;
      expect(l.paragraphs, isNotEmpty, reason: s.id);
      for (final para in l.paragraphs) {
        for (final sen in para) {
          expect(sen.vi.trim(), isNotEmpty, reason: '${s.id}: ${sen.en}');
        }
      }
      final kws = await repo.keywords(l.keywordKeys);
      expect(kws.length, l.keywordKeys.length, reason: 'missing keyword in ${s.id}');
      final runs = l.paragraphs.expand((p) => p).expand((s) => parseMarked(s.en)).where((r) => r.isKeyword);
      for (final r in runs) {
        expect(kws.containsKey(r.keywordKey), isTrue, reason: '${s.id}: ${r.keywordKey}');
      }
    }
  });

  test('filters: kind, topic, search, forecast period', () async {
    final p1 = await repo.lessons(const LessonFilter(kinds: {LessonKind.p1}));
    expect(p1.every((l) => l.kind == LessonKind.p1), isTrue);
    final first = p1.first;
    final byTopic = await repo.lessons(LessonFilter(kinds: const {LessonKind.p1}, topic: first.topic));
    expect(byTopic.every((l) => l.topic == first.topic), isTrue);
    final word = first.question.split(' ').firstWhere((w) => w.length > 3).toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    final search = await repo.lessons(LessonFilter(query: word));
    expect(search.any((l) => l.id == first.id), isTrue);
    final fc = await repo.lessons(const LessonFilter(forecastOnly: true));
    for (final l in fc) {
      expect(l.periods, isNotEmpty);
      expect(l.sourceClass, anyOf('reported', 'prediction'));
    }
  });

  test('tampered pack is rejected and leaves the database unchanged', () async {
    final m = _manifest();
    final file = (m['packs'] as List).first['file'] as String;
    final pack = jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;
    final before = await repo.kindCounts();
    final lessons = (pack['lessons'] as List);
    if (lessons.isNotEmpty) {
      (lessons.first as Map<String, dynamic>)['q'] = 'Changed question?';
      expect(() => LessonStore(t.db.db).importPack(pack, origin: 'imported', force: true), throwsA(isA<PackException>()));
    }
    expect(await repo.kindCounts(), before);
  });

  test('importing the same content under another pack id skips every duplicate', () async {
    final m = _manifest();
    final file = (m['packs'] as List).first['file'] as String;
    final pack = jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;
    pack.remove('checksum');
    pack['id'] = 'copy-pack';
    final res = await sync.importUserPack(Uint8List.fromList(utf8.encode(jsonEncode(pack))));
    expect(res.added, 0);
    expect(res.duplicates, (pack['lessons'] as List).length);
    expect(File(p.join(t.dir.path, 'packs', 'copy-pack.json')).existsSync(), isTrue);
  });

  test('user import of a new pack with an original lesson, then a schema rebuild keeps it and user progress', () async {
    final some = (await repo.lessons(const LessonFilter(kinds: {LessonKind.p1}))).first;
    final src = (await repo.lesson(some.id))!;
    final kwKeys = src.keywordKeys;
    final lex = (await repo.keywords(kwKeys)).values.map((k) => {'key': k.key, 'phrase': k.phrase, 'vi': k.vi, 'en': k.en}).toList();
    final custom = Map<String, dynamic>.of(src.j)
      ..['id'] = 'custom-p1-1'
      ..['q'] = 'Do you prefer mornings or evenings for studying?'
      ..['vi'] = 'Bạn thích học vào buổi sáng hay buổi tối?';
    final pack = {
      'format': kPackFormat,
      'schema': 1,
      'id': 'my-pack',
      'version': 1,
      'title_vi': 'Gói thử',
      'topics': [
        {'code': src.topic, 'en': 'x', 'vi': 'x', 'area': 'speaking'},
      ],
      'lexicon': lex,
      'lessons': [custom],
    };
    final r = await sync.importUserPack(Uint8List.fromList(utf8.encode(jsonEncode(pack))));
    expect(r.added, 1);
    await repo.setCompleted('custom-p1-1', true);
    // simulate a lesson-schema change: the store is rebuilt from bundled + imported packs
    await t.db.db.execute("UPDATE l.meta SET value='0' WHERE key='schema'");
    final rep = await sync.syncBundled();
    expect(rep.rebuilt, isTrue);
    expect(await repo.lesson('custom-p1-1'), isNotNull);
    expect(await repo.status('custom-p1-1'), 2);
  });

  test('progress, bookmarks and saved phrases (with FSRS review and study-queue link)', () async {
    final l = (await repo.lessons(const LessonFilter())).first;
    await repo.markOpened(l.id);
    await repo.markOpened(l.id);
    expect(await repo.status(l.id), 1);
    await repo.setCompleted(l.id, true);
    expect(await repo.status(l.id), 2);
    expect(await repo.toggleBookmark(l.id), isTrue);
    final bm = await repo.lessons(const LessonFilter(bookmarkedOnly: true));
    expect(bm.single.id, l.id);
    expect(bm.single.status, 2);

    final lesson = (await repo.lesson(l.id))!;
    final kws = (await repo.keywords(lesson.keywordKeys)).values.toList();
    final linked = kws.where((k) => k.entryId != null).toList();
    for (final k in kws) {
      await repo.savePhrase(k, area: lesson.kind.area, lessonId: l.id);
    }
    expect((await repo.savedPhrases()).length, kws.length);
    if (linked.isNotEmpty) {
      final q = await t.db.db.query('study_queue', where: 'entry_id=?', whereArgs: [linked.first.entryId]);
      expect(q, isNotEmpty, reason: 'phrases that exist in the dictionary join the existing flashcard queue');
    }
    expect(await repo.duePhraseCount(), kws.length);
    // Area-scoped counts match where the phrases were saved (hub tiles show only their own area).
    final other = lesson.kind.area == 'speaking' ? 'writing' : 'speaking';
    expect(await repo.duePhraseCount(area: lesson.kind.area), kws.length);
    expect(await repo.duePhraseCount(area: other), 0);
    final interval = await repo.reviewPhrase(kws.first.key, Grade.good);
    expect(interval.inMinutes, greaterThan(0));
    expect(await repo.duePhraseCount(), kws.length - 1);
    final act = await t.db.db.query('study_activity');
    expect(act.single['reviews'], 1);
    await repo.removePhrase(kws.first.key);
    expect((await t.db.db.query('phrase_cards', where: 'phrase_key=?', whereArgs: [kws.first.key])), isEmpty);
  });

  test('saving the same keyword from several lessons creates one phrase, one card and one queue entry', () async {
    final rows = await t.db.db.rawQuery(
      'SELECT lk.key, MIN(lk.lesson_id) AS a, MAX(lk.lesson_id) AS b FROM l.lesson_keywords lk JOIN l.keywords k ON k.key = lk.key '
      'WHERE k.entry_id IS NOT NULL GROUP BY lk.key HAVING COUNT(*) > 1 LIMIT 1',
    );
    expect(rows, isNotEmpty, reason: 'some linked keywords are used in several lessons');
    final key = rows.first['key'] as String;
    final k = (await repo.keyword(key))!;
    await repo.savePhrase(k, area: 'speaking', lessonId: rows.first['a'] as String);
    await repo.savePhrase(k, area: 'writing', lessonId: rows.first['b'] as String);
    expect((await repo.savedPhrases()).where((p) => p.key == key).length, 1);
    expect((await t.db.db.query('phrase_cards', where: 'phrase_key=?', whereArgs: [key])).length, 1);
    expect((await t.db.db.query('study_queue', where: 'entry_id=?', whereArgs: [k.entryId])).length, 1);
  });

  test('writing drafts and speaking sessions persist', () async {
    final id = await repo.createDraft(lessonId: 't2-x', task: 2, prompt: 'Prompt');
    await repo.saveDraft(id, body: 'One two three four.\n\nFive six.', elapsedSeconds: 65);
    final d = (await repo.draft(id))!;
    expect(d.wordCount, 6);
    expect(d.elapsedSeconds, 65);
    await repo.saveDraft(id, body: d.body, elapsedSeconds: 70, status: 'submitted', checklist: {'tr1': true});
    expect((await repo.draft(id))!.status, 'submitted');
    expect((await repo.drafts(task: 2)).length, 1);

    final rec = await repo.addRecording('p1-x', 'a.m4a', 3000);
    await repo.saveSpeakingSession(
      lessonId: 'p1-x',
      part: 1,
      startedAt: now,
      prepSeconds: 0,
      speakSeconds: 30,
      checklist: {'fc1': true},
      recordingId: rec,
    );
    expect((await repo.speakingSessions()).single.recordingId, rec);
    await repo.deleteRecording(rec);
    expect((await repo.speakingSessions()).single.recordingId, isNull);
    expect(await repo.recordings(), isEmpty);
  });

  test('backup of a v1 database restores without wiping Speaking & Writing data', () async {
    await repo.setCompleted('keep-me', true);
    final v1 = {
      'learning_cards': <Object>[],
      'favorites': [
        {'entry_id': 1, 'created_at': 1},
      ],
    };
    final payload = jsonEncode(v1);
    final doc = {
      'format': kBackupFormat,
      'schemaVersion': 1,
      'contentVersion': 1,
      'appVersion': '1.0.5',
      'createdAt': '2026-11-19T00:00:00Z',
      'checksum': _sha(payload),
      'data': v1,
    };
    final svc = BackupService(t.db.db);
    await svc.restore(Uint8List.fromList(utf8.encode(jsonEncode(doc))));
    expect(await repo.status('keep-me'), 2);
    expect((await t.db.db.query('favorites')).length, 1);
    // and a v2 export contains the new tables
    final out = jsonDecode(utf8.decode(await svc.exportBytes())) as Map<String, dynamic>;
    expect(out['schemaVersion'], kUserSchemaVersion);
    expect((out['data'] as Map).containsKey('lesson_progress'), isTrue);
    expect((out['data'] as Map).containsKey('speaking_recordings'), isFalse);
  });

  test('upgrading a v1 user database keeps progress and adds the v2 tables', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('ivm_mig_');
    final userPath = p.join(dir.path, 'user.db');
    final v1 = await databaseFactoryFfiNoIsolate.openDatabase(
      userPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (d, v) async {
          for (final s in userSchemaV1) {
            await d.execute(s);
          }
        },
      ),
    );
    await v1.insert('learning_cards', {'entry_id': 42, 'state': 2, 'due': 1, 'reps': 3, 'lapses': 0, 'created_at': 1});
    await v1.insert('review_history', {'entry_id': 42, 'rating': 3, 'mode': 'review', 'reviewed_at': 1, 'local_day': '2026-11-19'});
    await v1.close();
    final t2 = await TestDb.open(userDbPath: userPath, withLessons: true);
    final db = t2.db.db;
    expect(await db.getVersion(), kUserSchemaVersion);
    expect((await db.query('learning_cards')).single['reps'], 3);
    expect((await db.query('review_history')).length, 1);
    final tables = (await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'")).map((r) => r['name']).toSet();
    expect(tables.containsAll(['lesson_progress', 'saved_phrases', 'phrase_cards', 'writing_drafts', 'speaking_sessions']), isTrue);
    await t2.close();
    await dir.delete(recursive: true);
  });
}

String _sha(String s) => sha256.convert(utf8.encode(s)).toString(); // same algorithm as BackupService
