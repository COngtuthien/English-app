import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../data/lessons/lesson_repository.dart';
import '../../domain/writing/writing_checker.dart';
import '../../providers.dart';
import '../lessons/chart_view.dart';
import '../lessons/lesson_providers.dart';
import '../lessons/lesson_widgets.dart';
import '../lessons/model_answer_view.dart';

/// Offline writing workspace: prompt (+ chart), countdown timer, live word count, autosaved draft,
/// planning notes, rule-based assistance, self-review checklist, model comparison and .txt export.
class WritingEditorScreen extends ConsumerStatefulWidget {
  final String? lessonId;
  final int? draftId;
  const WritingEditorScreen({super.key, this.lessonId, this.draftId});
  @override
  ConsumerState<WritingEditorScreen> createState() => _WritingEditorScreenState();
}

class _WritingEditorScreenState extends ConsumerState<WritingEditorScreen> {
  final _text = TextEditingController();
  Lesson? _lesson;
  WritingDraft? _draft;
  Timer? _ticker;
  Timer? _debounce;
  int _elapsed = 0;
  bool _running = false;
  bool _promptOpen = true;
  bool _loading = true;
  bool _dirty = false;
  DateTime? _savedAt;

  int get _task => _lesson?.kind == LessonKind.t1 ? 1 : (_draft?.task ?? 2);
  int get _limitSeconds => _task == 1 ? 20 * 60 : 40 * 60;
  int get _minWords => _task == 1 ? 150 : 250;

