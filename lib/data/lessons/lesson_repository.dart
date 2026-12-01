import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/utils/dates.dart';
import '../../domain/srs/srs_scheduler.dart';
import '../models/models.dart';
import 'lesson_models.dart';

class LessonFilter {
  final Set<LessonKind> kinds;
  final String? topic;
  final String? qtype;
  final String? period;
  final bool forecastOnly;
  final bool bookmarkedOnly;
  final int? status; // 0 new, 1 opened (not completed), 2 completed
  final String query;
  const LessonFilter({
    this.kinds = const {},
    this.topic,
    this.qtype,
    this.period,
    this.forecastOnly = false,
    this.bookmarkedOnly = false,
    this.status,
    this.query = '',
  });

  LessonFilter copyWith({
    Set<LessonKind>? kinds,
    String? topic,
    bool clearTopic = false,
    String? qtype,
    bool clearQtype = false,
    String? period,
    bool clearPeriod = false,
    bool? forecastOnly,
    bool? bookmarkedOnly,
    int? status,
    bool clearStatus = false,
    String? query,
  }) => LessonFilter(
    kinds: kinds ?? this.kinds,
    topic: clearTopic ? null : (topic ?? this.topic),
    qtype: clearQtype ? null : (qtype ?? this.qtype),
    period: clearPeriod ? null : (period ?? this.period),
    forecastOnly: forecastOnly ?? this.forecastOnly,
    bookmarkedOnly: bookmarkedOnly ?? this.bookmarkedOnly,
    status: clearStatus ? null : (status ?? this.status),
    query: query ?? this.query,
  );

  @override
  bool operator ==(Object other) =>
      other is LessonFilter &&
      other.kinds.length == kinds.length &&
      other.kinds.containsAll(kinds) &&
      other.topic == topic &&
      other.qtype == qtype &&
      other.period == period &&
      other.forecastOnly == forecastOnly &&
      other.bookmarkedOnly == bookmarkedOnly &&
      other.status == status &&
      other.query == query;

  @override
  int get hashCode => Object.hash(Object.hashAllUnordered(kinds), topic, qtype, period, forecastOnly, bookmarkedOnly, status, query);
}

const String _summaryCols = '''
  x.id, x.kind, x.topic, x.title, x.question, x.question_vi, x.qtype, x.source_class, x.periods, x.fc_title,
  CASE WHEN b.lesson_id IS NULL THEN 0 ELSE 1 END AS bookmarked, COALESCE(p.status, 0) AS status''';
const String _summaryJoins = '''
  FROM l.lessons x
  LEFT JOIN lesson_bookmarks b ON b.lesson_id = x.id
  LEFT JOIN lesson_progress p ON p.lesson_id = x.id''';

/// Reads lesson content (schema `l`) and stores Speaking & Writing progress (user.db).
class LessonRepository {
  final Database db;
  final SrsScheduler scheduler;
  final DateTime Function() clock;
  LessonRepository(this.db, this.scheduler, {DateTime Function()? clock}) : clock = clock ?? DateTime.now;

  int get _now => clock().toUtc().millisecondsSinceEpoch;

  // ------------------------------------------------------------------ content
  Future<List<LessonSummary>> lessons(LessonFilter f, {int limit = 500, int offset = 0}) async {
    final w = <String>[];
    final args = <Object?>[];
    if (f.kinds.isNotEmpty) {
      w.add('x.kind IN (${List.filled(f.kinds.length, '?').join(',')})');
      args.addAll(f.kinds.map((k) => k.code));
    }
    if (f.topic != null) {
      w.add('x.topic = ?');
      args.add(f.topic);
    }
    if (f.qtype != null) {
      w.add('x.qtype = ?');
      args.add(f.qtype);
    }
    if (f.period != null) {
      w.add('x.periods LIKE ?');
      args.add('%,${f.period},%');
    }
    if (f.forecastOnly) w.add("x.periods <> ''");
    if (f.bookmarkedOnly) w.add('b.lesson_id IS NOT NULL');
    if (f.status != null) {
      w.add(f.status == 0 ? 'p.lesson_id IS NULL' : 'p.status = ?');
      if (f.status != 0) args.add(f.status);
    }
    final q = f.query.trim().toLowerCase();
    if (q.isNotEmpty) {
      for (final term in q.split(RegExp(r'\s+'))) {
        w.add('x.search LIKE ?');
        args.add('%$term%');
      }
    }
    final rows = await db.rawQuery(
      'SELECT $_summaryCols $_summaryJoins ${w.isEmpty ? '' : 'WHERE ${w.join(' AND ')}'} '
      "ORDER BY CASE x.kind WHEN 'P1' THEN 1 WHEN 'P2' THEN 2 WHEN 'P3' THEN 3 WHEN 'T1' THEN 4 ELSE 5 END, x.topic, x.sort LIMIT ? OFFSET ?",
      [...args, limit, offset],
    );
    return rows.map(LessonSummary.fromRow).toList();
  }

