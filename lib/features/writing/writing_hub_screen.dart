import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../providers.dart';
import '../lessons/lesson_providers.dart';
import '../lessons/lesson_widgets.dart';
import 'writing_guides.dart';

/// Academic Writing hub.
class WritingHubScreen extends ConsumerWidget {
  const WritingHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(areaProgressProvider('writing')).valueOrNull;
    String badge(LessonKind k) => progress == null ? '' : '${progress.completed[k] ?? 0}/${progress.total[k] ?? 0}';
    return Scaffold(
      appBar: AppBar(title: const Text('IELTS Academic Writing')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [writingColor, writingDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Phân tích đề → dàn ý → bài mẫu → tự viết',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Task 1: ít nhất 150 từ, khoảng 20 phút. Task 2: ít nhất 250 từ, khoảng 40 phút; Task 2 chiếm tỷ trọng gấp đôi Task 1 (theo ielts.org).',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          HubGrid(
            children: [
              HubTile(
                title: 'Academic Task 1',
                subtitle: 'Biểu đồ, bảng, quy trình, bản đồ',
                icon: Icons.insert_chart_outlined_rounded,
                color: writingColor,
                badge: badge(LessonKind.t1),
                onTap: () => context.push('/lessons?kinds=T1&title=Academic Writing Task 1'),
              ),
              HubTile(
                title: 'Task 2 – Essay',
                subtitle: 'Mọi dạng bài nghị luận',
                icon: Icons.article_outlined,
                color: const Color(0xFF7C3AED),
                badge: badge(LessonKind.t2),
                onTap: () => context.push('/lessons?kinds=T2&title=Writing Task 2'),
              ),
              HubTile(
                title: 'Các dạng bài',
                subtitle: 'Nhận diện & cấu trúc',
                icon: Icons.category_outlined,
                color: AppColors.teal,
                onTap: () => context.push('/writing/types'),
              ),
              HubTile(
                title: 'Thư viện chủ đề',
                subtitle: 'Giáo dục, công nghệ, môi trường…',
                icon: Icons.local_library_outlined,
                color: const Color(0xFF0891B2),
                onTap: () => context.push('/lesson-topics/writing'),
              ),
              HubTile(
                title: 'Xu hướng đề',
                subtitle: 'Chủ đề dự đoán 2026–2027',
                icon: Icons.insights_rounded,
                color: const Color(0xFFEA580C),
                onTap: () => context.push('/forecast/writing'),
              ),
              HubTile(
                title: 'Luyện viết',
                subtitle: 'Hẹn giờ, đếm từ, tự đánh giá',
                icon: Icons.edit_note_rounded,
                color: AppColors.amber,
                onTap: () => _pickPractice(context, ref),
              ),
              HubTile(
                title: 'Bài viết của tôi',
                subtitle: 'Bản nháp & bài đã nộp',
                icon: Icons.folder_open_rounded,
                color: const Color(0xFF64748B),
                badge: progress == null ? null : '${progress.drafts}',
                onTap: () => context.push('/writing/drafts'),
              ),
              HubTile(
                title: 'Từ vựng & cấu trúc',
                subtitle: 'Từ nối, collocation, mẫu câu',
                icon: Icons.architecture_rounded,
                color: AppColors.indigo,
                onTap: () => context.push('/writing/structures'),
              ),
              HubTile(
                title: 'Đề đã lưu',
                subtitle: 'Bookmark của bạn',
                icon: Icons.bookmark_rounded,
                color: const Color(0xFFEC4899),
                badge: progress == null ? null : '${progress.bookmarks}',
                onTap: () => context.push('/lessons?kinds=T1,T2&bookmarked=1&title=Đề Writing đã lưu'),
              ),
              HubTile(
                title: 'Tiến độ',
                subtitle: 'Task 1 & Task 2',
                icon: Icons.insert_chart_outlined_rounded,
                color: AppColors.success,
                onTap: () => context.push('/lesson-progress/writing'),
              ),
            ],
          ),
          const SectionHeader('Thêm'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.quiz_outlined, color: writingColor),
                  title: const Text('Bài tập từ vựng Writing (trắc nghiệm)'),
                  subtitle: const Text('Academic words, collocation, paraphrase…'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/writing/vocab'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.translate_rounded, color: writingColor),
                  title: const Text('Cụm từ Writing đã lưu'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/phrases?area=writing'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPractice(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.casino_outlined),
              title: const Text('Đề Task 1 ngẫu nhiên'),
              onTap: () => Navigator.pop(c, 'T1'),
            ),
            ListTile(
              leading: const Icon(Icons.casino_outlined),
              title: const Text('Đề Task 2 ngẫu nhiên'),
              onTap: () => Navigator.pop(c, 'T2'),
            ),
            ListTile(
              leading: const Icon(Icons.list_alt_rounded),
              title: const Text('Chọn đề từ danh sách'),
              onTap: () => Navigator.pop(c, 'list'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'list') {
      context.push('/lessons?kinds=T1,T2&title=Chọn đề để luyện viết');
      return;
    }
    final id = await ref.read(lessonRepoProvider).randomLessonId({LessonKind.fromCode(choice)});
    if (id != null && context.mounted) context.push('/writing/editor?lesson=$id');
  }
}

/// Task 1 visual types and Task 2 essay types: how to recognise and structure them.
class WritingTypesScreen extends ConsumerWidget {
  const WritingTypesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c1 = ref.watch(_qtypeCounts(LessonKind.t1)).valueOrNull ?? const {};
    final c2 = ref.watch(_qtypeCounts(LessonKind.t2)).valueOrNull ?? const {};
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Các dạng bài Writing'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Task 2 – Essay'),
              Tab(text: 'Task 1 – Biểu đồ'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _GuideList(guides: task2Guides, kind: LessonKind.t2, counts: c2),
            _GuideList(guides: task1Guides, kind: LessonKind.t1, counts: c1),
          ],
        ),
      ),
    );
  }
}

