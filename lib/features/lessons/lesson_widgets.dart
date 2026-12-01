import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/lessons/lesson_models.dart';
import '../../providers.dart';
import 'lesson_providers.dart';

const speakingColor = Color(0xFF0EA5E9);
const speakingDeep = Color(0xFF0369A1);
const writingColor = Color(0xFF8B5CF6);
const writingDeep = Color(0xFF6D28D9);

Color areaColor(String area) => area == 'speaking' ? speakingColor : writingColor;

/// Colours for sentence roles in model essays.
const roleColors = {
  'thesis': Color(0xFFF59E0B),
  'topic': Color(0xFF14B8A6),
  'overview': Color(0xFF6366F1),
  'conclusion': Color(0xFFEC4899),
  'intro': Color(0xFF64748B),
};
const roleLabels = {
  'thesis': 'Luận điểm (thesis)',
  'topic': 'Câu chủ đề',
  'overview': 'Overview',
  'conclusion': 'Kết luận',
  'intro': 'Mở bài',
};

IconData topicIcon(String name) => switch (name) {
  'work' => Icons.work_outline_rounded,
  'school' => Icons.school_outlined,
  'home' => Icons.home_outlined,
  'house' => Icons.house_outlined,
  'family' => Icons.family_restroom_rounded,
  'people' => Icons.people_outline_rounded,
  'schedule' => Icons.schedule_rounded,
  'palette' => Icons.palette_outlined,
  'book' => Icons.menu_book_rounded,
  'music' => Icons.music_note_rounded,
  'movie' => Icons.movie_outlined,
  'food' => Icons.restaurant_rounded,
  'kitchen' => Icons.soup_kitchen_outlined,
  'shopping' => Icons.shopping_bag_outlined,
  'devices' => Icons.devices_other_rounded,
  'phone' => Icons.smartphone_rounded,
  'share' => Icons.share_rounded,
  'weather' => Icons.wb_sunny_outlined,
  'sports' => Icons.sports_soccer_rounded,
  'fitness' => Icons.fitness_center_rounded,
  'bus' => Icons.directions_bus_rounded,
  'park' => Icons.park_outlined,
  'beach' => Icons.beach_access_rounded,
  'flight' => Icons.flight_rounded,
  'checkroom' => Icons.checkroom_rounded,
  'camera' => Icons.photo_camera_outlined,
  'pets' => Icons.pets_rounded,
  'eco' => Icons.eco_outlined,
  'brush' => Icons.brush_outlined,
  'translate' => Icons.translate_rounded,
  'child' => Icons.child_care_rounded,
  'history' => Icons.history_edu_rounded,
  'mood' => Icons.mood_rounded,
  'timer' => Icons.timer_outlined,
  'group' => Icons.groups_2_outlined,
  'celebration' => Icons.celebration_outlined,
  'gift' => Icons.card_giftcard_rounded,
  'favorite' => Icons.favorite_border_rounded,
  'forest' => Icons.forest_outlined,
  'groups' => Icons.groups_rounded,
  'person' => Icons.person_outline_rounded,
  'location' => Icons.location_city_rounded,
  'category' => Icons.category_outlined,
  'event' => Icons.event_rounded,
  'news' => Icons.newspaper_rounded,
  'ai' => Icons.smart_toy_outlined,
  'thermostat' => Icons.thermostat_rounded,
  'health' => Icons.health_and_safety_outlined,
  'trending' => Icons.trending_up_rounded,
  'gavel' => Icons.gavel_rounded,
  'payments' => Icons.payments_outlined,
  'policy' => Icons.policy_outlined,
  'campaign' => Icons.campaign_outlined,
  'museum' => Icons.museum_outlined,
  'public' => Icons.public_rounded,
  'city' => Icons.location_city_rounded,
  'science' => Icons.science_outlined,
  'bolt' => Icons.bolt_rounded,
  'balance' => Icons.balance_rounded,
  'cart' => Icons.shopping_cart_outlined,
  'water' => Icons.water_drop_outlined,
  _ => Icons.label_outline_rounded,
};

/// Card section that can be expanded / collapsed. Keeps lesson screens readable.
class ExpandSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? color;
  final bool initiallyExpanded;
  final List<Widget> children;
  final Widget? trailing;
  const ExpandSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.color,
    this.initiallyExpanded = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            maintainState: true,
            leading: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: c, size: 20),
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: trailing,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

class Bullet extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  final double scale;
  const Bullet(this.text, {super.key, this.icon = Icons.circle, this.color, this.scale = 1});
  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: icon == Icons.circle ? 7 * scale : 2),
            child: Icon(icon, size: icon == Icons.circle ? 7 : 18, color: c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(height: 1.45, fontSize: 14.5 * scale)),
          ),
        ],
      ),
    );
  }
}

