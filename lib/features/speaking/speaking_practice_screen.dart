import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../data/services/recording_service.dart';
import '../../providers.dart';
import '../lessons/lesson_providers.dart';
import '../lessons/lesson_widgets.dart';
import 'recording_list.dart';

/// Self-assessment based on the four official Speaking criteria (names from ielts.org).
/// These are self-check statements – the app does NOT score pronunciation or give a band.
const speakingChecklist = [
  ('fc1', 'Fluency & coherence', 'Tôi nói liên tục, không dừng lâu hay lặp lại nhiều.'),
  ('fc2', 'Fluency & coherence', 'Ý được nối mạch lạc, có lý do / ví dụ cụ thể.'),
  ('lr1', 'Lexical resource', 'Tôi dùng được ít nhất 2–3 cụm từ / collocation phù hợp.'),
  ('lr2', 'Lexical resource', 'Tôi diễn đạt lại (paraphrase) thay vì lặp lại từ của câu hỏi.'),
  ('gr1', 'Grammatical range & accuracy', 'Tôi dùng đúng thì và có ít nhất một câu phức.'),
  ('pr1', 'Pronunciation', 'Nghe lại bản ghi: phát âm rõ, trọng âm và ngữ điệu tự nhiên.'),
];

class SpeakingPracticeScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const SpeakingPracticeScreen({super.key, required this.lessonId});
  @override
  ConsumerState<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

enum _Phase { ready, prep, speaking, done }

class _SpeakingPracticeScreenState extends ConsumerState<SpeakingPracticeScreen> {
  final _rec = RecordingService();
  _Phase _phase = _Phase.ready;
  Timer? _timer;
  int _left = 0;
  int _prepUsed = 0;
  int _speakUsed = 0;
  bool _recordWhileSpeaking = true;
  int? _recordingId;
  String? _playing;
  final Map<String, bool> _checks = {};
  final _notes = TextEditingController();
  final _sessionNote = TextEditingController();
  DateTime _started = DateTime.now();
  bool _saved = false;

  @override
  void dispose() {
    _timer?.cancel();
    _rec.dispose();
    _notes.dispose();
    _sessionNote.dispose();
    super.dispose();
  }

  static int prepSeconds(LessonKind k) => k == LessonKind.p2 ? 60 : 0;
  static int speakSeconds(LessonKind k) => switch (k) {
    LessonKind.p1 => 30,
    LessonKind.p2 => 120,
    _ => 60,
  };

