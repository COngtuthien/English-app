import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../data/lessons/lesson_repository.dart';
import '../../data/lessons/lesson_store.dart';
import '../../domain/srs/srs_scheduler.dart';
import '../../providers.dart';
import 'lesson_providers.dart';
import 'lesson_widgets.dart';

/// Searchable, filterable list of lessons. Query parameters:
/// kinds=P1,P2  topic=work  qtype=line  period=2026-09_12  forecast=1  bookmarked=1  title=...
class LessonListScreen extends ConsumerStatefulWidget {
  final LessonFilter initial;
  final String title;
  const LessonListScreen({super.key, required this.initial, required this.title});

  factory LessonListScreen.fromQuery(Map<String, String> q) {
    final kinds = (q['kinds'] ?? '').split(',').where((s) => s.isNotEmpty).map(LessonKind.fromCode).toSet();
    return LessonListScreen(
      title: q['title'] ?? 'Bài học',
      initial: LessonFilter(
        kinds: kinds,
        topic: q['topic'],
        qtype: q['qtype'],
        period: q['period'],
        forecastOnly: q['forecast'] == '1',
        bookmarkedOnly: q['bookmarked'] == '1',
      ),
    );
  }

  @override
  ConsumerState<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends ConsumerState<LessonListScreen> {
  late LessonFilter _f = widget.initial;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _area => _f.kinds.isEmpty ? 'speaking' : _f.kinds.first.area;

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(lessonListProvider(_f));
    final topics = ref.watch(topicFamiliesProvider(_area)).valueOrNull ?? const [];
    final color = areaColor(_area);
    final qtypes = <String>{
      if (_f.kinds.length == 1)
        ...switch (_f.kinds.first) {
          LessonKind.p3 => const ['opinion', 'compare', 'cause', 'solution', 'predict', 'evaluate', 'explain', 'hypothetical'],
          LessonKind.t1 => const ['line', 'bar', 'pie', 'table', 'mixed', 'process', 'map', 'multi'],
          LessonKind.t2 => const ['opinion', 'discuss', 'advdis', 'problem', 'cause', 'twopart', 'posneg', 'mixed'],
          _ => const <String>[],
        },
    };
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Tìm câu hỏi (Anh hoặc Việt)…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _f.query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() => _f = _f.copyWith(query: ''));
                        },
                      ),
              ),
              onChanged: (v) => setState(() => _f = _f.copyWith(query: v)),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Đã lưu', _f.bookmarkedOnly, () => setState(() => _f = _f.copyWith(bookmarkedOnly: !_f.bookmarkedOnly)), color),
                _chip(
                  'Chưa học',
                  _f.status == 0,
                  () => setState(() => _f = _f.status == 0 ? _f.copyWith(clearStatus: true) : _f.copyWith(status: 0)),
                  color,
                ),
                _chip(
                  'Đã xong',
                  _f.status == 2,
                  () => setState(() => _f = _f.status == 2 ? _f.copyWith(clearStatus: true) : _f.copyWith(status: 2)),
                  color,
                ),
                if (topics.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.category_outlined, size: 18),
                      label: Text(_f.topic == null ? 'Chủ đề' : (topics.where((t) => t.code == _f.topic).firstOrNull?.en ?? _f.topic!)),
                      onPressed: () => _pickTopic(topics),
                    ),
                  ),
                for (final q in qtypes)
                  _chip(
                    qtypeLabel(_f.kinds.first, q),
                    _f.qtype == q,
                    () => setState(() => _f = _f.qtype == q ? _f.copyWith(clearQtype: true) : _f.copyWith(qtype: q)),
                    color,
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<LessonSummary>>(
              list,
              builder: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.inbox_rounded,
                    title: 'Không có bài phù hợp',
                    message: _f == widget.initial ? 'Mục này chưa có bài học.' : 'Hãy bỏ bớt bộ lọc hoặc đổi từ khóa tìm kiếm.',
                  );
                }
                final done = items.where((l) => l.status == 2).length;
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length + 1,
                  itemBuilder: (c, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 4),
                        child: Text(
                          '${items.length} bài • $done đã hoàn thành',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
                        ),
                      );
                    }
                    return LessonTile(items[i - 1]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, Color color) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: FilterChip(label: Text(label), selected: selected, onSelected: (_) => onTap(), selectedColor: color.withValues(alpha: 0.18)),
  );

  Future<void> _pickTopic(List<TopicFamily> topics) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (c, s) => ListView(
          controller: s,
          children: [
            ListTile(leading: const Icon(Icons.clear_all_rounded), title: const Text('Tất cả chủ đề'), onTap: () => Navigator.pop(c, '')),
            for (final t in topics)
              ListTile(
                leading: Icon(topicIcon(t.icon)),
                title: Text('${t.en} · ${t.vi}'),
                trailing: Text('${t.count}'),
                selected: t.code == _f.topic,
                onTap: () => Navigator.pop(c, t.code),
              ),
          ],
        ),
      ),
    );
    if (code == null) return;
    setState(() => _f = code.isEmpty ? _f.copyWith(clearTopic: true) : _f.copyWith(topic: code));
  }
}

