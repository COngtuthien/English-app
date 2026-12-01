import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../providers.dart';
import 'chart_view.dart';
import 'lesson_providers.dart';
import 'lesson_widgets.dart';
import 'model_answer_view.dart';

class LessonDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const LessonDetailScreen({super.key, required this.id});
  @override
  ConsumerState<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends ConsumerState<LessonDetailScreen> {
  bool _showQuestionVi = false;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(lessonRepoProvider).markOpened(widget.id);
      if (mounted) ref.read(lessonDataVersionProvider.notifier).state++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = ref.watch(lessonProvider(widget.id));
    final bookmarked = ref.watch(lessonBookmarkProvider(widget.id)).valueOrNull ?? false;
    final status = ref.watch(lessonStatusProvider(widget.id)).valueOrNull ?? 0;
    final prefs = ref.watch(lessonPrefsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.valueOrNull?.kind.label ?? 'Bài học'),
        actions: [
          IconButton(
            tooltip: bookmarked ? 'Bỏ lưu câu hỏi' : 'Lưu câu hỏi',
            icon: Icon(bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () async {
              await ref.read(lessonRepoProvider).toggleBookmark(widget.id);
              bumpLessons(ref);
            },
          ),
          IconButton(
            tooltip: 'Cỡ chữ & chế độ hiển thị',
            icon: const Icon(Icons.text_fields_rounded),
            onPressed: () => showLessonDisplaySheet(context),
          ),
        ],
      ),
      body: AsyncView<Lesson?>(
        lesson,
        builder: (l) {
          if (l == null) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Không tìm thấy bài học',
              message: 'Bài học này không còn trong gói nội dung.',
            );
          }
          return _body(context, l, prefs);
        },
      ),
      bottomNavigationBar: lesson.valueOrNull == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ref.read(lessonRepoProvider).setCompleted(widget.id, status != 2);
                          bumpLessons(ref);
                        },
                        icon: Icon(status == 2 ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                        label: Text(status == 2 ? 'Đã hoàn thành' : 'Đánh dấu hoàn thành'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: areaColor(lesson.valueOrNull!.kind.area)),
                        onPressed: () => _practice(context, lesson.valueOrNull!),
                        icon: Icon(lesson.valueOrNull!.kind.isSpeaking ? Icons.mic_rounded : Icons.edit_note_rounded),
                        label: Text(lesson.valueOrNull!.kind.isSpeaking ? 'Luyện nói' : 'Luyện viết'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _practice(BuildContext context, Lesson l) {
    if (l.kind.isSpeaking) {
      context.push('/speaking/practice/${l.id}');
    } else {
      context.push('/writing/editor?lesson=${l.id}');
    }
  }

  void _openKeyword(String key, Lesson l) => showKeywordSheet(context, key, lessonId: l.id, area: l.kind.area);

  Widget _body(BuildContext context, Lesson l, LessonPrefs prefs) {
    final color = areaColor(l.kind.area);
    final sc = prefs.fontScale;
    final cs = Theme.of(context).colorScheme;
    final topic = ref.watch(_topicProvider(l.topic)).valueOrNull;
    final kws = ref.watch(lessonKeywordsProvider(l.id)).valueOrNull ?? const {};
    final showVi = _showQuestionVi || prefs.mode == TextMode.vi || prefs.mode == TextMode.bilingual;
    final t = TextStyle(fontSize: 14.5 * sc, height: 1.5);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // ------------------------------------------------ question card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: l.kind.isSpeaking ? const [speakingColor, speakingDeep] : const [writingColor, writingDeep],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _whitePill(l.kind.shortLabel),
                  if (topic != null) _whitePill('${topic.en} · ${topic.vi}'),
                  if (l.qtype != null) _whitePill(qtypeLabel(l.kind, l.qtype)),
                ],
              ),
              if (l.title != null) ...[
                const SizedBox(height: 10),
                Text(
                  l.title!,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w700, fontSize: 14 * sc),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SelectableText(
                      l.question,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (l.kind == LessonKind.t1 || l.kind == LessonKind.t2 ? 16 : 19) * sc,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  SpeakButton(l.question, color: Colors.white),
                ],
              ),
              if (l.bullets.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'You should say:',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontStyle: FontStyle.italic),
                ),
                for (final b in l.bullets)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ${b[0]}',
                          style: TextStyle(color: Colors.white, fontSize: 15 * sc, fontWeight: FontWeight.w600),
                        ),
                        if (showVi)
                          Text(
                            '   ${b[1]}',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13.5 * sc),
                          ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              if (showVi)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    l.questionVi,
                    style: TextStyle(color: Colors.white, fontSize: 14.5 * sc, height: 1.45),
                  ),
                ),
              if (prefs.mode == TextMode.en)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => setState(() => _showQuestionVi = !_showQuestionVi),
                    icon: Icon(_showQuestionVi ? Icons.visibility_off_rounded : Icons.translate_rounded, size: 18),
                    label: Text(_showQuestionVi ? 'Ẩn bản dịch' : 'Xem bản dịch tiếng Việt'),
                  ),
                ),
              if (l.followUp != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Câu hỏi nối tiếp: ${l.followUp![0]}${showVi ? '\n${l.followUp![1]}' : ''}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13.5 * sc, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (l.isForecast) _ForecastInfo(lesson: l),
        if (l.chart != null)
          Card(
            child: Padding(padding: const EdgeInsets.fromLTRB(12, 14, 12, 4), child: Task1Visual(l.chart!)),
          ),
        const SizedBox(height: 4),
        // ------------------------------------------------ understand
        ExpandSection(
          title: l.kind.isSpeaking ? 'Hiểu câu hỏi' : 'Phân tích đề',
          icon: Icons.manage_search_rounded,
          color: color,
          initiallyExpanded: true,
          children: [
            if (l.ask != null) Text(l.ask!, style: t),
            if (l.features.isNotEmpty) ...[
              _sub('Đặc điểm chính cần nêu'),
              for (final f in l.features) Bullet(f, icon: Icons.star_rounded, color: color, scale: sc),
            ],
            if (l.comparisons.isNotEmpty) ...[
              _sub('So sánh quan trọng'),
              for (final f in l.comparisons) Bullet(f, icon: Icons.compare_arrows_rounded, color: color, scale: sc),
            ],
            if (l.overview != null) ...[_sub('Lập kế hoạch overview'), Text(l.overview!, style: t)],
            if (l.omit != null) ...[_sub('Thông tin nên lược bỏ'), Text(l.omit!, style: t)],
          ],
        ),
        // ------------------------------------------------ brainstorm
        ExpandSection(
          title: 'Lên ý tưởng (brainstorm)',
          icon: Icons.lightbulb_outline_rounded,
          color: AppColors.amber,
          children: [
            for (final i in l.ideas) Bullet(i, color: AppColors.amber, scale: sc),
            if (l.directions.isNotEmpty) ...[
              _sub(l.kind == LessonKind.t2 ? 'Các hướng lập luận' : 'Các hướng trả lời'),
              for (final d in l.directions)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d[0],
                        style: TextStyle(fontWeight: FontWeight.w700, color: color),
                      ),
                      const SizedBox(height: 2),
                      Text(d[1], style: t.copyWith(fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
            ],
            if (l.perspectives.isNotEmpty) ...[
              _sub('Các góc nhìn khác nhau'),
              for (final p in l.perspectives) Bullet(p, icon: Icons.visibility_outlined, color: color, scale: sc),
            ],
            if (l.story != null) ...[_sub('Gợi ý câu chuyện / ví dụ'), Text(l.story!, style: t)],
            if (l.counter != null) ...[_sub('Phản biện có thể gặp'), Text(l.counter!, style: t)],
            if (l.thesis != null) ...[_sub('Xây dựng luận điểm (thesis)'), Text(l.thesis!, style: t)],
          ],
        ),
        // ------------------------------------------------ outline
        ExpandSection(
          title: l.kind == LessonKind.p2 ? 'Chuẩn bị 1 phút & dàn ý' : 'Dàn ý gợi ý',
          icon: Icons.account_tree_outlined,
          color: AppColors.teal,
          children: [
            if (l.frame != null) ...[
              Pill('Khung trả lời: ${l.frame}', color: AppColors.teal, icon: Icons.route_rounded),
              const SizedBox(height: 10),
            ],
            if (l.prep != null) ...[Text(l.prep!, style: t), const SizedBox(height: 10)],
            if (l.notes.isNotEmpty) ...[
              _sub('Ghi chú từ khóa (như trên giấy nháp)'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.amber.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final n in l.notes) Text('✎ $n', style: t.copyWith(fontWeight: FontWeight.w600))],
                ),
              ),
              const SizedBox(height: 10),
            ],
            for (var i = 0; i < l.plan.length; i++)
              LabeledStep(index: i + 1, label: l.plan[i][0], text: l.plan[i][1], color: AppColors.teal, scale: sc),
            if (l.bodyDevelopment.isNotEmpty) ...[
              _sub('Phát triển từng đoạn thân bài'),
              for (final b in l.bodyDevelopment) _BodyDevCard(b: b, color: color, scale: sc),
            ],
          ],
        ),
        // ------------------------------------------------ model answer
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_stories_rounded, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.kind.isSpeaking ? 'Câu trả lời mẫu' : 'Bài viết mẫu',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    Text('${l.words} từ', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5)),
                    if (_revealed) SpeakButton(l.modelText, size: 22),
                  ],
                ),
                const SizedBox(height: 10),
                if (!_revealed) ...[
                  Text(
                    l.kind.isSpeaking
                        ? 'Hãy tự trả lời thành tiếng trước (dùng ý tưởng và dàn ý ở trên), sau đó mở câu trả lời mẫu để so sánh.'
                        : 'Hãy tự lập dàn ý hoặc viết bài trước, sau đó mở bài mẫu để so sánh.',
                    style: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(() => _revealed = true),
                    icon: const Icon(Icons.visibility_rounded),
                    label: const Text('Hiện bài mẫu'),
                  ),
                ] else ...[
                  _ModeSelector(prefs: prefs),
                  const SizedBox(height: 12),
                  ModelAnswerView(
                    paragraphs: l.paragraphs,
                    mode: prefs.mode,
                    scale: sc,
                    color: color,
                    onKeyword: (k) => _openKeyword(k, l),
                  ),
                  Text(
                    'Bài mẫu do ứng dụng biên soạn, minh họa các đặc điểm của câu trả lời band 7–8; không phải điểm số chính thức.',
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // ------------------------------------------------ keywords
        if (kws.isNotEmpty)
          ExpandSection(
            title: 'Từ khóa & cụm từ (${kws.length})',
            icon: Icons.highlight_rounded,
            color: color,
            initiallyExpanded: _revealed,
            children: [
              for (final k in l.keywordKeys.map((k) => kws[k]).whereType<KeywordEntry>())
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openKeyword(k.key, l),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: k.phrase,
                                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                                ),
                                TextSpan(text: '  –  ${k.vi}'),
                              ],
                            ),
                            style: TextStyle(fontSize: 14.5 * sc, height: 1.35),
                          ),
                        ),
                        _SaveMini(k: k, area: l.kind.area, lessonId: l.id),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        // ------------------------------------------------ grammar
        if (l.grammar.isNotEmpty)
          ExpandSection(
            title: 'Ngữ pháp & cấu trúc câu',
            icon: Icons.architecture_rounded,
            color: const Color(0xFF6366F1),
            children: [
              for (final g in l.grammar)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g[0],
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5 * sc),
                      ),
                      const SizedBox(height: 4),
                      Text(g[1], style: t),
                      if (g.length > 2 && g[2].isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Ví dụ: ${g[2]}',
                          style: t.copyWith(fontStyle: FontStyle.italic, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        // ------------------------------------------------ why it works
        if (l.why != null)
          ExpandSection(
            title: l.kind.isSpeaking ? 'Vì sao câu trả lời hiệu quả' : 'Phân tích bài mẫu',
            icon: Icons.psychology_alt_outlined,
            color: AppColors.success,
            children: [
              Text(l.why!, style: t),
              if (l.paragraphAnalysis.isNotEmpty) ...[
                _sub('Vai trò của từng đoạn'),
                for (var i = 0; i < l.paragraphAnalysis.length; i++)
                  LabeledStep(index: i + 1, label: '', text: l.paragraphAnalysis[i], color: AppColors.success, scale: sc),
              ],
              if (l.kind == LessonKind.t1 || l.kind == LessonKind.t2) ...[
                const SizedBox(height: 6),
                Text(
                  'Mẹo: chọn chế độ "Từng câu" ở phần bài mẫu để xem phân tích chi tiết từng câu.',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                ),
              ],
            ],
          ),
        if (l.alternatives.isNotEmpty || l.altStories.isNotEmpty)
          ExpandSection(
            title: 'Cách diễn đạt & hướng khác',
            icon: Icons.alt_route_rounded,
            color: const Color(0xFFEC4899),
            children: [
              for (final a in l.alternatives)
                Bullet(a.replaceAll('=>', '→'), icon: Icons.swap_horiz_rounded, color: const Color(0xFFEC4899), scale: sc),
              if (l.altStories.isNotEmpty) ...[
                _sub('Câu chuyện / ví dụ thay thế'),
                for (final a in l.altStories) Bullet(a, color: const Color(0xFFEC4899), scale: sc),
              ],
            ],
          ),
        if (l.mistakes.isNotEmpty)
          ExpandSection(
            title: 'Lỗi thường gặp',
            icon: Icons.report_gmailerrorred_rounded,
            color: AppColors.danger,
            children: [for (final m in l.mistakes) Bullet(m, icon: Icons.close_rounded, color: AppColors.danger, scale: sc)],
          ),
        ExpandSection(
          title: 'Tự luyện tập',
          icon: Icons.fitness_center_rounded,
          color: color,
          children: [
            for (final p in l.practice) Bullet(p, icon: Icons.task_alt_rounded, color: color, scale: sc),
            const SizedBox(height: 6),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: () => _practice(context, l),
              icon: Icon(l.kind.isSpeaking ? Icons.mic_rounded : Icons.edit_note_rounded),
              label: Text(l.kind.isSpeaking ? 'Luyện nói: hẹn giờ & ghi âm' : 'Mở trình soạn bài viết'),
            ),
          ],
        ),
        _SourcesFooter(lesson: l),
      ],
    );
  }

  Widget _sub(String s) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 6),
    child: Text(s, style: const TextStyle(fontWeight: FontWeight.w800)),
  );

  Widget _whitePill(String s) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
    child: Text(
      s,
      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

final _topicProvider = FutureProvider.autoDispose.family<TopicFamily?, String>((ref, code) => ref.watch(lessonRepoProvider).topic(code));

class _BodyDevCard extends StatelessWidget {
  final List<String> b;
  final Color color;
  final double scale;
  const _BodyDevCard({required this.b, required this.color, required this.scale});
  @override
  Widget build(BuildContext context) {
    const labels = ['Câu chủ đề', 'Ý chính', 'Giải thích', 'Ví dụ', 'Liên hệ với luận điểm'];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            b[0],
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 6),
          for (var i = 1; i < b.length && i <= labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${labels[i - 1]}: ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: b[i],
                      style: i == 1 ? const TextStyle(fontStyle: FontStyle.italic) : null,
                    ),
                  ],
                ),
                style: TextStyle(fontSize: 14 * scale, height: 1.45),
              ),
            ),
        ],
      ),
    );
  }
}

