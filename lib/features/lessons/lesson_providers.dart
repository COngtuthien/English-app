import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/lessons/lesson_models.dart';
import '../../data/lessons/lesson_repository.dart';
import '../../providers.dart';

/// Bumped after progress / bookmark / phrase / draft changes so lesson views refresh.
final lessonDataVersionProvider = StateProvider<int>((ref) => 0);

void bumpLessons(WidgetRef ref) {
  ref.read(lessonDataVersionProvider.notifier).state++;
  ref.read(dataVersionProvider.notifier).state++;
}

final lessonListProvider = FutureProvider.autoDispose.family<List<LessonSummary>, LessonFilter>((ref, f) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).lessons(f);
});

final lessonProvider = FutureProvider.autoDispose.family<Lesson?, String>((ref, id) => ref.watch(lessonRepoProvider).lesson(id));

final lessonStatusProvider = FutureProvider.autoDispose.family<int, String>((ref, id) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).status(id);
});

final lessonBookmarkProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).isBookmarked(id);
});

final lessonKeywordsProvider = FutureProvider.autoDispose.family<Map<String, KeywordEntry>, String>((ref, id) async {
  final l = await ref.watch(lessonProvider(id).future);
  if (l == null) return {};
  return ref.watch(lessonRepoProvider).keywords(l.keywordKeys);
});

final keywordProvider = FutureProvider.autoDispose.family<KeywordEntry?, String>((ref, key) => ref.watch(lessonRepoProvider).keyword(key));

final phraseSavedProvider = FutureProvider.autoDispose.family<bool, String>((ref, key) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).isPhraseSaved(key);
});

final topicFamiliesProvider = FutureProvider.autoDispose.family<List<TopicFamily>, String>((ref, area) {
  ref.watch(lessonDataVersionProvider);
  final kinds = LessonKind.values.where((k) => k.area == area).toSet();
  return ref.watch(lessonRepoProvider).topics(kinds);
});

final areaProgressProvider = FutureProvider.autoDispose.family<AreaProgress, String>((ref, area) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).progress(area);
});

final periodsProvider = FutureProvider.autoDispose<List<ForecastPeriod>>((ref) => ref.watch(lessonRepoProvider).periods());

final sourcesProvider = FutureProvider.autoDispose<List<LessonSource>>((ref) => ref.watch(lessonRepoProvider).sources());

final savedPhrasesProvider = FutureProvider.autoDispose.family<List<SavedPhrase>, String?>((ref, area) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).savedPhrases(area: area);
});

/// Due saved-phrase cards; pass an area to count only phrases saved from Speaking or Writing lessons, or null for all.
final duePhrasesProvider = FutureProvider.autoDispose.family<int, String?>((ref, area) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).duePhraseCount(area: area);
});

final draftsProvider = FutureProvider.autoDispose<List<WritingDraft>>((ref) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).drafts();
});

final speakingSessionsProvider = FutureProvider.autoDispose.family<List<SpeakingSession>, String?>((ref, lessonId) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).speakingSessions(lessonId: lessonId);
});

final recordingsProvider = FutureProvider.autoDispose.family<List<Recording>, String?>((ref, lessonId) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).recordings(lessonId: lessonId);
});

/// Every recording with its lesson title, including recordings of lessons removed in a content update.
final allRecordingsProvider = FutureProvider.autoDispose<List<Recording>>((ref) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).allRecordings();
});

final retiredLessonProvider = FutureProvider.autoDispose.family<RetiredLesson?, String>((ref, id) {
  return ref.watch(lessonRepoProvider).retiredLesson(id);
});

final packsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(lessonDataVersionProvider);
  return ref.watch(lessonRepoProvider).packs();
});

// ------------------------------------------------------------------ display preferences
enum TextMode { en, vi, bilingual, sentences }

class LessonPrefs {
  final double fontScale;
  final TextMode mode;
  const LessonPrefs({this.fontScale = 1.0, this.mode = TextMode.en});
  LessonPrefs copyWith({double? fontScale, TextMode? mode}) => LessonPrefs(fontScale: fontScale ?? this.fontScale, mode: mode ?? this.mode);
}

/// Font size and translation mode for lesson texts, persisted in user_settings (keys `lesson_*`).
class LessonPrefsNotifier extends StateNotifier<LessonPrefs> {
  final Database db;
  LessonPrefsNotifier(this.db) : super(const LessonPrefs()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await db.query('user_settings', where: "key IN ('lesson_font_scale','lesson_text_mode')");
      final m = {for (final r in rows) r['key'] as String: r['value'] as String};
      state = LessonPrefs(
        fontScale: double.tryParse(m['lesson_font_scale'] ?? '') ?? 1.0,
        mode: TextMode.values.asNameMap()[m['lesson_text_mode']] ?? TextMode.en,
      );
    } catch (_) {}
  }

  Future<void> set(LessonPrefs p) async {
    state = p;
    await db.insert('user_settings', {'key': 'lesson_font_scale', 'value': '${p.fontScale}'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('user_settings', {'key': 'lesson_text_mode', 'value': p.mode.name}, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

final lessonPrefsProvider = StateNotifierProvider<LessonPrefsNotifier, LessonPrefs>(
  (ref) => LessonPrefsNotifier(ref.watch(databaseProvider).db),
);