/// "Label – text" row used for outlines and answer directions.
class LabeledStep extends StatelessWidget {
  final int? index;
  final String label;
  final String text;
  final Color color;
  final double scale;
  const LabeledStep({super.key, this.index, required this.label, required this.text, required this.color, this.scale = 1});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (index != null)
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(right: 10, top: 1),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
              child: Text(
                '$index',
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label.isEmpty ? '' : '$label: ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: color),
                  ),
                  TextSpan(text: text),
                ],
              ),
              style: TextStyle(height: 1.45, fontSize: 14.5 * scale),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small badge describing where a question comes from (original / reported / prediction).
class SourceBadge extends StatelessWidget {
  final String cls;
  const SourceBadge(this.cls, {super.key});
  @override
  Widget build(BuildContext context) {
    final color = switch (cls) {
      'reported' => const Color(0xFFEA580C),
      'prediction' => const Color(0xFF9333EA),
      'official' => AppColors.success,
      _ => const Color(0xFF64748B),
    };
    return Pill(
      sourceClassLabels[cls]?.$1 ?? cls,
      color: color,
      icon: cls == 'original' ? Icons.edit_note_rounded : Icons.insights_rounded,
    );
  }
}

class StatusDot extends StatelessWidget {
  final int status;
  const StatusDot(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    if (status == 2) return const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20);
    if (status == 1) return Icon(Icons.timelapse_rounded, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6), size: 20);
    return Icon(Icons.radio_button_unchecked_rounded, color: Theme.of(context).colorScheme.outlineVariant, size: 20);
  }
}

/// Renders English text with tappable highlighted keywords (`[[surface|key]]` markers).
class MarkedText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Color highlight;
  final void Function(String key)? onKeyword;
  final Map<String, KeywordEntry>? keywords;
  const MarkedText(this.text, {super.key, this.style, required this.highlight, this.onKeyword, this.keywords});

  @override
  State<MarkedText> createState() => _MarkedTextState();
}

class _MarkedTextState extends State<MarkedText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final spans = <InlineSpan>[];
    for (final run in parseMarked(widget.text)) {
      if (!run.isKeyword) {
        spans.add(TextSpan(text: run.text));
        continue;
      }
      final rec = TapGestureRecognizer()..onTap = () => widget.onKeyword?.call(run.keywordKey!);
      _recognizers.add(rec);
      spans.add(
        TextSpan(
          text: run.text,
          recognizer: rec,
          style: TextStyle(
            backgroundColor: widget.highlight.withValues(alpha: 0.16),
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : widget.highlight.darken(),
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: widget.highlight.withValues(alpha: 0.6),
            decorationStyle: TextDecorationStyle.dotted,
          ),
        ),
      );
    }
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}

extension on Color {
  Color darken([double amount = 0.25]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

/// Opens the keyword detail bottom sheet.
Future<void> showKeywordSheet(BuildContext context, String key, {String? lessonId, required String area}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (c) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (c, scroll) => KeywordSheet(keywordKey: key, lessonId: lessonId, area: area, controller: scroll),
    ),
  );
}

class KeywordSheet extends ConsumerWidget {
  final String keywordKey;
  final String? lessonId;
  final String area;
  final ScrollController controller;
  const KeywordSheet({super.key, required this.keywordKey, this.lessonId, required this.area, required this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kw = ref.watch(keywordProvider(keywordKey));
    final saved = ref.watch(phraseSavedProvider(keywordKey)).valueOrNull ?? false;
    final color = areaColor(area);
    final cs = Theme.of(context).colorScheme;
    return AsyncView<KeywordEntry?>(
      kw,
      builder: (k) {
        if (k == null) return const EmptyState(icon: Icons.search_off, title: 'Không tìm thấy từ khóa', message: '');
        final entry = k.entryId == null ? null : ref.watch(entryDetailProvider(k.entryId!)).valueOrNull;
        final ipa = k.ipa ?? entry?.summary.ipaUk ?? entry?.summary.ipaUs;
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(k.phrase, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Pill(k.typeLabel, color: color),
                          if (ipa != null && ipa.isNotEmpty) Text('/$ipa/', style: TextStyle(color: cs.onSurfaceVariant)),
                          if (k.entryId != null) const Pill('Có trong từ điển', color: AppColors.success, icon: Icons.menu_book_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
                SpeakButton(k.phrase),
                SpeakButton(k.phrase, slow: true, size: 22),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              k.vi,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              k.en,
              style: TextStyle(color: cs.onSurfaceVariant, height: 1.4, fontStyle: FontStyle.italic),
            ),
            if (k.use != null) ...[
              const SizedBox(height: 14),
              _Label('Cách dùng', Icons.lightbulb_outline_rounded, color),
              Text(k.use!, style: const TextStyle(height: 1.45)),
            ],
            if (k.pattern != null) ...[
              const SizedBox(height: 14),
              _Label('Cấu trúc', Icons.account_tree_outlined, color),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                child: Text(k.pattern!, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4)),
              ),
            ],
            if (k.example != null) ...[
              const SizedBox(height: 14),
              _Label('Ví dụ', Icons.format_quote_rounded, color),
              Row(
                children: [
                  Expanded(
                    child: Text(k.example![0], style: const TextStyle(fontWeight: FontWeight.w500, height: 1.45)),
                  ),
                  SpeakButton(k.example![0], size: 20),
                ],
              ),
              Text(k.example![1], style: TextStyle(color: cs.onSurfaceVariant, height: 1.45)),
            ],
            if (k.collocations.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Label('Collocations', Icons.join_inner_rounded, color),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final c in k.collocations) Chip(label: Text(c), visualDensity: VisualDensity.compact)],
              ),
            ],
            if (k.synonyms.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Label('Từ đồng nghĩa / paraphrase', Icons.swap_horiz_rounded, color),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final c in k.synonyms) Chip(label: Text(c), visualDensity: VisualDensity.compact)],
              ),
            ],
            if (k.mistake != null) ...[
              const SizedBox(height: 14),
              _Label('Lỗi thường gặp', Icons.report_gmailerrorred_rounded, AppColors.danger),
              Text(k.mistake!, style: const TextStyle(height: 1.45)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: saved ? AppColors.success : color),
              onPressed: () async {
                final repo = ref.read(lessonRepoProvider);
                if (saved) {
                  await repo.removePhrase(k.key);
                } else {
                  await repo.savePhrase(k, area: area, lessonId: lessonId);
                }
                bumpLessons(ref);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        saved
                            ? 'Đã bỏ lưu "${k.phrase}".'
                            : k.entryId != null
                            ? 'Đã lưu "${k.phrase}" vào ôn tập cụm từ và thêm vào hàng chờ flashcard từ vựng.'
                            : 'Đã lưu "${k.phrase}" vào ôn tập cụm từ (flashcard + lặp lại ngắt quãng).',
                      ),
                    ),
                  );
                }
              },
              icon: Icon(saved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined),
              label: Text(saved ? 'Đã lưu – chạm để bỏ lưu' : 'Lưu vào từ vựng & flashcard'),
            ),
            if (k.entryId != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push('/word/${k.entryId}'),
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('Mở trong từ điển'),
              ),
            ],
            const SizedBox(height: 16),
            _UsedIn(keywordKey: k.key, currentLesson: lessonId),
          ],
        );
      },
    );
  }
}