class _SaveMini extends ConsumerWidget {
  final KeywordEntry k;
  final String area;
  final String lessonId;
  const _SaveMini({required this.k, required this.area, required this.lessonId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(phraseSavedProvider(k.key)).valueOrNull ?? false;
    return IconButton(
      tooltip: saved ? 'Đã lưu' : 'Lưu để ôn tập',
      visualDensity: VisualDensity.compact,
      icon: Icon(saved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined, color: saved ? AppColors.success : null),
      onPressed: () async {
        final repo = ref.read(lessonRepoProvider);
        saved ? await repo.removePhrase(k.key) : await repo.savePhrase(k, area: area, lessonId: lessonId);
        bumpLessons(ref);
      },
    );
  }
}

class _ModeSelector extends ConsumerWidget {
  final LessonPrefs prefs;
  const _ModeSelector({required this.prefs});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<TextMode>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: const [
          ButtonSegment(value: TextMode.en, label: Text('Tiếng Anh')),
          ButtonSegment(value: TextMode.vi, label: Text('Tiếng Việt')),
          ButtonSegment(value: TextMode.bilingual, label: Text('Song ngữ')),
          ButtonSegment(value: TextMode.sentences, label: Text('Từng câu')),
        ],
        selected: {prefs.mode},
        onSelectionChanged: (s) => ref.read(lessonPrefsProvider.notifier).set(prefs.copyWith(mode: s.first)),
      ),
    );
  }
}

