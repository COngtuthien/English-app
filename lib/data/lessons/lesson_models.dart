import 'dart:convert';

/// Lesson kinds. P = Speaking part, T = Writing task.
enum LessonKind {
  p1('P1', 'Speaking Part 1', 'Part 1', 'speaking'),
  p2('P2', 'Speaking Part 2', 'Part 2 – Cue card', 'speaking'),
  p3('P3', 'Speaking Part 3', 'Part 3', 'speaking'),
  t1('T1', 'Academic Task 1', 'Task 1', 'writing'),
  t2('T2', 'Writing Task 2', 'Task 2', 'writing');

  const LessonKind(this.code, this.label, this.shortLabel, this.area);
  final String code;
  final String label;
  final String shortLabel;
  final String area;

  bool get isSpeaking => area == 'speaking';
  static LessonKind fromCode(String c) => values.firstWhere((k) => k.code == c);
}

/// Vietnamese labels for question / essay / visual types.
const Map<String, String> qtypeLabelsVi = {
  // Part 3
  'opinion': 'Nêu quan điểm',
  'compare': 'So sánh',
  'cause': 'Nguyên nhân – kết quả',
  'solution': 'Giải pháp',
  'predict': 'Dự đoán tương lai',
  'evaluate': 'Đánh giá',
  'explain': 'Giải thích',
  'hypothetical': 'Giả định',
  // Task 2
  'discuss': 'Thảo luận hai quan điểm',
  'advdis': 'Ưu điểm – nhược điểm',
  'problem': 'Vấn đề – giải pháp',
  'twopart': 'Câu hỏi hai phần',
  'posneg': 'Tích cực hay tiêu cực',
  'mixed': 'Dạng kết hợp',
  // Task 1
  'line': 'Biểu đồ đường',
  'bar': 'Biểu đồ cột',
  'pie': 'Biểu đồ tròn',
  'table': 'Bảng số liệu',
  'process': 'Quy trình',
  'map': 'Bản đồ',
  'multi': 'Nhiều biểu đồ',
};

/// T2 qtype 'cause' should read as essay type "Causes & effects / solutions".
String qtypeLabel(LessonKind kind, String? qtype) {
  if (qtype == null) return '';
  if (kind == LessonKind.t2) {
    switch (qtype) {
      case 'opinion':
        return 'Đồng ý / Không đồng ý';
      case 'cause':
        return 'Nguyên nhân – hệ quả/giải pháp';
    }
  }
  if (kind == LessonKind.t1 && qtype == 'mixed') return 'Biểu đồ kết hợp';
  return qtypeLabelsVi[qtype] ?? qtype;
}

/// Source class labels (what kind of evidence stands behind a question).
const Map<String, (String, String)> sourceClassLabels = {
  'original': ('Đề luyện tập gốc', 'Câu hỏi do ứng dụng biên soạn – không phải đề thi thật'),
  'official': ('Thông tin chính thức', 'Thông tin cấu trúc đề từ IELTS'),
  'reported': ('Thí sinh báo cáo (bên thứ ba)', 'Chủ đề do thí sinh báo cáo trên trang của bên thứ ba – chưa được IELTS xác nhận'),
  'prediction': ('Dự đoán (bên thứ ba)', 'Dự đoán của trang luyện thi – không đảm bảo sẽ xuất hiện'),
};

class Sentence {
  final String en; // may contain [[surface]] / [[surface|key]] keyword markers
  final String vi;
  final String? note;
  final String? role; // thesis, topic, overview, intro, conclusion
  const Sentence({required this.en, required this.vi, this.note, this.role});

  factory Sentence.fromJson(Map<String, dynamic> j) =>
      Sentence(en: j['en'] as String, vi: j['vi'] as String, note: j['note'] as String?, role: j['role'] as String?);

  static final markRe = RegExp(r'\[\[([^\]|]+?)(?:\|([^\]]+?))?\]\]');

  String get plainEn => en.replaceAllMapped(markRe, (m) => m.group(1)!);
}

/// A parsed piece of English text: plain runs and keyword runs.
class TextRun {
  final String text;
  final String? keywordKey;
  const TextRun(this.text, [this.keywordKey]);
  bool get isKeyword => keywordKey != null;
}