/// Topic families grid for one area.
class LessonTopicsScreen extends ConsumerWidget {
  final String area;
  const LessonTopicsScreen({super.key, required this.area});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(topicFamiliesProvider(area));
    final color = areaColor(area);
    final kinds = area == 'speaking' ? 'P1,P2,P3' : 'T1,T2';
    return Scaffold(
      appBar: AppBar(title: Text(area == 'speaking' ? 'Chủ đề Speaking' : 'Thư viện chủ đề Writing')),
      body: AsyncView<List<TopicFamily>>(
        topics,
        builder: (list) => list.isEmpty
            ? const EmptyState(icon: Icons.category_outlined, title: 'Chưa có chủ đề', message: '')
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final t = list[i];
                  return HubTile(
                    title: t.en,
                    subtitle: t.vi,
                    icon: topicIcon(t.icon),
                    color: color,
                    badge: '${t.completed}/${t.count}',
                    onTap: () => context.push(
                      Uri(path: '/lessons', queryParameters: {'kinds': kinds, 'topic': t.code, 'title': '${t.en} · ${t.vi}'}).toString(),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

/// Forecast & recent topics for an area, grouped by period.
class ForecastScreen extends ConsumerStatefulWidget {
  final String area;
  const ForecastScreen({super.key, required this.area});
  @override
  ConsumerState<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends ConsumerState<ForecastScreen> {
  String? _period;
  LessonKind? _kind;

  @override
  Widget build(BuildContext context) {
    final periods = ref.watch(periodsProvider).valueOrNull ?? const [];
    final kinds = LessonKind.values.where((k) => k.area == widget.area).toSet();
    final counts = ref.watch(_periodCountsProvider(widget.area)).valueOrNull ?? const {};
    final visible = periods.where((p) => (counts[p.code] ?? 0) > 0).toList();
    final period = _period ?? (visible.isEmpty ? null : visible.first.code);
    final filter = LessonFilter(kinds: _kind == null ? kinds : {_kind!}, forecastOnly: true, period: period);
    final list = ref.watch(lessonListProvider(filter));
    final color = areaColor(widget.area);
    final sel = periods.where((p) => p.code == period).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(widget.area == 'speaking' ? 'Dự đoán & đề gần đây' : 'Xu hướng đề Writing')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const ForecastDisclaimer(),
          const SizedBox(height: 6),
          if (visible.isEmpty)
            const EmptyState(icon: Icons.event_busy_rounded, title: 'Chưa có bài dự đoán', message: 'Gói dự đoán chưa được cài đặt.')
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final p in visible)
                  ChoiceChip(
                    label: Text('${p.vi} (${counts[p.code]})'),
                    selected: p.code == period,
                    selectedColor: color.withValues(alpha: 0.2),
                    onSelected: (_) => setState(() => _period = p.code),
                  ),
              ],
            ),
            if (sel != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '${sel.status}\nKhoảng thời gian: ${sel.start} → ${sel.end}',
                  style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(label: const Text('Tất cả'), selected: _kind == null, onSelected: (_) => setState(() => _kind = null)),
                for (final k in kinds)
                  ChoiceChip(label: Text(k.shortLabel), selected: _kind == k, onSelected: (_) => setState(() => _kind = k)),
              ],
            ),
            const SizedBox(height: 8),
            list.when(
              data: (items) => Column(
                children: [
                  if (items.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Không có bài cho bộ lọc này.')),
                  for (final l in items) LessonTile(l),
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => ErrorView(e),
            ),
            const SectionHeader('Nguồn tham khảo & ngày kiểm tra'),
            const _SourceList(),
          ],
        ],
      ),
    );
  }
}

final _periodCountsProvider = FutureProvider.autoDispose.family<Map<String, int>, String>(
  (ref, area) => ref.watch(lessonRepoProvider).periodCounts(area),
);

class _SourceList extends ConsumerWidget {
  const _SourceList();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(sourcesProvider).valueOrNull ?? const [];
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final s in sources.where((s) => s.cls == 'reported' || s.cls == 'prediction'))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SourceBadge(s.cls),
                  const SizedBox(height: 6),
                  Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(s.note, style: const TextStyle(fontSize: 13, height: 1.4)),
                  const SizedBox(height: 4),
                  Text(
                    'Đăng/cập nhật: ${s.published} • Đã kiểm tra: ${s.verified}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  Text('Quyền sử dụng: ${s.rights}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  if (s.url.isNotEmpty) SelectableText(s.url, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Saved phrases (from Speaking & Writing keywords) + entry to the review session.
class SavedPhrasesScreen extends ConsumerWidget {
  final String? area;
  const SavedPhrasesScreen({super.key, this.area});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(savedPhrasesProvider(area));
    // The review session covers every saved phrase, so the due count here is global too.
    final due = ref.watch(duePhrasesProvider(null)).valueOrNull ?? 0;
    final color = area == null ? AppColors.indigo : areaColor(area!);
    return Scaffold(
      appBar: AppBar(title: const Text('Cụm từ đã lưu')),
      body: AsyncView<List<SavedPhrase>>(
        list,
        builder: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'Chưa lưu cụm từ nào',
              message: 'Trong bài mẫu, chạm vào cụm từ được tô màu rồi chọn "Lưu vào từ vựng & flashcard".',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Card(
                color: color.withValues(alpha: 0.08),
                child: ListTile(
                  leading: Icon(Icons.style_rounded, color: color),
                  title: Text('Ôn tập cụm từ ($due đến hạn)', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Flashcard + lặp lại ngắt quãng (FSRS) như từ vựng'),
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () => context.push('/phrases/review'),
                ),
              ),
              const SizedBox(height: 8),
              for (final p in items)
                Card(
                  child: ListTile(
                    title: Text(p.phrase, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${p.meaningVi ?? ''}\n${p.area == 'speaking' ? 'Speaking' : 'Writing'}${p.entryId != null ? ' • có trong từ điển' : ''}'
                      '${p.due != null && p.reps > 0 ? ' • ôn lại: ${DateFormat('dd/MM').format(p.due!.toLocal())}' : ''}',
                    ),
                    isThreeLine: true,
                    onTap: () => showKeywordSheet(context, p.key, lessonId: p.lessonId, area: p.area),
                    trailing: SpeakButton(p.phrase, size: 20),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Flashcard review of saved phrases with FSRS grading.
class PhraseReviewScreen extends ConsumerStatefulWidget {
  const PhraseReviewScreen({super.key});
  @override
  ConsumerState<PhraseReviewScreen> createState() => _PhraseReviewScreenState();
}

class _PhraseReviewScreenState extends ConsumerState<PhraseReviewScreen> {
  List<SavedPhrase>? _items;
  int _i = 0;
  bool _flipped = false;
  KeywordEntry? _entry;
  int _done = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await ref.read(lessonRepoProvider).phrasesForReview(limit: 20);
    if (!mounted) return;
    setState(() => _items = items);
    _loadEntry();
  }

  Future<void> _loadEntry() async {
    final items = _items;
    if (items == null || _i >= items.length) return;
    final e = await ref.read(lessonRepoProvider).keyword(items[_i].key);
    if (mounted) setState(() => _entry = e);
  }

  Future<void> _grade(Grade g) async {
    final items = _items!;
    await ref.read(lessonRepoProvider).reviewPhrase(items[_i].key, g);
    _done++;
    setState(() {
      _i++;
      _flipped = false;
      _entry = null;
    });
    _loadEntry();
    if (_i >= items.length && mounted) {
      bumpLessons(ref);
      await afterLearningActivity(ref, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ôn tập cụm từ')),
      body: items == null
          ? const LoadingView()
          : items.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_rounded,
              title: 'Chưa có cụm từ để ôn',
              message: 'Hãy lưu cụm từ từ các bài mẫu Speaking/Writing.',
            )
          : _i >= items.length
          ? EmptyState(
              icon: Icons.celebration_rounded,
              title: 'Hoàn thành!',
              message: 'Bạn đã ôn $_done cụm từ. Lịch ôn tiếp theo được tính bằng FSRS.',
              actionLabel: 'Xong',
              onAction: () => context.pop(),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  RoundedProgress(value: _i / items.length),
                  const SizedBox(height: 6),
                  Text('${_i + 1}/${items.length}'),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _flipped = true),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    items[_i].phrase,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  SpeakButton(items[_i].phrase),
                                  if (!_flipped)
                                    Text('Nhớ nghĩa và một câu ví dụ, rồi chạm để lật thẻ', style: TextStyle(color: cs.onSurfaceVariant))
                                  else ...[
                                    const Divider(height: 28),
                                    Text(
                                      items[_i].meaningVi ?? _entry?.vi ?? '',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                                    ),
                                    if (_entry != null) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        _entry!.en,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: cs.onSurfaceVariant),
                                      ),
                                      if (_entry!.example != null) ...[
                                        const SizedBox(height: 12),
                                        Text(
                                          _entry!.example![0],
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontStyle: FontStyle.italic),
                                        ),
                                        Text(
                                          _entry!.example![1],
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: cs.onSurfaceVariant),
                                        ),
                                      ],
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_flipped)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: () => setState(() => _flipped = true), child: const Text('Hiện đáp án')),
                    )
                  else
                    Row(
                      children: [
                        for (final g in Grade.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: FilledButton.tonal(
                                style: FilledButton.styleFrom(
                                  backgroundColor: switch (g) {
                                    Grade.again => AppColors.dangerSoft,
                                    Grade.hard => AppColors.amber.withValues(alpha: 0.2),
                                    Grade.good => AppColors.successSoft,
                                    Grade.easy => AppColors.indigo.withValues(alpha: 0.15),
                                  },
                                  foregroundColor: Colors.black87,
                                ),
                                onPressed: () => _grade(g),
                                child: Text(g.labelVi),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}

/// Learning progress for Speaking or Writing.
class LessonProgressScreen extends ConsumerWidget {
  final String area;
  const LessonProgressScreen({super.key, required this.area});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(areaProgressProvider(area));
    final color = areaColor(area);
    return Scaffold(
      appBar: AppBar(title: Text(area == 'speaking' ? 'Tiến độ Speaking' : 'Tiến độ Writing')),
      body: AsyncView<AreaProgress>(
        p,
        builder: (s) {
          final kinds = LessonKind.values.where((k) => k.area == area);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              for (final k in kinds)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(k.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Text(
                              '${s.completed[k] ?? 0}/${s.total[k] ?? 0}',
                              style: TextStyle(color: color, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        RoundedProgress(value: (s.total[k] ?? 0) == 0 ? 0 : (s.completed[k] ?? 0) / s.total[k]!),
                        const SizedBox(height: 4),
                        Text(
                          'Đã mở ${s.opened[k] ?? 0} bài • hoàn thành ${s.completed[k] ?? 0} bài',
                          style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: StatTile(label: 'Câu hỏi đã lưu', value: '${s.bookmarks}', icon: Icons.bookmark_rounded, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(label: 'Cụm từ đã lưu', value: '${s.savedPhrases}', icon: Icons.style_rounded, color: AppColors.teal),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (area == 'speaking') ...[
                    Expanded(
                      child: StatTile(
                        label: 'Lượt luyện nói',
                        value: '${s.practiceSessions}',
                        icon: Icons.mic_rounded,
                        color: AppColors.amber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        label: 'Bản ghi âm',
                        value: '${s.recordings}',
                        icon: Icons.graphic_eq_rounded,
                        color: AppColors.indigo,
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: StatTile(label: 'Bài nháp', value: '${s.drafts}', icon: Icons.edit_document, color: AppColors.amber),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(label: 'Bài đã nộp', value: '${s.submitted}', icon: Icons.task_alt_rounded, color: AppColors.indigo),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push(area == 'speaking' ? '/speaking/history' : '/writing/drafts'),
                icon: const Icon(Icons.history_rounded),
                label: Text(area == 'speaking' ? 'Lịch sử luyện nói & bản ghi âm' : 'Bài viết của tôi'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Installed content packs + offline import of a pack file.
class ContentPacksScreen extends ConsumerWidget {
  const ContentPacksScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs = ref.watch(packsProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Gói nội dung bài học')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _import(context, ref),
        icon: const Icon(Icons.file_open_rounded),
        label: const Text('Nhập gói (.json)'),
      ),
      body: AsyncView<List<ContentPackInfo>>(
        packs,
        builder: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Card(
              color: cs.primary.withValues(alpha: 0.06),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Bài học được lưu ngoại tuyến trong máy. Ứng dụng không tự tải nội dung từ Internet: gói mới đến từ bản cập nhật '
                  'ứng dụng hoặc từ tệp gói (.json) bạn tự nhập. Khi nhập, tệp được kiểm tra định dạng và mã kiểm tra; câu hỏi trùng '
                  'với bài đã có sẽ được bỏ qua. Tiến độ học không bị ảnh hưởng.',
                  style: TextStyle(height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final p in list)
              Card(
                child: ListTile(
                  leading: Icon(p.origin == 'bundled' ? Icons.inventory_2_outlined : Icons.file_download_done_rounded),
                  title: Text(p.titleVi, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    'Mã: ${p.id} • phiên bản ${p.version}\n'
                    '${p.lessons} bài${p.duplicates > 0 ? ' • ${p.duplicates} bài trùng đã bỏ qua' : ''} • phát hành ${p.published}\n'
                    '${p.origin == 'bundled' ? 'Đi kèm ứng dụng' : 'Đã nhập'} lúc ${DateFormat('dd/MM/yyyy HH:mm').format(p.importedAt)}',
                  ),
                  isThreeLine: true,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final file = await FilePicker.pickFile(dialogTitle: 'Chọn gói bài học (.json)', type: FileType.any);
    if (file == null || !context.mounted) return;
    final Uint8List bytes = await file.readAsBytes();
    if (!context.mounted) return;
    try {
      final r = await ref.read(contentSyncProvider).importUserPack(bytes);
      bumpLessons(ref);
      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Nhập gói bài học'),
          content: Text(
            r.skipped
                ? 'Gói "${r.packId}" phiên bản ${r.version} (hoặc mới hơn) đã được cài đặt. Không có thay đổi.'
                : 'Đã nhập gói "${r.packId}" v${r.version}: ${r.added} bài mới, ${r.duplicates} bài trùng đã bỏ qua, ${r.keywords} từ khóa.',
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
    } on PackException catch (e) {
      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Không thể nhập gói'),
          content: Text(e.messageVi),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
    }
  }
}