  late final LessonRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(lessonRepoProvider);
    _load();
    _text.addListener(_onChanged);
  }

  Future<void> _load() async {
    final repo = ref.read(lessonRepoProvider);
    Lesson? lesson;
    if (widget.lessonId != null) lesson = await repo.lesson(widget.lessonId!);
    WritingDraft? d;
    var resumed = false;
    if (widget.draftId != null) {
      d = await repo.draft(widget.draftId!);
    } else if (lesson != null) {
      final last = await repo.latestDraftFor(lesson.id);
      if (last != null && last.status == 'draft') {
        d = last;
        resumed = true;
      }
    }
    d ??= await repo.draft(
      await repo.createDraft(lessonId: lesson?.id, task: lesson?.kind == LessonKind.t1 ? 1 : 2, prompt: lesson?.question ?? ''),
    );
    if (!mounted) return;
    setState(() {
      _lesson = lesson;
      _draft = d;
      _text.text = d!.body;
      _elapsed = d.elapsedSeconds;
      _loading = false;
      _promptOpen = d.body.isEmpty;
      _dirty = false;
    });
    bumpLessons(ref);
    if (resumed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã mở lại bản nháp trước đó của đề này.')));
    }
  }

  void _onChanged() {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), _save);
    setState(() {});
  }

  Future<void> _save({String? status, Map<String, bool>? checklist}) async {
    final d = _draft;
    if (d == null) return;
    await ref.read(lessonRepoProvider).saveDraft(d.id, body: _text.text, elapsedSeconds: _elapsed, status: status, checklist: checklist);
    _dirty = false;
    if (status != null) _draft = await ref.read(lessonRepoProvider).draft(d.id);
    if (mounted) setState(() => _savedAt = DateTime.now());
  }

  void _toggleTimer() {
    if (_running) {
      _ticker?.cancel();
      setState(() => _running = false);
      _save();
      return;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed++);
      if (_elapsed == _limitSeconds) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Hết ${_limitSeconds ~/ 60} phút gợi ý cho Task $_task. Hãy hoàn thiện và kiểm tra bài.')));
      }
    });
    setState(() => _running = true);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _debounce?.cancel();
    if (_dirty && _draft != null) {
      // best-effort final save; the repository call does not need the widget
      _repo.saveDraft(_draft!.id, body: _text.text, elapsedSeconds: _elapsed);
    }
    _text.dispose();
    super.dispose();
  }

  String _mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  bool get _canSeeModel => _draft?.status == 'submitted' || wordCount(_text.text) >= (_minWords * 0.6);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Luyện viết')),
        body: const LoadingView(),
      );
    }
    final words = wordCount(_text.text);
    final cs = Theme.of(context).colorScheme;
    final left = _limitSeconds - _elapsed;
    final submitted = _draft?.status == 'submitted';
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) bumpLessons(ref);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Task $_task${submitted ? ' • đã nộp' : ''}'),
          actions: [
            IconButton(
              tooltip: 'Dàn ý & gợi ý',
              icon: const Icon(Icons.account_tree_outlined),
              onPressed: _lesson == null ? null : _showPlan,
            ),
            IconButton(tooltip: 'Kiểm tra bài (hỗ trợ viết)', icon: const Icon(Icons.fact_check_outlined), onPressed: _showChecks),
            PopupMenuButton<String>(
              onSelected: (v) {
                switch (v) {
                  case 'export':
                    _export();
                  case 'model':
                    _showModel();
                  case 'submit':
                    _submit();
                }
              },
              itemBuilder: (c) => [
                const PopupMenuItem(value: 'submit', child: Text('Nộp bài & tự đánh giá')),
                PopupMenuItem(value: 'model', enabled: _lesson != null, child: const Text('So sánh với bài mẫu')),
                const PopupMenuItem(value: 'export', child: Text('Xuất tệp .txt')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // ------------------------------------------- status bar: timer + words
            Container(
              color: writingColor.withValues(alpha: 0.07),
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _toggleTimer,
                    icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    tooltip: _running ? 'Tạm dừng' : 'Bắt đầu hẹn giờ',
                  ),
                  const SizedBox(width: 6),
                  Text(
                    left >= 0 ? _mmss(left) : '+${_mmss(-left)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: left < 0 ? AppColors.danger : (left < 300 ? AppColors.amber : cs.onSurface),
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$words / $_minWords từ',
                        style: TextStyle(fontWeight: FontWeight.w800, color: words >= _minWords ? AppColors.success : cs.onSurface),
                      ),
                      Text(
                        _savedAt == null ? 'Tự động lưu' : 'Đã lưu ${DateFormat('HH:mm:ss').format(_savedAt!)}',
                        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: (words / _minWords).clamp(0, 1).toDouble(),
              minHeight: 3,
              color: words >= _minWords ? AppColors.success : writingColor,
            ),
            // ------------------------------------------- prompt
            if (_draft!.prompt.isNotEmpty)
              Material(
                color: cs.surface,
                child: InkWell(
                  onTap: () => setState(() => _promptOpen = !_promptOpen),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            _draft!.prompt,
                            maxLines: _promptOpen ? null : 2,
                            overflow: _promptOpen ? null : TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4),
                          ),
                        ),
                        Icon(_promptOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            if (_promptOpen && _lesson?.chart != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
                child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 0), child: Task1Visual(_lesson!.chart!)),
              ),
            const Divider(height: 1),
            Expanded(
              child: TextField(
                controller: _text,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 16, height: 1.55),
                decoration: const InputDecoration(
                  hintText: 'Viết bài của bạn ở đây. Để một dòng trống giữa các đoạn văn.',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.all(16),
                ),
                onTap: () {
                  if (_promptOpen && _lesson?.chart != null) setState(() => _promptOpen = false);
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
                    onPressed: _showChecks,
                    child: const FittedBox(child: Text('Kiểm tra')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
                    onPressed: _lesson == null ? null : _showModel,
                    child: FittedBox(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!_canSeeModel) const Icon(Icons.lock_outline_rounded, size: 16),
                          if (!_canSeeModel) const SizedBox(width: 4),
                          const Text('Bài mẫu'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: writingColor),
                    onPressed: _submit,
                    icon: const Icon(Icons.task_alt_rounded, size: 18),
                    label: const Text('Nộp'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPlan() {
    final l = _lesson!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (c, s) => ListView(
          controller: s,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Gợi ý lập dàn ý', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 10),
            if (l.ask != null) Text(l.ask!, style: const TextStyle(height: 1.45)),
            if (l.overview != null) ...[const SizedBox(height: 10), LabeledStep(label: 'Overview', text: l.overview!, color: writingColor)],
            if (l.thesis != null) ...[const SizedBox(height: 10), LabeledStep(label: 'Luận điểm', text: l.thesis!, color: writingColor)],
            const SizedBox(height: 8),
            for (var i = 0; i < l.plan.length; i++)
              LabeledStep(index: i + 1, label: l.plan[i][0], text: l.plan[i][1], color: AppColors.teal),
            if (l.ideas.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Ý tưởng', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              for (final i in l.ideas) Bullet(i, color: AppColors.amber),
            ],
          ],
        ),
      ),
    );
  }

  void _showChecks() {
    final r = checkWriting(_text.text, task: _task);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (c, s) => ListView(
          controller: s,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Hỗ trợ viết (không phải chấm điểm)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 4),
            Text(
              'Kiểm tra tự động, ngoại tuyến: số từ, đoạn văn, từ lặp và một số dấu hiệu cấu trúc. Ứng dụng không ước tính band điểm.',
              style: TextStyle(fontSize: 12.5, color: Theme.of(c).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pill('${r.words} từ', color: writingColor),
                Pill('${r.paragraphs} đoạn', color: writingColor),
                Pill('${r.sentences} câu', color: writingColor),
                Pill('TB ${r.avgSentenceLength.toStringAsFixed(1)} từ/câu', color: writingColor),
              ],
            ),
            const SizedBox(height: 12),
            for (final ch in r.checks)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  switch (ch.level) {
                    CheckLevel.ok => Icons.check_circle_rounded,
                    CheckLevel.info => Icons.info_outline_rounded,
                    CheckLevel.warn => Icons.warning_amber_rounded,
                  },
                  color: switch (ch.level) {
                    CheckLevel.ok => AppColors.success,
                    CheckLevel.info => AppColors.indigo,
                    CheckLevel.warn => AppColors.amber,
                  },
                ),
                title: Text(ch.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(ch.detail),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    await _save();
    if (!mounted) return;
    final items = writingChecklist(_task);
    final checks = Map<String, bool>.of(_draft?.checklist ?? const {});
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          maxChildSize: 0.95,
          builder: (c, s) => ListView(
            controller: s,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const Text('Tự đánh giá theo 4 tiêu chí', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 4),
              Text(
                'Đánh dấu những điều bài của bạn đã làm được. Đây là bảng tự kiểm tra dựa trên tên các tiêu chí chấm chính thức, không phải điểm số.',
                style: TextStyle(fontSize: 12.5, color: Theme.of(c).colorScheme.onSurfaceVariant),
              ),
              for (final it in items)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: checks[it.$1] ?? false,
                  onChanged: (v) => setS(() => checks[it.$1] = v ?? false),
                  title: Text(it.$3, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(it.$2, style: const TextStyle(fontSize: 12)),
                ),
              const SizedBox(height: 8),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Lưu & nộp bài')),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    _ticker?.cancel();
    setState(() => _running = false);
    await _save(status: 'submitted', checklist: checks);
    if (_lesson != null) await ref.read(lessonRepoProvider).setCompleted(_lesson!.id, true);
    bumpLessons(ref);
    if (!mounted) return;
    await afterLearningActivity(ref, context);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã nộp: ${wordCount(_text.text)} từ, ${checks.values.where((v) => v).length}/${items.length} tiêu chí tự đánh giá.'),
        action: _lesson == null ? null : SnackBarAction(label: 'Xem bài mẫu', onPressed: _showModel),
      ),
    );
  }

  Future<void> _showModel() async {
    final l = _lesson;
    if (l == null) return;
    if (!_canSeeModel) {
      final go = await confirmDialog(
        context,
        title: 'Viết trước đã?',
        message:
            'Bạn nên viết ít nhất khoảng ${(_minWords * 0.6).round()} từ hoặc nộp bài trước khi xem bài mẫu, để tự so sánh hiệu quả hơn. Vẫn mở bài mẫu?',
        confirm: 'Vẫn mở',
      );
      if (!go || !mounted) return;
    }
    await _save();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _CompareScreen(lesson: l, mine: _text.text),
      ),
    );
  }

  Future<void> _export() async {
    await _save();
    final l = _lesson;
    final buf = StringBuffer()
      ..writeln('IELTS Writing Task $_task')
      ..writeln(DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()))
      ..writeln()
      ..writeln('QUESTION:')
      ..writeln(_draft?.prompt ?? '')
      ..writeln()
      ..writeln('MY ANSWER (${wordCount(_text.text)} words, ${(_elapsed / 60).floor()} min):')
      ..writeln(_text.text);
    final name = 'ielts_writing_task${_task}_${l?.id ?? 'free'}_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.txt';
    try {
      final uri = await FilePicker.saveFile(
        fileName: name,
        bytes: Uint8List.fromList(utf8.encode(buf.toString())),
        mimeType: 'text/plain',
        dialogTitle: 'Lưu bài viết',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(uri == null ? 'Đã hủy.' : 'Đã lưu $name')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Không thể lưu tệp: $e')));
    }
  }
}

