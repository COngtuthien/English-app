import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../data/services/recording_service.dart';
import '../../providers.dart';
import '../lessons/lesson_providers.dart';
import '../lessons/lesson_widgets.dart';

/// Recordings with play / stop / delete. With [showLessonTitle] each tile also names its lesson – the
/// original question for a lesson that was removed in a content update, or a neutral label when unknown.
/// The audio player is created on the first play, so merely listing recordings needs no audio plugin.
class RecordingList extends ConsumerStatefulWidget {
  final List<Recording> recordings;
  final bool showLessonTitle;
  const RecordingList(this.recordings, {super.key, this.showLessonTitle = false});
  @override
  ConsumerState<RecordingList> createState() => _RecordingListState();
}

class _RecordingListState extends ConsumerState<RecordingList> {
  RecordingService? _svc;
  String? _playing;

  @override
  void dispose() {
    _svc?.dispose();
    super.dispose();
  }

  Future<void> _toggle(Recording r) async {
    final svc = _svc ??= RecordingService();
    if (_playing == r.fileName) {
      await svc.stopPlayback();
      if (mounted) setState(() => _playing = null);
      return;
    }
    try {
      await svc.play(r.fileName);
      if (!mounted) return;
      setState(() => _playing = r.fileName);
      svc.player.onPlayerComplete.first.then((_) {
        if (mounted) setState(() => _playing = null);
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không phát được bản ghi này.')));
      }
    }
  }

  Future<void> _delete(Recording r) async {
    if (!await confirmDialog(context, title: 'Xóa bản ghi?', message: 'Tệp âm thanh sẽ bị xóa khỏi máy.')) return;
    await _svc?.stopPlayback();
    await RecordingService.deleteFile(r.fileName);
    await ref.read(lessonRepoProvider).deleteRecording(r.id);
    if (_playing == r.fileName) _playing = null;
    bumpLessons(ref);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final r in widget.recordings)
          Card(
            child: ListTile(
              leading: IconButton(
                tooltip: _playing == r.fileName ? 'Dừng' : 'Nghe lại',
                icon: Icon(
                  _playing == r.fileName ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                  color: speakingColor,
                  size: 34,
                ),
                onPressed: () => _toggle(r),
              ),
              title: widget.showLessonTitle
                  ? Text(r.lessonTitle ?? kRetiredLessonLabel, maxLines: 2, overflow: TextOverflow.ellipsis)
                  : Text(DateFormat('dd/MM/yyyy HH:mm').format(r.createdAt)),
              subtitle: Text(
                [
                  if (widget.showLessonTitle) DateFormat('dd/MM/yyyy HH:mm').format(r.createdAt),
                  '${(r.durationMs / 1000).round()} giây',
                  if (widget.showLessonTitle && !r.lessonAvailable) 'câu hỏi đã gỡ khỏi thư viện',
                ].join(' • '),
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              trailing: IconButton(tooltip: 'Xóa bản ghi', icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(r)),
            ),
          ),
      ],
    );
  }
}

/// Shown instead of the practice screen when the lesson was removed from the library in a content update.
/// The user's recordings and practice history for it are kept and can still be played or deleted.
class RetiredLessonView extends ConsumerWidget {
  final String lessonId;
  const RetiredLessonView(this.lessonId, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final retired = ref.watch(retiredLessonProvider(lessonId)).valueOrNull;
    final recordings = ref.watch(recordingsProvider(lessonId)).valueOrNull ?? const <Recording>[];
    final sessions = ref.watch(speakingSessionsProvider(lessonId)).valueOrNull ?? const <SpeakingSession>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pill(retired == null ? 'Câu hỏi cũ' : '${retired.kind.label} • câu hỏi cũ', color: AppColors.amber),
                const SizedBox(height: 8),
                Text(
                  retired?.title ?? retired?.question ?? kRetiredLessonLabel,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.35),
                ),
                if (retired?.questionVi != null) ...[
                  const SizedBox(height: 4),
                  Text(retired!.questionVi!, style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
                ],
                const SizedBox(height: 12),
                Text(
                  'Câu hỏi này đã được gỡ khỏi thư viện trong một lần cập nhật nội dung'
                  '${retired?.retiredIn == null ? '' : ' (${retired!.retiredIn})'}. '
                  'Bản ghi âm và lịch sử luyện tập của bạn vẫn được giữ nguyên.',
                  style: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Đã luyện ${sessions.length} lần với câu hỏi này.', style: TextStyle(color: cs.onSurfaceVariant)),
        ],
        if (recordings.isNotEmpty) ...[const SectionHeader('Bản ghi âm của bạn'), RecordingList(recordings)],
      ],
    );
  }
}