final _qtypeCounts = FutureProvider.autoDispose.family<Map<String, int>, LessonKind>(
  (ref, k) => ref.watch(lessonRepoProvider).qtypeCounts(k),
);

class _GuideList extends StatelessWidget {
  final List<TypeGuide> guides;
  final LessonKind kind;
  final Map<String, int> counts;
  const _GuideList({required this.guides, required this.kind, required this.counts});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        for (final g in guides)
          ExpandSection(
            title: '${g.nameVi} (${counts[g.code] ?? 0} bài)',
            icon: Icons.label_important_outline_rounded,
            color: writingColor,
            children: [
              Text(
                g.name,
                style: const TextStyle(fontWeight: FontWeight.w700, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              LabeledStep(label: 'Nhận diện', text: g.recognise, color: writingColor),
              LabeledStep(label: 'Cấu trúc', text: g.structure, color: AppColors.teal),
              for (final t in g.tips) Bullet(t, color: AppColors.amber),
              const SizedBox(height: 4),
              Text('Ví dụ đề: ${g.sampleQuestion}', style: const TextStyle(fontStyle: FontStyle.italic, height: 1.4)),
              const SizedBox(height: 8),
              if ((counts[g.code] ?? 0) > 0)
                OutlinedButton(
                  onPressed: () => context.push(
                    Uri(path: '/lessons', queryParameters: {'kinds': kind.code, 'qtype': g.code, 'title': g.nameVi}).toString(),
                  ),
                  child: Text('Xem ${counts[g.code]} bài dạng này'),
                ),
            ],
          ),
      ],
    );
  }
}

/// Library of linking words, structures and collocations used in the Writing lessons.
class WritingStructuresScreen extends ConsumerStatefulWidget {
  const WritingStructuresScreen({super.key});
  @override
  ConsumerState<WritingStructuresScreen> createState() => _WritingStructuresScreenState();
}

class _WritingStructuresScreenState extends ConsumerState<WritingStructuresScreen> {
  String _type = 'structure';
  String _q = '';

  static const _types = {
    'structure': 'Cấu trúc câu',
    'linking': 'Từ nối',
    'collocation': 'Collocation',
    'word': 'Từ học thuật',
    'phrase': 'Cụm từ',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Từ vựng & cấu trúc Writing')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Tìm cụm từ…', prefixIcon: Icon(Icons.search_rounded)),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final e in _types.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: Text(e.value), selected: _type == e.key, onSelected: (_) => setState(() => _type = e.key)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<KeywordEntry>>(
              future: ref
                  .read(lessonRepoProvider)
                  .keywordLibrary(
                    kinds: const {LessonKind.t1, LessonKind.t2},
                    types: _type == 'phrase' ? {'phrase', 'expression', 'idiom', 'phrasal'} : {_type},
                    query: _q,
                  ),
              builder: (c, s) {
                if (!s.hasData) return const LoadingView();
                final list = s.data!;
                if (list.isEmpty) return const EmptyState(icon: Icons.search_off_rounded, title: 'Không có mục phù hợp', message: '');
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final k = list[i];
                    return Card(
                      child: ListTile(
                        title: Text(k.phrase, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(k.pattern != null ? '${k.vi}\n${k.pattern}' : k.vi),
                        isThreeLine: k.pattern != null,
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showKeywordSheet(context, k.key, area: 'writing'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Saved drafts & submitted essays.
class WritingDraftsScreen extends ConsumerWidget {
  const WritingDraftsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftsProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Bài viết của tôi')),
      body: AsyncView<List<WritingDraft>>(
        drafts,
        builder: (list) => list.isEmpty
            ? const EmptyState(icon: Icons.edit_note_rounded, title: 'Chưa có bài viết', message: 'Mở một đề Writing và chọn "Luyện viết".')
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  for (final d in list)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: writingColor.withValues(alpha: 0.12),
                          child: Text(
                            'T${d.task}',
                            style: const TextStyle(color: writingDeep, fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(d.prompt.isEmpty ? '(Đề tự do)' : d.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${d.status == 'submitted' ? 'Đã nộp' : 'Bản nháp'} • ${d.wordCount} từ • ${(d.elapsedSeconds / 60).floor()} phút\n'
                          'Sửa lần cuối ${DateFormat('dd/MM/yyyy HH:mm').format(d.updatedAt.toLocal())}',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                        isThreeLine: true,
                        onTap: () => context.push('/writing/editor?draft=${d.id}${d.lessonId == null ? '' : '&lesson=${d.lessonId}'}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            if (!await confirmDialog(
                              context,
                              title: 'Xóa bài viết?',
                              message: 'Bài viết sẽ bị xóa vĩnh viễn.',
                              destructive: true,
                            )) {
                              return;
                            }
                            await ref.read(lessonRepoProvider).deleteDraft(d.id);
                            bumpLessons(ref);
                          },
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
