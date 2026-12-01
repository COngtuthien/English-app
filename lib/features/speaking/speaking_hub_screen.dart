import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../providers.dart';
import '../lessons/lesson_providers.dart';
import '../lessons/lesson_widgets.dart';

/// Speaking learning hub: Part 1/2/3 lessons, topics, forecast, practice, saved items, progress.
class SpeakingHubScreen extends ConsumerWidget {
  const SpeakingHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(areaProgressProvider('speaking')).valueOrNull;
    // Same scope as the tile's badge (phrases saved from Speaking lessons).
    final due = ref.watch(duePhrasesProvider('speaking')).valueOrNull ?? 0;
    String badge(LessonKind k) => progress == null ? '' : '${progress.completed[k] ?? 0}/${progress.total[k] ?? 0}';
    final total = progress == null ? 0 : LessonKind.values.where((k) => k.isSpeaking).fold<int>(0, (a, k) => a + (progress.total[k] ?? 0));
    final done = progress == null
        ? 0
        : LessonKind.values.where((k) => k.isSpeaking).fold<int>(0, (a, k) => a + (progress.completed[k] ?? 0));
    return Scaffold(
      appBar: AppBar(title: const Text('IELTS Speaking')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [speakingColor, speakingDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Học cách trả lời, không học thuộc',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Mỗi câu hỏi: hiểu đề → lên ý tưởng → dàn ý → bài mẫu song ngữ → từ khóa → tự luyện nói có hẹn giờ và ghi âm.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.4),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text('$done/$total bài đã hoàn thành', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12.5)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          HubGrid(
            children: [
              HubTile(
                title: 'Part 1',
                subtitle: 'Câu hỏi về bản thân & đời sống',
                icon: Icons.chat_bubble_outline_rounded,
                color: speakingColor,
                badge: badge(LessonKind.p1),
                onTap: () => context.push('/lessons?kinds=P1&title=Speaking Part 1'),
              ),
              HubTile(
                title: 'Part 2 – Cue card',
                subtitle: '1 phút chuẩn bị, nói 2 phút',
                icon: Icons.style_outlined,
                color: const Color(0xFF0891B2),
                badge: badge(LessonKind.p2),
                onTap: () => context.push('/lessons?kinds=P2&title=Speaking Part 2 – Cue cards'),
              ),
              HubTile(
                title: 'Part 3',
                subtitle: 'Thảo luận, phân tích, lập luận',
                icon: Icons.forum_outlined,
                color: const Color(0xFF2563EB),
                badge: badge(LessonKind.p3),
                onTap: () => context.push('/lessons?kinds=P3&title=Speaking Part 3'),
              ),
              HubTile(
                title: 'Tất cả chủ đề',
                subtitle: 'Học theo chủ đề',
                icon: Icons.grid_view_rounded,
                color: AppColors.teal,
                onTap: () => context.push('/lesson-topics/speaking'),
              ),
              HubTile(
                title: 'Dự đoán & đề gần đây',
                subtitle: 'Tháng 9/2026 – 4/2027, có nguồn & ngày',
                icon: Icons.insights_rounded,
                color: const Color(0xFFEA580C),
                onTap: () => context.push('/forecast/speaking'),
              ),
              HubTile(
                title: 'Luyện ngẫu nhiên',
                subtitle: 'Câu hỏi bất kỳ + hẹn giờ',
                icon: Icons.shuffle_rounded,
                color: AppColors.amber,
                onTap: () => _random(context, ref),
              ),
              HubTile(
                title: 'Câu hỏi đã lưu',
                subtitle: 'Bookmark của bạn',
                icon: Icons.bookmark_rounded,
                color: const Color(0xFFEC4899),
                badge: progress == null ? null : '${progress.bookmarks}',
                onTap: () => context.push('/lessons?kinds=P1,P2,P3&bookmarked=1&title=Câu hỏi Speaking đã lưu'),
              ),
              HubTile(
                title: 'Cụm từ đã lưu',
                subtitle: due > 0 ? '$due cụm đến hạn ôn' : 'Ôn tập bằng flashcard',
                icon: Icons.translate_rounded,
                color: AppColors.indigo,
                badge: progress == null ? null : '${progress.savedPhrases}',
                onTap: () => context.push('/phrases?area=speaking'),
              ),
              HubTile(
                title: 'Lịch sử luyện nói',
                subtitle: 'Buổi luyện & bản ghi âm',
                icon: Icons.history_rounded,
                color: const Color(0xFF64748B),
                badge: progress == null ? null : '${progress.practiceSessions}',
                onTap: () => context.push('/speaking/history'),
              ),
              HubTile(
                title: 'Tiến độ',
                subtitle: 'Theo từng Part',
                icon: Icons.insert_chart_outlined_rounded,
                color: AppColors.success,
                onTap: () => context.push('/lesson-progress/speaking'),
              ),
            ],
          ),
          const SectionHeader('Thêm'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: speakingColor),
                  title: const Text('Gói từ vựng Speaking (bản cũ)'),
                  subtitle: const Text('Danh sách từ vựng theo chủ đề Part 1–3'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/speaking-packs'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.library_add_outlined, color: speakingColor),
                  title: const Text('Gói nội dung bài học'),
                  subtitle: const Text('Phiên bản, ngày phát hành, nhập gói mới'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/content-packs'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _random(BuildContext context, WidgetRef ref) async {
    final part = await showModalBottomSheet<Set<LessonKind>>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Luyện ngẫu nhiên', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            for (final o in [
              ('Part 1', {LessonKind.p1}),
              ('Part 2 – Cue card', {LessonKind.p2}),
              ('Part 3', {LessonKind.p3}),
              ('Bất kỳ', {LessonKind.p1, LessonKind.p2, LessonKind.p3}),
            ])
              ListTile(title: Text(o.$1), leading: const Icon(Icons.casino_outlined), onTap: () => Navigator.pop(c, o.$2)),
          ],
        ),
      ),
    );
    if (part == null) return;
    final id = await ref.read(lessonRepoProvider).randomLessonId(part);
    if (id != null && context.mounted) context.push('/speaking/practice/$id');
  }
}