  Future<Lesson?> lesson(String id) async {
    final r = await db.rawQuery('SELECT data, pack_id FROM l.lessons WHERE id=?', [id]);
    if (r.isEmpty) return null;
    return Lesson.fromJson(jsonDecode(r.first['data'] as String) as Map<String, dynamic>, r.first['pack_id'] as String);
  }

  Future<String?> randomLessonId(Set<LessonKind> kinds, {String? topic}) async {
    final args = <Object?>[...kinds.map((k) => k.code)];
    var where = 'kind IN (${List.filled(kinds.length, '?').join(',')})';
    if (topic != null) {
      where += ' AND topic = ?';
      args.add(topic);
    }
    final r = await db.rawQuery('SELECT id FROM l.lessons WHERE $where ORDER BY random() LIMIT 1', args);
    return r.isEmpty ? null : r.first['id'] as String;
  }

  /// Topic families with lesson counts for the given kinds.
  Future<List<TopicFamily>> topics(Set<LessonKind> kinds) async {
    final rows = await db.rawQuery('''
      SELECT t.code, t.en, t.vi, t.area, t.icon, COUNT(x.id) AS n,
             SUM(CASE WHEN p.status = 2 THEN 1 ELSE 0 END) AS done
      FROM l.topics t JOIN l.lessons x ON x.topic = t.code
      LEFT JOIN lesson_progress p ON p.lesson_id = x.id
      WHERE x.kind IN (${List.filled(kinds.length, '?').join(',')})
      GROUP BY t.code ORDER BY n DESC, t.en''', kinds.map((k) => k.code).toList());
    return rows
        .map(
          (r) => TopicFamily(
            r['code'] as String,
            r['en'] as String,
            r['vi'] as String,
            r['area'] as String,
            (r['icon'] as String?) ?? '',
            count: r['n'] as int,
            completed: (r['done'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  Future<TopicFamily?> topic(String code) async {
    final r = await db.rawQuery('SELECT * FROM l.topics WHERE code=?', [code]);
    if (r.isEmpty) return null;
    final m = r.first;
    return TopicFamily(m['code'] as String, m['en'] as String, m['vi'] as String, m['area'] as String, (m['icon'] as String?) ?? '');
  }

  Future<Map<String, int>> qtypeCounts(LessonKind kind) async {
    final rows = await db.rawQuery('SELECT qtype, COUNT(*) AS n FROM l.lessons WHERE kind=? GROUP BY qtype', [kind.code]);
    return {for (final r in rows) (r['qtype'] as String?) ?? '': r['n'] as int};
  }

  Future<Map<LessonKind, int>> kindCounts({bool forecastOnly = false}) async {
    final rows = await db.rawQuery("SELECT kind, COUNT(*) AS n FROM l.lessons ${forecastOnly ? "WHERE periods <> ''" : ''} GROUP BY kind");
    return {for (final r in rows) LessonKind.fromCode(r['kind'] as String): r['n'] as int};
  }

  Future<List<ForecastPeriod>> periods() async {
    final rows = await db.rawQuery('SELECT * FROM l.periods ORDER BY start_date');
    return rows.map(ForecastPeriod.fromRow).toList();
  }

  /// Number of forecast lessons per period and area ('speaking'/'writing').
  Future<Map<String, int>> periodCounts(String area) async {
    final kinds = area == 'speaking' ? "('P1','P2','P3')" : "('T1','T2')";
    final ps = await periods();
    final out = <String, int>{};
    for (final p in ps) {
      out[p.code] =
          Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM l.lessons WHERE kind IN $kinds AND periods LIKE ?', ['%,${p.code},%']),
          ) ??
          0;
    }
    return out;
  }

  Future<List<LessonSource>> sources({Iterable<String>? ids}) async {
    final list = ids?.toList();
    final rows = list == null
        ? await db.rawQuery('SELECT * FROM l.sources ORDER BY cls, name')
        : list.isEmpty
        ? <Map<String, Object?>>[]
        : await db.rawQuery('SELECT * FROM l.sources WHERE id IN (${List.filled(list.length, '?').join(',')})', list);
    return rows.map(LessonSource.fromRow).toList();
  }

  Future<List<ContentPackInfo>> packs() async {
    final rows = await db.rawQuery('SELECT * FROM l.packs ORDER BY origin, id');
    return rows.map(ContentPackInfo.fromRow).toList();
  }

  Future<KeywordEntry?> keyword(String key) async {
    final r = await db.rawQuery('SELECT data FROM l.keywords WHERE key=?', [key]);
    return r.isEmpty ? null : KeywordEntry.fromRow(r.first);
  }

  Future<Map<String, KeywordEntry>> keywords(Iterable<String> keys) async {
    final list = keys.toSet().toList();
    if (list.isEmpty) return {};
    final out = <String, KeywordEntry>{};
    for (var i = 0; i < list.length; i += 400) {
      final chunk = list.sublist(i, i + 400 > list.length ? list.length : i + 400);
      final rows = await db.rawQuery('SELECT data FROM l.keywords WHERE key IN (${List.filled(chunk.length, '?').join(',')})', chunk);
      for (final r in rows) {
        final e = KeywordEntry.fromRow(r);
        out[e.key] = e;
      }
    }
    return out;
  }

  /// Lessons (id, title) that use a keyword – shown in the keyword sheet.
  Future<List<LessonSummary>> lessonsUsingKeyword(String key, {int limit = 20}) async {
    final rows = await db.rawQuery(
      'SELECT $_summaryCols $_summaryJoins JOIN l.lesson_keywords k ON k.lesson_id = x.id WHERE k.key = ? LIMIT ?',
      [key, limit],
    );
    return rows.map(LessonSummary.fromRow).toList();
  }

  /// Keyword library (e.g. Writing "useful structures"): lexicon entries of given types used by lessons of an area.
  Future<List<KeywordEntry>> keywordLibrary({required Set<LessonKind> kinds, Set<String> types = const {}, String query = ''}) async {
    final args = <Object?>[...kinds.map((k) => k.code)];
    var where = 'x.kind IN (${List.filled(kinds.length, '?').join(',')})';
    if (types.isNotEmpty) {
      where += ' AND kw.type IN (${List.filled(types.length, '?').join(',')})';
      args.addAll(types);
    }
    if (query.trim().isNotEmpty) {
      where += ' AND (kw.phrase LIKE ? OR kw.data LIKE ?)';
      args.addAll(['%${query.trim()}%', '%${query.trim()}%']);
    }
    final rows = await db.rawQuery('''
      SELECT kw.data FROM l.keywords kw
      WHERE kw.key IN (SELECT lk.key FROM l.lesson_keywords lk JOIN l.lessons x ON x.id = lk.lesson_id WHERE $where)
      ORDER BY kw.phrase COLLATE NOCASE''', args);
    return rows.map(KeywordEntry.fromRow).toList();
  }

  // ------------------------------------------------------------------ progress
  Future<void> markOpened(String id) async {
    final now = _now;
    await db.rawInsert(
      'INSERT INTO lesson_progress(lesson_id, status, open_count, first_opened, last_opened) VALUES(?,1,1,?,?) '
      'ON CONFLICT(lesson_id) DO UPDATE SET open_count = open_count + 1, last_opened = excluded.last_opened',
      [id, now, now],
    );
  }

  Future<void> setCompleted(String id, bool done) async {
    final now = _now;
    await db.rawInsert(
      'INSERT INTO lesson_progress(lesson_id, status, open_count, first_opened, last_opened, completed_at) VALUES(?,?,1,?,?,?) '
      'ON CONFLICT(lesson_id) DO UPDATE SET status = excluded.status, completed_at = excluded.completed_at',
      [id, done ? 2 : 1, now, now, done ? now : null],
    );
  }

  Future<int> status(String id) async {
    final r = await db.query('lesson_progress', columns: ['status'], where: 'lesson_id=?', whereArgs: [id]);
    return r.isEmpty ? 0 : r.first['status'] as int;
  }

  Future<bool> isBookmarked(String id) async => (await db.query('lesson_bookmarks', where: 'lesson_id=?', whereArgs: [id])).isNotEmpty;

  Future<bool> toggleBookmark(String id) async {
    if (await isBookmarked(id)) {
      await db.delete('lesson_bookmarks', where: 'lesson_id=?', whereArgs: [id]);
      return false;
    }
    await db.insert('lesson_bookmarks', {'lesson_id': id, 'created_at': _now}, conflictAlgorithm: ConflictAlgorithm.replace);
    return true;
  }

  Future<AreaProgress> progress(String area) async {
    final kinds = LessonKind.values.where((k) => k.area == area).toList();
    final inKinds = "(${kinds.map((k) => "'${k.code}'").join(',')})";
    final rows = await db.rawQuery('''
      SELECT x.kind, COUNT(*) AS total,
             SUM(CASE WHEN p.status = 2 THEN 1 ELSE 0 END) AS done,
             SUM(CASE WHEN p.status IS NOT NULL THEN 1 ELSE 0 END) AS opened
      FROM l.lessons x LEFT JOIN lesson_progress p ON p.lesson_id = x.id
      WHERE x.kind IN $inKinds GROUP BY x.kind''');
    final total = <LessonKind, int>{}, done = <LessonKind, int>{}, opened = <LessonKind, int>{};
    for (final r in rows) {
      final k = LessonKind.fromCode(r['kind'] as String);
      total[k] = r['total'] as int;
      done[k] = (r['done'] as int?) ?? 0;
      opened[k] = (r['opened'] as int?) ?? 0;
    }
    final bookmarks =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM lesson_bookmarks b JOIN l.lessons x ON x.id=b.lesson_id WHERE x.kind IN $inKinds'),
        ) ??
        0;
    final phrases = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM saved_phrases WHERE area=?', [area])) ?? 0;
    final sessions = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM speaking_sessions')) ?? 0;
    final recs = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM speaking_recordings')) ?? 0;
    final drafts = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM writing_drafts')) ?? 0;
    final submitted = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM writing_drafts WHERE status='submitted'")) ?? 0;
    return AreaProgress(
      total: total,
      completed: done,
      opened: opened,
      bookmarks: bookmarks,
      savedPhrases: phrases,
      practiceSessions: area == 'speaking' ? sessions : submitted,
      recordings: recs,
      drafts: drafts,
      submitted: submitted,
    );
  }

  // ------------------------------------------------------------------ saved phrases (+ FSRS review)
  Future<bool> isPhraseSaved(String key) async => (await db.query('saved_phrases', where: 'phrase_key=?', whereArgs: [key])).isNotEmpty;

  /// Saves a keyword for review. Phrases that match a vocabulary entry are also put into the existing
  /// flashcard study queue (so they appear in "Học từ mới"); every saved phrase gets its own FSRS card
  /// for the phrase review session.
  Future<void> savePhrase(KeywordEntry k, {required String area, String? lessonId}) async {
    final now = _now;
    await db.transaction((txn) async {
      await txn.insert('saved_phrases', {
        'phrase_key': k.key,
        'phrase': k.phrase,
        'meaning_vi': k.vi,
        'lesson_id': lessonId,
        'area': area,
        'entry_id': k.entryId,
        'created_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('phrase_cards', {
        'phrase_key': k.key,
        'state': 1,
        'step': 0,
        'due': now,
        'reps': 0,
        'lapses': 0,
        'created_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      if (k.entryId != null) {
        final learned = await txn.query('learning_cards', where: 'entry_id=?', whereArgs: [k.entryId]);
        if (learned.isEmpty) {
          await txn.insert('study_queue', {'entry_id': k.entryId, 'added_at': now}, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
    });
  }

  Future<void> removePhrase(String key) async {
    await db.delete('saved_phrases', where: 'phrase_key=?', whereArgs: [key]);
  }

  Future<List<SavedPhrase>> savedPhrases({String? area}) async {
    final rows = await db.rawQuery(
      'SELECT s.*, c.due, c.reps FROM saved_phrases s LEFT JOIN phrase_cards c ON c.phrase_key = s.phrase_key '
      '${area == null ? '' : 'WHERE s.area = ?'} ORDER BY s.created_at DESC',
      area == null ? [] : [area],
    );
    return rows.map(SavedPhrase.fromRow).toList();
  }

  /// Number of saved-phrase cards due for review; [area] ('speaking' / 'writing') limits it to phrases saved there.
  Future<int> duePhraseCount({String? area}) async =>
      Sqflite.firstIntValue(
        await db.rawQuery(
          area == null
              ? 'SELECT COUNT(*) FROM phrase_cards WHERE due <= ?'
              : 'SELECT COUNT(*) FROM phrase_cards c JOIN saved_phrases s ON s.phrase_key = c.phrase_key WHERE c.due <= ? AND s.area = ?',
          [_now, ?area],
        ),
      ) ??
      0;

  /// Due phrase cards first, then the rest (most recently saved) up to [limit].
  Future<List<SavedPhrase>> phrasesForReview({int limit = 20, bool dueOnly = false}) async {
    final rows = await db.rawQuery(
      'SELECT s.*, c.due, c.reps FROM saved_phrases s JOIN phrase_cards c ON c.phrase_key = s.phrase_key '
      '${dueOnly ? 'WHERE c.due <= ?' : ''} ORDER BY CASE WHEN c.due <= ? THEN 0 ELSE 1 END, c.due LIMIT ?',
      [if (dueOnly) _now, _now, limit],
    );
    return rows.map(SavedPhrase.fromRow).toList();
  }

  CardState? _phraseCard(Map<String, Object?> r, int pseudoId) => CardState(
    entryId: pseudoId,
    state: r['state'] as int,
    step: r['step'] as int?,
    stability: (r['stability'] as num?)?.toDouble(),
    difficulty: (r['difficulty'] as num?)?.toDouble(),
    due: DateTime.fromMillisecondsSinceEpoch(r['due'] as int, isUtc: true),
    lastReview: r['last_review'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['last_review'] as int, isUtc: true),
    reps: r['reps'] as int,
    lapses: r['lapses'] as int,
    lastRating: r['last_rating'] as int?,
  );

  /// Grades a saved phrase with the same FSRS scheduler as vocabulary flashcards.
  Future<Duration> reviewPhrase(String key, Grade grade) async {
    final nowDt = clock().toUtc();
    late Duration interval;
    await db.transaction((txn) async {
      final rows = await txn.query('phrase_cards', where: 'phrase_key=?', whereArgs: [key]);
      final pseudo = key.hashCode & 0x3fffffff;
      final current = rows.isEmpty || (rows.first['reps'] as int) == 0 ? null : _phraseCard(rows.first, pseudo);
      final out = scheduler.review(entryId: pseudo, current: current, grade: grade, nowUtc: nowDt);
      final c = out.card;
      interval = c.due.difference(nowDt);
      await txn.insert('phrase_cards', {
        'phrase_key': key,
        'state': c.state,
        'step': c.step,
        'stability': c.stability,
        'difficulty': c.difficulty,
        'due': c.due.millisecondsSinceEpoch,
        'last_review': c.lastReview?.millisecondsSinceEpoch,
        'reps': c.reps,
        'lapses': c.lapses,
        'last_rating': grade.value,
        'created_at': rows.isEmpty ? nowDt.millisecondsSinceEpoch : rows.first['created_at'],
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      final day = Dates.dayKey(nowDt);
      await txn.insert('phrase_reviews', {
        'phrase_key': key,
        'rating': grade.value,
        'reviewed_at': nowDt.millisecondsSinceEpoch,
        'local_day': day,
      });
      await txn.rawInsert('INSERT OR IGNORE INTO study_activity(local_day) VALUES(?)', [day]);
      await txn.rawUpdate(
        'UPDATE study_activity SET reviews = reviews + 1, answers = answers + 1, correct = correct + ? WHERE local_day = ?',
        [grade == Grade.again ? 0 : 1, day],
      );
    });
    return interval;
  }

  // ------------------------------------------------------------------ speaking practice
  Future<int> saveSpeakingSession({
    required String lessonId,
    required int part,
    required DateTime startedAt,
    required int prepSeconds,
    required int speakSeconds,
    required Map<String, bool> checklist,
    String? note,
    int? recordingId,
  }) async {
    final day = Dates.dayKey(clock().toUtc());
    final id = await db.insert('speaking_sessions', {
      'lesson_id': lessonId,
      'part': part,
      'started_at': startedAt.toUtc().millisecondsSinceEpoch,
      'prep_seconds': prepSeconds,
      'speak_seconds': speakSeconds,
      'checklist': jsonEncode(checklist),
      'note': note,
      'recording_id': recordingId,
      'local_day': day,
    });
    await db.rawInsert('INSERT OR IGNORE INTO study_activity(local_day) VALUES(?)', [day]);
    await db.rawUpdate('UPDATE study_activity SET study_ms = study_ms + ? WHERE local_day = ?', [
      ((prepSeconds + speakSeconds) * 1000).clamp(0, 3600 * 1000),
      day,
    ]);
    return id;
  }

  Future<List<SpeakingSession>> speakingSessions({String? lessonId, int limit = 100}) async {
    final rows = await db.rawQuery(
      'SELECT s.*, $_titleSql FROM speaking_sessions s $_titleJoin '
      '${lessonId == null ? '' : 'WHERE s.lesson_id = ?'} ORDER BY s.started_at DESC LIMIT ?',
      [?lessonId, limit],
    );
    return rows.map(SpeakingSession.fromRow).toList();
  }

  // Title of the lesson a history row belongs to: the live lesson, else the original question of a lesson that
  // was removed in a content update (retired_lessons), else NULL (the UI shows kRetiredLessonLabel).
  static const _titleSql = 'COALESCE(x.title, x.question, rl.title, rl.question) AS lesson_title, (x.id IS NOT NULL) AS lesson_available';
  static const _titleJoin = 'LEFT JOIN l.lessons x ON x.id = s.lesson_id LEFT JOIN l.retired_lessons rl ON rl.id = s.lesson_id';

  /// Every recording on the device with the title of its lesson, including recordings whose lesson was removed.
  Future<List<Recording>> allRecordings() async {
    final rows = await db.rawQuery('SELECT s.*, $_titleSql FROM speaking_recordings s $_titleJoin ORDER BY s.created_at DESC');
    return rows.map(Recording.fromRow).toList();
  }

  /// The original question of a lesson that was removed from the library, if it is known.
  Future<RetiredLesson?> retiredLesson(String id) async {
    final r = await db.rawQuery('SELECT * FROM l.retired_lessons WHERE id = ?', [id]);
    return r.isEmpty ? null : RetiredLesson.fromRow(r.first);
  }

  Future<int> addRecording(String lessonId, String fileName, int durationMs) =>
      db.insert('speaking_recordings', {'lesson_id': lessonId, 'file_name': fileName, 'duration_ms': durationMs, 'created_at': _now});

  Future<List<Recording>> recordings({String? lessonId}) async {
    final rows = await db.query(
      'speaking_recordings',
      where: lessonId == null ? null : 'lesson_id=?',
      whereArgs: lessonId == null ? null : [lessonId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Recording.fromRow).toList();
  }

  Future<void> deleteRecording(int id) async {
    await db.delete('speaking_recordings', where: 'id=?', whereArgs: [id]);
    await db.update('speaking_sessions', {'recording_id': null}, where: 'recording_id=?', whereArgs: [id]);
  }

  // ------------------------------------------------------------------ writing drafts
  Future<int> createDraft({String? lessonId, required int task, required String prompt}) async {
    final now = _now;
    return db.insert('writing_drafts', {
      'lesson_id': lessonId,
      'task': task,
      'prompt': prompt,
      'body': '',
      'word_count': 0,
      'elapsed_seconds': 0,
      'status': 'draft',
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> saveDraft(int id, {required String body, required int elapsedSeconds, String? status, Map<String, bool>? checklist}) async {
    await db.update(
      'writing_drafts',
      {
        'body': body,
        'word_count': countWords(body),
        'elapsed_seconds': elapsedSeconds,
        'updated_at': _now,
        'status': ?status,
        if (checklist != null) 'checklist': jsonEncode(checklist),
      },
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<WritingDraft?> draft(int id) async {
    final r = await db.query('writing_drafts', where: 'id=?', whereArgs: [id]);
    return r.isEmpty ? null : WritingDraft.fromRow(r.first);
  }

  Future<WritingDraft?> latestDraftFor(String lessonId) async {
    final r = await db.query('writing_drafts', where: 'lesson_id=?', whereArgs: [lessonId], orderBy: 'updated_at DESC', limit: 1);
    return r.isEmpty ? null : WritingDraft.fromRow(r.first);
  }

  Future<List<WritingDraft>> drafts({int? task}) async {
    final r = await db.query(
      'writing_drafts',
      where: task == null ? null : 'task=?',
      whereArgs: task == null ? null : [task],
      orderBy: 'updated_at DESC',
    );
    return r.map(WritingDraft.fromRow).toList();
  }

  Future<void> deleteDraft(int id) async => db.delete('writing_drafts', where: 'id=?', whereArgs: [id]);
}