class _CompareScreen extends ConsumerWidget {
  final Lesson lesson;
  final String mine;
  const _CompareScreen({required this.lesson, required this.mine});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(lessonPrefsProvider);
    final mineReport = checkWriting(mine, task: lesson.kind == LessonKind.t1 ? 1 : 2);
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('So sánh với bài mẫu'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bài của bạn'),
              Tab(text: 'Bài mẫu'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    Pill('${mineReport.words} từ', color: writingColor),
                    Pill('${mineReport.paragraphs} đoạn', color: writingColor),
                  ],
                ),
                const SizedBox(height: 12),
                SelectableText(mine.isEmpty ? '(Chưa có nội dung)' : mine, style: const TextStyle(fontSize: 15.5, height: 1.6)),
                const SizedBox(height: 16),
                Card(
                  color: AppColors.amber.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gợi ý so sánh', style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        for (final s in [
                          lesson.kind == LessonKind.t1
                              ? 'Overview của bạn có nêu cùng đặc điểm chính như bài mẫu không?'
                              : 'Luận điểm của bạn có rõ ràng như câu thesis của bài mẫu không?',
                          'Mỗi đoạn của bạn có một ý chính/câu chủ đề không?',
                          'Bạn dùng được những cụm từ nào tương tự phần từ khóa của bài mẫu?',
                          'Chọn chế độ "Từng câu" ở tab Bài mẫu để xem phân tích từng câu.',
                        ])
                          Bullet(s, color: AppColors.amber),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('${lesson.words} từ', style: TextStyle(color: cs.onSurfaceVariant)),
                const SizedBox(height: 10),
                ModelAnswerView(
                  paragraphs: lesson.paragraphs,
                  mode: prefs.mode,
                  scale: prefs.fontScale,
                  color: writingColor,
                  onKeyword: (k) => showKeywordSheet(context, k, lessonId: lesson.id, area: 'writing'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