class _UsedIn extends ConsumerWidget {
  final String keywordKey;
  final String? currentLesson;
  const _UsedIn({required this.keywordKey, this.currentLesson});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<LessonSummary>>(
      future: ref.read(lessonRepoProvider).lessonsUsingKeyword(keywordKey),
      builder: (c, s) {
        final list = (s.data ?? const []).where((l) => l.id != currentLesson).toList();
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cũng xuất hiện trong', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            for (final l in list.take(6))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Pill(l.kind.code, color: areaColor(l.kind.area)),
                title: Text(l.displayTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push('/lesson/${l.id}');
                },
              ),
          ],
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const _Label(this.text, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    ),
  );
}

/// Lesson row used in lists.
class LessonTile extends StatelessWidget {
  final LessonSummary l;
  final VoidCallback? onTap;
  const LessonTile(this.l, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    final color = areaColor(l.kind.area);
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap ?? () => GoRouter.of(context).push('/lesson/${l.id}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    l.kind.code,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.displayTitle, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.3)),
                      const SizedBox(height: 3),
                      Text(
                        l.title != null ? l.question : l.questionVi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13, height: 1.3),
                      ),
                      if (l.qtype != null || l.sourceClass != 'original') ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (l.qtype != null) Pill(qtypeLabel(l.kind, l.qtype), color: color),
                            if (l.sourceClass != 'original') SourceBadge(l.sourceClass),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  children: [
                    StatusDot(l.status),
                    if (l.bookmarked) ...[const SizedBox(height: 6), Icon(Icons.bookmark_rounded, size: 18, color: color)],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large hub button.
class HubTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;
  const HubTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: badge == null
                        ? const SizedBox.shrink()
                        : Text(
                            badge!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: TextStyle(color: color, fontWeight: FontWeight.w800),
                          ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HubGrid extends StatelessWidget {
  final List<Widget> children;
  const HubGrid({super.key, required this.children});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = MediaQuery.sizeOf(context).width > 600 ? 3 : 2;
      final tileWidth = (box.maxWidth - 10 * (columns - 1)) / columns;
      // Tiles keep their 1.25 aspect ratio, but grow when large system font sizes need more room for the
      // two-line title and subtitle (otherwise the text is clipped at the bottom of the tile).
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final height = math.max(tileWidth / 1.25, 72 + 76 * scale);
      return GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: height,
        ),
        children: children,
      );
    },
  );
}

/// Disclaimer shown on forecast screens.
class ForecastDisclaimer extends StatelessWidget {
  const ForecastDisclaimer({super.key});
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.amber.withValues(alpha: 0.10),
    child: const Padding(
      padding: EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.amber),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'IELTS không công bố đề thi. Các chủ đề ở đây là chủ đề do thí sinh báo cáo hoặc dự đoán của các trang luyện thi '
              '(bên thứ ba), kèm ngày kiểm tra nguồn. Không có chủ đề nào được đảm bảo sẽ xuất hiện. Câu hỏi chi tiết, bài mẫu và '
              'bản dịch đều do ứng dụng tự biên soạn.',
              style: TextStyle(height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}