  void _tick(void Function() onEnd) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _left--;
        if (_phase == _Phase.prep) _prepUsed++;
        if (_phase == _Phase.speaking) _speakUsed++;
      });
      if (_left <= 0) onEnd();
    });
  }

  void _startPrep(Lesson l) {
    _started = DateTime.now();
    setState(() {
      _phase = _Phase.prep;
      _left = prepSeconds(l.kind);
    });
    _tick(() => _startSpeaking(l));
  }

  Future<void> _startSpeaking(Lesson l) async {
    _timer?.cancel();
    if (_phase == _Phase.ready) _started = DateTime.now();
    setState(() {
      _phase = _Phase.speaking;
      _left = speakSeconds(l.kind);
    });
    if (_recordWhileSpeaking) {
      final ok = await _rec.start(l.id);
      if (!ok && mounted) {
        setState(() => _recordWhileSpeaking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chưa có quyền dùng micro. Bạn vẫn có thể luyện nói với đồng hồ; bật quyền micro trong Cài đặt nếu muốn ghi âm.'),
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
    // Part 1/3 timers are a guide only; the learner can keep going after time is up.
    _tick(() {
      if (l.kind == LessonKind.p2) _finish(l);
    });
  }

  Future<void> _finish(Lesson l) async {
    _timer?.cancel();
    final res = await _rec.stop();
    if (res != null) {
      _recordingId = await ref.read(lessonRepoProvider).addRecording(l.id, res.$1, res.$2);
      bumpLessons(ref);
    }
    if (mounted) setState(() => _phase = _Phase.done);
  }

  Future<void> _save(Lesson l) async {
    await ref
        .read(lessonRepoProvider)
        .saveSpeakingSession(
          lessonId: l.id,
          part: int.parse(l.kind.code.substring(1)),
          startedAt: _started,
          prepSeconds: _prepUsed,
          speakSeconds: _speakUsed,
          checklist: Map.of(_checks),
          note: _sessionNote.text.trim().isEmpty ? null : _sessionNote.text.trim(),
          recordingId: _recordingId,
        );
    bumpLessons(ref);
    if (!mounted) return;
    setState(() => _saved = true);
    await afterLearningActivity(ref, context);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu buổi luyện nói vào lịch sử.')));
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _phase = _Phase.ready;
      _prepUsed = 0;
      _speakUsed = 0;
      _recordingId = null;
      _checks.clear();
      _saved = false;
      _sessionNote.clear();
    });
  }

  String _mmss(int s) => '${(s.abs() ~/ 60).toString().padLeft(1, '0')}:${(s.abs() % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final lesson = ref.watch(lessonProvider(widget.lessonId));
    return PopScope(
      canPop: _phase != _Phase.speaking && _phase != _Phase.prep,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await confirmDialog(context, title: 'Dừng luyện tập?', message: 'Phiên đang chạy sẽ bị dừng.');
        if (ok && context.mounted) {
          await _rec.stop();
          _timer?.cancel();
          if (context.mounted) context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Luyện nói')),
        body: AsyncView<Lesson?>(lesson, builder: (l) => l == null ? RetiredLessonView(widget.lessonId) : _body(context, l)),
      ),
    );
  }

  Widget _body(BuildContext context, Lesson l) {
    final cs = Theme.of(context).colorScheme;
    final recordings = ref.watch(recordingsProvider(l.id)).valueOrNull ?? const [];
    final timerColor = _phase == _Phase.prep
        ? AppColors.amber
        : (_left < 0 || (_phase == _Phase.speaking && _left <= 10) ? AppColors.danger : speakingColor);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pill(l.kind.label, color: speakingColor),
                const SizedBox(height: 8),
                Text(l.question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
                for (final b in l.bullets) Text('• ${b[0]}', style: const TextStyle(height: 1.5)),
                Align(alignment: Alignment.centerRight, child: SpeakButton(l.question)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(switch (_phase) {
                  _Phase.ready =>
                    l.kind == LessonKind.p2 ? '1 phút chuẩn bị + 2 phút nói' : 'Gợi ý: nói khoảng ${speakSeconds(l.kind)} giây',
                  _Phase.prep => 'Chuẩn bị – ghi từ khóa',
                  _Phase.speaking => _left >= 0 ? 'Đang nói' : 'Hết thời gian gợi ý – hãy kết thúc ý',
                  _Phase.done => 'Hoàn thành',
                }, style: TextStyle(color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                Text(
                  _phase == _Phase.done
                      ? _mmss(_speakUsed)
                      : _mmss(_phase == _Phase.ready ? (prepSeconds(l.kind) > 0 ? 60 : speakSeconds(l.kind)) : _left),
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    color: timerColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (_rec.isRecording)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.fiber_manual_record_rounded, color: AppColors.danger, size: 16),
                      SizedBox(width: 4),
                      Text('Đang ghi âm (chỉ lưu trên máy)'),
                    ],
                  ),
                const SizedBox(height: 10),
                if (_phase == _Phase.ready) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _recordWhileSpeaking,
                    onChanged: (v) => setState(() => _recordWhileSpeaking = v),
                    title: const Text('Ghi âm khi nói'),
                    subtitle: const Text('Bản ghi chỉ lưu trong máy, không tải lên mạng. Có thể xóa bất cứ lúc nào.'),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: speakingColor, padding: const EdgeInsets.all(14)),
                      onPressed: () => l.kind == LessonKind.p2 ? _startPrep(l) : _startSpeaking(l),
                      icon: Icon(l.kind == LessonKind.p2 ? Icons.timer_outlined : Icons.mic_rounded),
                      label: Text(l.kind == LessonKind.p2 ? 'Bắt đầu 1 phút chuẩn bị' : 'Bắt đầu nói'),
                    ),
                  ),
                ],
                if (_phase == _Phase.prep) ...[
                  TextField(
                    controller: _notes,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'Ghi chú từ khóa (không viết câu hoàn chỉnh)…'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => _startSpeaking(l),
                    icon: const Icon(Icons.mic_rounded),
                    label: const Text('Bắt đầu nói ngay'),
                  ),
                ],
                if (_phase == _Phase.speaking) ...[
                  if (_notes.text.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(color: AppColors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: Text(_notes.text),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                    onPressed: () => _finish(l),
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text('Kết thúc'),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_phase == _Phase.done) ...[
          const SectionHeader('Tự đánh giá (theo 4 tiêu chí IELTS)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final c in speakingChecklist)
                    CheckboxListTile(
                      value: _checks[c.$1] ?? false,
                      onChanged: (v) => setState(() => _checks[c.$1] = v ?? false),
                      title: Text(c.$3, style: const TextStyle(fontSize: 14)),
                      subtitle: Text(c.$2, style: const TextStyle(fontSize: 12)),
                    ),
                  if (l.kind == LessonKind.p2)
                    CheckboxListTile(
                      value: _checks['p2'] ?? false,
                      onChanged: (v) => setState(() => _checks['p2'] = v ?? false),
                      title: const Text('Tôi nói đủ các gạch đầu dòng và gần 2 phút.', style: TextStyle(fontSize: 14)),
                      subtitle: const Text('Task coverage', style: TextStyle(fontSize: 12)),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _sessionNote,
                      decoration: const InputDecoration(hintText: 'Ghi chú cho lần sau (tùy chọn)…'),
                    ),
                  ),
                  Text(
                    'Ứng dụng không chấm điểm phát âm hay ước tính band – đây là bảng tự kiểm tra.',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.replay_rounded), label: const Text('Nói lại')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saved ? null : () => _save(l),
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_saved ? 'Đã lưu' : 'Lưu kết quả'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/lesson/${l.id}'),
            icon: const Icon(Icons.auto_stories_rounded),
            label: const Text('So sánh với câu trả lời mẫu'),
          ),
        ],
        if (recordings.isNotEmpty) ...[
          const SectionHeader('Bản ghi âm của bạn'),
          for (final r in recordings)
            Card(
              child: ListTile(
                leading: IconButton(
                  icon: Icon(
                    _playing == r.fileName ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                    color: speakingColor,
                    size: 34,
                  ),
                  onPressed: () async {
                    if (_playing == r.fileName) {
                      await _rec.stopPlayback();
                      setState(() => _playing = null);
                    } else {
                      try {
                        await _rec.play(r.fileName);
                        setState(() => _playing = r.fileName);
                        _rec.player.onPlayerComplete.first.then((_) {
                          if (mounted) setState(() => _playing = null);
                        });
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không phát được bản ghi này.')));
                        }
                      }
                    }
                  },
                ),
                title: Text(DateFormat('dd/MM/yyyy HH:mm').format(r.createdAt)),
                subtitle: Text('${(r.durationMs / 1000).round()} giây'),
                trailing: IconButton(
                  tooltip: 'Xóa bản ghi',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    if (!await confirmDialog(context, title: 'Xóa bản ghi?', message: 'Tệp âm thanh sẽ bị xóa khỏi máy.')) return;
                    await _rec.stopPlayback();
                    await RecordingService.deleteFile(r.fileName);
                    await ref.read(lessonRepoProvider).deleteRecording(r.id);
                    if (_recordingId == r.id) _recordingId = null;
                    bumpLessons(ref);
                  },
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Speaking practice history and all recordings (also those of lessons removed in a content update).
class SpeakingHistoryScreen extends ConsumerWidget {
  const SpeakingHistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(speakingSessionsProvider(null));
    final recordings = ref.watch(allRecordingsProvider).valueOrNull ?? const <Recording>[];
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử luyện nói')),
      body: AsyncView<List<SpeakingSession>>(
        sessions,
        builder: (list) => list.isEmpty && recordings.isEmpty
            ? const EmptyState(
                icon: Icons.mic_none_rounded,
                title: 'Chưa có buổi luyện nói',
                message: 'Mở một câu hỏi và chọn "Luyện nói".',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (recordings.isNotEmpty) ...[
                    SectionHeader('Bản ghi âm (${recordings.length})'),
                    RecordingList(recordings, showLessonTitle: true),
                  ],
                  if (list.isNotEmpty) const SectionHeader('Các buổi luyện nói'),
                  for (final s in list)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: speakingColor.withValues(alpha: 0.12),
                          child: Text(
                            'P${s.part}',
                            style: const TextStyle(color: speakingDeep, fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(s.lessonTitle ?? kRetiredLessonLabel, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${DateFormat('dd/MM/yyyy HH:mm').format(s.startedAt.toLocal())} • nói ${s.speakSeconds}s'
                          '${s.prepSeconds > 0 ? ' • chuẩn bị ${s.prepSeconds}s' : ''}'
                          ' • tự đánh giá ${s.checklist.values.where((v) => v).length}/${s.checklist.length}'
                          '${s.recordingId != null ? ' • có ghi âm' : ''}'
                          '${s.lessonAvailable ? '' : ' • câu hỏi đã gỡ khỏi thư viện'}'
                          '${s.note != null ? '\n${s.note}' : ''}',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                        onTap: () => context.push('/speaking/practice/${s.lessonId}'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
