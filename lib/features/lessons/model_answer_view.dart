import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../data/lessons/lesson_models.dart';
import 'lesson_providers.dart';
import 'lesson_widgets.dart';

/// Model answer / essay renderer.
///  * English: tap a keyword for its explanation; tap any other part of a sentence to see its translation.
///  * Vietnamese: the full translation, paragraph by paragraph.
///  * Bilingual: every paragraph followed by its translation (each can be collapsed).
///  * Sentence by sentence: EN + VI + commentary (role of the sentence, grammar, argument progression).
class ModelAnswerView extends StatefulWidget {
  final List<List<Sentence>> paragraphs;
  final TextMode mode;
  final double scale;
  final Color color;
  final void Function(String key) onKeyword;
  final bool showRoles;
  const ModelAnswerView({
    super.key,
    required this.paragraphs,
    required this.mode,
    required this.scale,
    required this.color,
    required this.onKeyword,
    this.showRoles = true,
  });

  @override
  State<ModelAnswerView> createState() => _ModelAnswerViewState();
}

class _ModelAnswerViewState extends State<ModelAnswerView> {
  final List<TapGestureRecognizer> _recs = [];
  (int, int)? _selected;
  final Set<int> _collapsed = {};

  @override
  void dispose() {
    _clearRecs();
    super.dispose();
  }

  void _clearRecs() {
    for (final r in _recs) {
      r.dispose();
    }
    _recs.clear();
  }

  TapGestureRecognizer _rec(VoidCallback f) {
    final r = TapGestureRecognizer()..onTap = f;
    _recs.add(r);
    return r;
  }

  TextStyle get _base => TextStyle(fontSize: 15.5 * widget.scale, height: 1.6, color: Theme.of(context).colorScheme.onSurface);

  List<InlineSpan> _sentenceSpans(Sentence s, int pi, int si, {bool selectable = true}) {
    final roleColor = widget.showRoles && s.role != null ? roleColors[s.role] : null;
    final selected = _selected == (pi, si);
    final bg = selected ? widget.color.withValues(alpha: 0.14) : roleColor?.withValues(alpha: 0.13);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final spans = <InlineSpan>[];
    for (final run in parseMarked(s.en)) {
      if (run.isKeyword) {
        spans.add(
          TextSpan(
            text: run.text,
            recognizer: _rec(() => widget.onKeyword(run.keywordKey!)),
            style: TextStyle(
              backgroundColor: widget.color.withValues(alpha: dark ? 0.30 : 0.18),
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: widget.color.withValues(alpha: 0.7),
              decorationStyle: TextDecorationStyle.dotted,
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: run.text,
            recognizer: selectable ? _rec(() => setState(() => _selected = selected ? null : (pi, si))) : null,
            style: bg == null ? null : TextStyle(backgroundColor: bg),
          ),
        );
      }
    }
    spans.add(const TextSpan(text: ' '));
    return spans;
  }

  Widget _translationBox(Sentence s) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: widget.color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.vi, style: TextStyle(fontSize: 14.5 * widget.scale, height: 1.5)),
          if (s.note != null) ...[
            const SizedBox(height: 6),
            Text(
              '💡 ${s.note}',
              style: TextStyle(fontSize: 13 * widget.scale, height: 1.45, color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Widget _roleLegend() {
    final roles = widget.paragraphs.expand((p) => p).map((s) => s.role).whereType<String>().toSet();
    if (roles.isEmpty || !widget.showRoles) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          for (final r in roles)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: roleColors[r]!.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 4),
                Text(roleLabels[r] ?? r, style: const TextStyle(fontSize: 12)),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _clearRecs();
    final cs = Theme.of(context).colorScheme;
    switch (widget.mode) {
      case TextMode.vi:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in widget.paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(p.map((s) => s.vi).join(' '), style: _base),
              ),
          ],
        );
      case TextMode.sentences:
        var n = 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _roleLegend(),
            for (var pi = 0; pi < widget.paragraphs.length; pi++) ...[
              if (widget.paragraphs.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 6),
                  child: Text(
                    'Đoạn ${pi + 1}',
                    style: TextStyle(fontWeight: FontWeight.w800, color: widget.color),
                  ),
                ),
              for (var si = 0; si < widget.paragraphs[pi].length; si++)
                Builder(
                  builder: (_) {
                    n++;
                    final s = widget.paragraphs[pi][si];
                    final rc = s.role == null ? null : roleColors[s.role];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border(left: BorderSide(color: rc ?? cs.outlineVariant, width: 3)),
                        color: (rc ?? cs.surfaceContainerHighest).withValues(alpha: 0.10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Câu $n',
                                style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
                              ),
                              if (s.role != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  roleLabels[s.role] ?? s.role!,
                                  style: TextStyle(fontSize: 11.5, color: rc, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text.rich(TextSpan(children: _sentenceSpans(s, pi, si, selectable: false)), style: _base),
                          Text(
                            s.vi,
                            style: TextStyle(fontSize: 14 * widget.scale, height: 1.5, color: cs.onSurfaceVariant),
                          ),
                          if (s.note != null) ...[
                            const SizedBox(height: 4),
                            Text('💡 ${s.note}', style: TextStyle(fontSize: 13 * widget.scale, height: 1.45)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
            ],
          ],
        );
      case TextMode.en:
      case TextMode.bilingual:
        final bi = widget.mode == TextMode.bilingual;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _roleLegend(),
            if (!bi)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Chạm vào một câu để xem bản dịch • chạm vào cụm được tô màu để xem giải thích',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
            for (var pi = 0; pi < widget.paragraphs.length; pi++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          for (var si = 0; si < widget.paragraphs[pi].length; si++) ..._sentenceSpans(widget.paragraphs[pi][si], pi, si),
                        ],
                      ),
                      style: _base,
                    ),
                    if (_selected != null && _selected!.$1 == pi) _translationBox(widget.paragraphs[pi][_selected!.$2]),
                    if (bi) ...[
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () => setState(() => _collapsed.contains(pi) ? _collapsed.remove(pi) : _collapsed.add(pi)),
                        child: Row(
                          children: [
                            Icon(
                              _collapsed.contains(pi) ? Icons.expand_more_rounded : Icons.expand_less_rounded,
                              size: 18,
                              color: widget.color,
                            ),
                            Text(
                              _collapsed.contains(pi) ? 'Hiện bản dịch đoạn ${pi + 1}' : 'Bản dịch đoạn ${pi + 1}',
                              style: TextStyle(fontSize: 12.5, color: widget.color, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      if (!_collapsed.contains(pi))
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.paragraphs[pi].map((s) => s.vi).join(' '),
                            style: TextStyle(fontSize: 14.5 * widget.scale, height: 1.55, color: cs.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
          ],
        );
    }
  }
}