String normKey(String s) {
  var t = s.toLowerCase().replaceAll('’', "'");
  t = t.replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ');
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

List<TextRun> parseMarked(String text) {
  final out = <TextRun>[];
  var pos = 0;
  for (final m in Sentence.markRe.allMatches(text)) {
    if (m.start > pos) out.add(TextRun(text.substring(pos, m.start)));
    out.add(TextRun(m.group(1)!, normKey(m.group(2) ?? m.group(1)!)));
    pos = m.end;
  }
  if (pos < text.length) out.add(TextRun(text.substring(pos)));
  return out;
}

int countWords(String text) => RegExp(r"[A-Za-z0-9][A-Za-z0-9'’-]*").allMatches(text).length;

class Lesson {
  final String id;
  final LessonKind kind;
  final String topic;
  final Map<String, dynamic> j;
  final String packId;
  Lesson(this.id, this.kind, this.topic, this.j, this.packId);

  factory Lesson.fromJson(Map<String, dynamic> j, String packId) =>
      Lesson(j['id'] as String, LessonKind.fromCode(j['kind'] as String), j['topic'] as String, j, packId);

  String? _s(String k) => j[k] as String?;
  List<String> _ls(String k) => ((j[k] as List?) ?? const []).cast<String>();
  List<List<String>> _ll(String k) => ((j[k] as List?) ?? const []).map((e) => (e as List).cast<String>()).toList();

  String get question => j['q'] as String;
  String get questionVi => j['vi'] as String;
  String? get title => _s('title');
  String? get titleVi => _s('title_vi');
  String get displayTitle => title ?? question;
  String? get qtype => _s('qtype');
  List<String> get sources => _ls('src');
  List<String> get periods => _ls('period');
  String? get forecastTitle => _s('fc_title');
  String? get forecastNote => _s('fc_note');
  String? get ask => _s('ask');
  List<String> get ideas => _ls('ideas');
  List<List<String>> get directions => _ll('dirs');
  List<List<String>> get plan => _ll('plan');
  List<List<Sentence>> get paragraphs => ((j['paras'] as List?) ?? const [])
      .map((p) => (p as List).map((s) => Sentence.fromJson(s as Map<String, dynamic>)).toList())
      .toList();
  List<String> get keywordKeys => _ls('kw');
  String? get why => _s('why');
  List<List<String>> get grammar => _ll('gram');
  List<String> get alternatives => _ls('alt');
  List<String> get mistakes => _ls('mis');
  List<String> get practice => _ls('prac');
  List<List<String>> get bullets => _ll('bullets');
  List<String>? get followUp => (j['follow'] as List?)?.cast<String>();
  String? get story => _s('story');
  String? get prep => _s('prep');
  List<String> get notes => _ls('notes');
  List<String> get altStories => _ls('altstory');
  List<String> get perspectives => _ls('persp');
  String? get frame => _s('frame');
  String? get counter => _s('counter');
  Map<String, dynamic>? get chart => j['chart'] as Map<String, dynamic>?;
  List<String> get features => _ls('feat');
  List<String> get comparisons => _ls('compare');
  String? get overview => _s('overview');
  String? get omit => _s('omit');
  String? get thesis => _s('thesis');
  List<List<String>> get bodyDevelopment => _ll('bodydev');
  List<String> get paragraphAnalysis => _ls('parans');
  int get words => (j['words'] as num?)?.toInt() ?? 0;

  String get modelText => paragraphs.map((p) => p.map((s) => s.plainEn).join(' ')).join('\n\n');
  String get modelTextVi => paragraphs.map((p) => p.map((s) => s.vi).join(' ')).join('\n\n');

  bool get isForecast => periods.isNotEmpty;
}

class LessonSummary {
  final String id;
  final LessonKind kind;
  final String topic;
  final String? title;
  final String question;
  final String questionVi;
  final String? qtype;
  final String sourceClass;
  final String periods; // comma separated
  final String? forecastTitle;
  final bool bookmarked;
  final int status; // 0 new, 1 opened, 2 completed
  const LessonSummary({
    required this.id,
    required this.kind,
    required this.topic,
    required this.title,
    required this.question,
    required this.questionVi,
    required this.qtype,
    required this.sourceClass,
    required this.periods,
    required this.forecastTitle,
    required this.bookmarked,
    required this.status,
  });

  factory LessonSummary.fromRow(Map<String, Object?> r) => LessonSummary(
    id: r['id'] as String,
    kind: LessonKind.fromCode(r['kind'] as String),
    topic: r['topic'] as String,
    title: r['title'] as String?,
    question: r['question'] as String,
    questionVi: r['question_vi'] as String,
    qtype: r['qtype'] as String?,
    sourceClass: (r['source_class'] as String?) ?? 'original',
    periods: (r['periods'] as String?) ?? '',
    forecastTitle: r['fc_title'] as String?,
    bookmarked: (r['bookmarked'] as int? ?? 0) == 1,
    status: (r['status'] as int?) ?? 0,
  );

  String get displayTitle => title ?? question;
}

class KeywordEntry {
  final String key;
  final String phrase;
  final String type;
  final String vi;
  final String en;
  final String? use;
  final List<String> collocations;
  final List<String> synonyms;
  final String? pattern;
  final String? mistake;
  final String? ipa;
  final List<String>? example; // [en, vi]
  final int? entryId;
  const KeywordEntry({
    required this.key,
    required this.phrase,
    required this.type,
    required this.vi,
    required this.en,
    this.use,
    this.collocations = const [],
    this.synonyms = const [],
    this.pattern,
    this.mistake,
    this.ipa,
    this.example,
    this.entryId,
  });

  factory KeywordEntry.fromJson(Map<String, dynamic> j) => KeywordEntry(
    key: j['key'] as String,
    phrase: j['phrase'] as String,
    type: (j['type'] as String?) ?? 'phrase',
    vi: j['vi'] as String,
    en: j['en'] as String,
    use: j['use'] as String?,
    collocations: ((j['col'] as List?) ?? const []).cast<String>(),
    synonyms: ((j['syn'] as List?) ?? const []).cast<String>(),
    pattern: j['pat'] as String?,
    mistake: j['mis'] as String?,
    ipa: j['ipa'] as String?,
    example: (j['ex'] as List?)?.cast<String>(),
    entryId: (j['entry_id'] as num?)?.toInt(),
  );

  factory KeywordEntry.fromRow(Map<String, Object?> r) {
    final j = jsonDecode(r['data'] as String) as Map<String, dynamic>;
    return KeywordEntry.fromJson(j);
  }

  static const typeLabels = {
    'word': 'Từ vựng',
    'phrase': 'Cụm từ',
    'collocation': 'Collocation',
    'idiom': 'Thành ngữ',
    'phrasal': 'Cụm động từ',
    'linking': 'Từ nối',
    'structure': 'Cấu trúc câu',
    'expression': 'Cách diễn đạt',
  };
  String get typeLabel => typeLabels[type] ?? type;
}

class TopicFamily {
  final String code;
  final String en;
  final String vi;
  final String area;
  final String icon;
  final int count;
  final int completed;
  const TopicFamily(this.code, this.en, this.vi, this.area, this.icon, {this.count = 0, this.completed = 0});
}

class LessonSource {
  final String id;
  final String name;
  final String url;
  final String cls;
  final String published;
  final String verified;
  final String rights;
  final String note;
  const LessonSource(this.id, this.name, this.url, this.cls, this.published, this.verified, this.rights, this.note);
  factory LessonSource.fromRow(Map<String, Object?> r) => LessonSource(
    r['id'] as String,
    r['name'] as String,
    (r['url'] as String?) ?? '',
    r['cls'] as String,
    (r['published'] as String?) ?? '',
    (r['verified'] as String?) ?? '',
    (r['rights'] as String?) ?? '',
    (r['note'] as String?) ?? '',
  );
}

class ForecastPeriod {
  final String code;
  final String en;
  final String vi;
  final String start;
  final String end;
  final String status;
  const ForecastPeriod(this.code, this.en, this.vi, this.start, this.end, this.status);
  factory ForecastPeriod.fromRow(Map<String, Object?> r) => ForecastPeriod(
    r['code'] as String,
    r['en'] as String,
    r['vi'] as String,
    r['start_date'] as String,
    r['end_date'] as String,
    (r['status'] as String?) ?? '',
  );
}

class ContentPackInfo {
  final String id;
  final int version;
  final String titleVi;
  final String published;
  final String origin; // bundled / imported
  final int lessons;
  final int duplicates;
  final DateTime importedAt;
  const ContentPackInfo(this.id, this.version, this.titleVi, this.published, this.origin, this.lessons, this.duplicates, this.importedAt);
  factory ContentPackInfo.fromRow(Map<String, Object?> r) => ContentPackInfo(
    r['id'] as String,
    r['version'] as int,
    r['title_vi'] as String,
    (r['published'] as String?) ?? '',
    r['origin'] as String,
    r['lessons'] as int,
    (r['duplicates'] as int?) ?? 0,
    DateTime.fromMillisecondsSinceEpoch(r['imported_at'] as int),
  );
}

class SavedPhrase {
  final String key;
  final String phrase;
  final String? meaningVi;
  final String? lessonId;
  final String area;
  final int? entryId;
  final DateTime createdAt;
  final DateTime? due;
  final int reps;
  const SavedPhrase(this.key, this.phrase, this.meaningVi, this.lessonId, this.area, this.entryId, this.createdAt, this.due, this.reps);
  factory SavedPhrase.fromRow(Map<String, Object?> r) => SavedPhrase(
    r['phrase_key'] as String,
    r['phrase'] as String,
    r['meaning_vi'] as String?,
    r['lesson_id'] as String?,
    r['area'] as String,
    r['entry_id'] as int?,
    DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
    r['due'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['due'] as int, isUtc: true),
    (r['reps'] as int?) ?? 0,
  );
}

class SpeakingSession {
  final int id;
  final String lessonId;
  final int part;
  final DateTime startedAt;
  final int prepSeconds;
  final int speakSeconds;
  final Map<String, bool> checklist;
  final String? note;
  final int? recordingId;

  /// Title or question of the lesson; for a lesson removed in a content update, the original question
  /// (from `retired_lessons`) when known, otherwise null.
  final String? lessonTitle;

  /// False when the lesson is no longer in the library (removed in a content update).
  final bool lessonAvailable;
  const SpeakingSession(
    this.id,
    this.lessonId,
    this.part,
    this.startedAt,
    this.prepSeconds,
    this.speakSeconds,
    this.checklist,
    this.note,
    this.recordingId,
    this.lessonTitle, [
    this.lessonAvailable = true,
  ]);
  factory SpeakingSession.fromRow(Map<String, Object?> r) => SpeakingSession(
    r['id'] as int,
    r['lesson_id'] as String,
    r['part'] as int,
    DateTime.fromMillisecondsSinceEpoch(r['started_at'] as int),
    (r['prep_seconds'] as int?) ?? 0,
    (r['speak_seconds'] as int?) ?? 0,
    r['checklist'] == null ? const {} : (jsonDecode(r['checklist'] as String) as Map<String, dynamic>).cast<String, bool>(),
    r['note'] as String?,
    r['recording_id'] as int?,
    r['lesson_title'] as String?,
    (r['lesson_available'] as int?) != 0,
  );
}

class Recording {
  final int id;
  final String lessonId;
  final String fileName;
  final int durationMs;
  final DateTime createdAt;

  /// Only filled by [LessonRepository.allRecordings]: see [SpeakingSession.lessonTitle].
  final String? lessonTitle;
  final bool lessonAvailable;
  const Recording(this.id, this.lessonId, this.fileName, this.durationMs, this.createdAt, [this.lessonTitle, this.lessonAvailable = true]);
  factory Recording.fromRow(Map<String, Object?> r) => Recording(
    r['id'] as int,
    r['lesson_id'] as String,
    r['file_name'] as String,
    (r['duration_ms'] as int?) ?? 0,
    DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
    r['lesson_title'] as String?,
    (r['lesson_available'] as int?) != 0,
  );
}

/// A lesson that shipped in an earlier build and was later removed from the library.
class RetiredLesson {
  final String id;
  final LessonKind kind;
  final String question;
  final String? questionVi;
  final String? title;
  final String? retiredIn;
  const RetiredLesson(this.id, this.kind, this.question, this.questionVi, this.title, this.retiredIn);
  factory RetiredLesson.fromRow(Map<String, Object?> r) => RetiredLesson(
    r['id'] as String,
    LessonKind.fromCode(r['kind'] as String),
    r['question'] as String,
    r['question_vi'] as String?,
    r['title'] as String?,
    r['retired_in'] as String?,
  );
}

/// Shown for history entries whose lesson was removed and whose original question is unknown.
const String kRetiredLessonLabel = 'Câu hỏi cũ (không còn trong thư viện)';

class WritingDraft {
  final int id;
  final String? lessonId;
  final int task;
  final String prompt;
  final String body;
  final int wordCount;
  final int elapsedSeconds;
  final String status; // draft / submitted
  final Map<String, bool> checklist;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WritingDraft({
    required this.id,
    required this.lessonId,
    required this.task,
    required this.prompt,
    required this.body,
    required this.wordCount,
    required this.elapsedSeconds,
    required this.status,
    required this.checklist,
    required this.createdAt,
    required this.updatedAt,
  });
  factory WritingDraft.fromRow(Map<String, Object?> r) => WritingDraft(
    id: r['id'] as int,
    lessonId: r['lesson_id'] as String?,
    task: r['task'] as int,
    prompt: (r['prompt'] as String?) ?? '',
    body: (r['body'] as String?) ?? '',
    wordCount: (r['word_count'] as int?) ?? 0,
    elapsedSeconds: (r['elapsed_seconds'] as int?) ?? 0,
    status: (r['status'] as String?) ?? 'draft',
    checklist: r['checklist'] == null ? const {} : (jsonDecode(r['checklist'] as String) as Map<String, dynamic>).cast<String, bool>(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
  );
}

class AreaProgress {
  final Map<LessonKind, int> total;
  final Map<LessonKind, int> completed;
  final Map<LessonKind, int> opened;
  final int bookmarks;
  final int savedPhrases;
  final int practiceSessions;
  final int recordings;
  final int drafts;
  final int submitted;
  const AreaProgress({
    required this.total,
    required this.completed,
    required this.opened,
    required this.bookmarks,
    required this.savedPhrases,
    required this.practiceSessions,
    required this.recordings,
    required this.drafts,
    required this.submitted,
  });
}