/// Font size + translation mode sheet.
Future<void> showLessonDisplaySheet(BuildContext context) => showModalBottomSheet(
  context: context,
  showDragHandle: true,
  builder: (c) => Consumer(
    builder: (c, ref, _) {
      final p = ref.watch(lessonPrefsProvider);
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cỡ chữ bài học', style: TextStyle(fontWeight: FontWeight.w800)),
            Row(
              children: [
                const Text('A', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: p.fontScale,
                    min: 0.85,
                    max: 1.45,
                    divisions: 6,
                    label: '${(p.fontScale * 100).round()}%',
                    onChanged: (v) => ref.read(lessonPrefsProvider.notifier).set(p.copyWith(fontScale: v)),
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 22)),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Hiển thị bài mẫu', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _ModeSelector(prefs: p),
            const SizedBox(height: 10),
            Text(
              'Tiếng Anh: chạm câu để xem dịch • Song ngữ: mỗi đoạn kèm bản dịch • Từng câu: dịch và phân tích từng câu.',
              style: TextStyle(fontSize: 12.5, color: Theme.of(c).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    },
  ),
);

class _ForecastInfo extends ConsumerWidget {
  final Lesson lesson;
  const _ForecastInfo({required this.lesson});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(_lessonSourcesProvider(lesson.sources.join(','))).valueOrNull ?? const [];
    final periods = ref.watch(periodsProvider).valueOrNull ?? const [];
    final names = {for (final p in periods) p.code: p.vi};
    return Card(
      color: AppColors.amber.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_note_rounded, color: AppColors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chủ đề dự đoán / gần đây: ${lesson.periods.map((p) => names[p] ?? p).join(', ')}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (lesson.forecastTitle != null) ...[
              const SizedBox(height: 6),
              Text('Tên chủ đề theo nguồn: "${lesson.forecastTitle}"', style: const TextStyle(fontStyle: FontStyle.italic, height: 1.4)),
            ],
            if (lesson.forecastNote != null) ...[
              const SizedBox(height: 6),
              Text(lesson.forecastNote!, style: const TextStyle(height: 1.4)),
            ],
            const SizedBox(height: 6),
            for (final s in sources.where((s) => s.cls != 'original'))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [SourceBadge(s.cls)]),
                    const SizedBox(height: 4),
                    Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      'Ngày đăng/cập nhật: ${s.published} • Đã kiểm tra: ${s.verified}',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    if (s.url.isNotEmpty) SelectableText(s.url, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final _lessonSourcesProvider = FutureProvider.autoDispose.family<List<LessonSource>, String>(
  (ref, ids) => ref.watch(lessonRepoProvider).sources(ids: ids.split(',').where((s) => s.isNotEmpty)),
);

class _SourcesFooter extends ConsumerWidget {
  final Lesson lesson;
  const _SourcesFooter({required this.lesson});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final orig = lesson.sources.contains('orig') || lesson.sources.isEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
      child: Text(
        orig && !lesson.isForecast
            ? 'Nguồn: câu hỏi, bài mẫu, bản dịch và phân tích do IELTS Vocabulary Master biên soạn (nội dung gốc, dạng đề luyện tập – không phải đề thi thật).'
            : 'Nguồn: chủ đề tham khảo từ nguồn bên thứ ba (xem khung phía trên); câu hỏi chi tiết, bài mẫu, bản dịch và phân tích do ứng dụng tự biên soạn.',
        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, height: 1.4),
      ),
    );
  }
}
