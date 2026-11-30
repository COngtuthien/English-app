/// Deterministic, offline writing assistance. It reports only things that can be detected
/// reliably (length, paragraphs, repetition, some structural signals). It is NOT an IELTS
/// score and never estimates a band.
class WritingCheck {
  final String title;
  final String detail;
  final CheckLevel level;
  const WritingCheck(this.title, this.detail, this.level);
}

enum CheckLevel { ok, info, warn }

class WritingReport {
  final int words;
  final int paragraphs;
  final int sentences;
  final double avgSentenceLength;
  final List<(String, int)> repeated;
  final List<WritingCheck> checks;
  const WritingReport(this.words, this.paragraphs, this.sentences, this.avgSentenceLength, this.repeated, this.checks);
}

const _stop = {
  'the',
  'a',
  'an',
  'and',
  'or',
  'but',
  'of',
  'to',
  'in',
  'on',
  'at',
  'for',
  'with',
  'by',
  'from',
  'as',
  'is',
  'are',
  'was',
  'were',
  'be',
  'been',
  'being',
  'it',
  'its',
  'this',
  'that',
  'these',
  'those',
  'they',
  'them',
  'their',
  'there',
  'which',
  'who',
  'whom',
  'whose',
  'what',
  'when',
  'where',
  'while',
  'than',
  'then',
  'so',
  'such',
  'can',
  'could',
  'will',
  'would',
  'should',
  'may',
  'might',
  'must',
  'have',
  'has',
  'had',
  'do',
  'does',
  'did',
  'not',
  'no',
  'more',
  'most',
  'some',
  'many',
  'much',
  'also',
  'into',
  'over',
  'other',
  'if',
  'because',
  'about',
  'between',
  'during',
  'after',
  'before',
  'both',
  'each',
  'all',
  'any',
  'i',
  'we',
  'you',
  'he',
  'she',
  'our',
  'my',
  'your',
  'his',
  'her',
  'one',
  'people',
  'percent',
  'per',
  'cent',
  'year',
  'years',
};

int wordCount(String text) => RegExp(r"[A-Za-z0-9][A-Za-z0-9'’-]*").allMatches(text).length;

List<String> splitParagraphs(String text) {
  final norm = text.replaceAll('\r\n', '\n').trim();
  if (norm.isEmpty) return const [];
  var parts = norm.split(RegExp(r'\n\s*\n')).map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
  // Many phone keyboards make a single line break per paragraph.
  if (parts.length == 1) parts = norm.split('\n').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
  return parts;
}

List<String> splitSentences(String text) =>
    text.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => wordCount(s) > 0).toList();

WritingReport checkWriting(String text, {required int task}) {
  final words = wordCount(text);
  final paras = splitParagraphs(text);
  final sentences = splitSentences(text);
  final avg = sentences.isEmpty ? 0.0 : words / sentences.length;
  final lower = text.toLowerCase();
  final counts = <String, int>{};
  for (final m in RegExp(r"[a-z][a-z'-]+").allMatches(lower)) {
    final w = m.group(0)!;
    if (w.length < 4 || _stop.contains(w)) continue;
    counts[w] = (counts[w] ?? 0) + 1;
  }
  final threshold = task == 1 ? 5 : 4;
  final repeated = counts.entries.where((e) => e.value >= threshold).map((e) => (e.key, e.value)).toList()
    ..sort((a, b) => b.$2.compareTo(a.$2));

  final checks = <WritingCheck>[];
  final min = task == 1 ? 150 : 250;
  if (words < min) {
    checks.add(
      WritingCheck('Chưa đủ số từ', 'Bài có $words từ; yêu cầu tối thiểu $min từ. Bài dưới mức tối thiểu sẽ bị trừ điểm.', CheckLevel.warn),
    );
  } else if (words > (task == 1 ? 220 : 340)) {
    checks.add(
      WritingCheck(
        'Bài khá dài',
        'Bài có $words từ. Viết dài hơn không được cộng điểm và dễ phát sinh lỗi; hãy ưu tiên chất lượng.',
        CheckLevel.info,
      ),
    );
  } else {
    checks.add(WritingCheck('Độ dài phù hợp', '$words từ (tối thiểu $min).', CheckLevel.ok));
  }

  final wantParas = task == 1 ? (3, 5) : (4, 6);
  if (paras.length < wantParas.$1) {
    checks.add(
      WritingCheck(
        'Ít đoạn văn',
        'Bài có ${paras.length} đoạn. ${task == 1 ? 'Task 1 thường gồm mở bài, overview và 2 đoạn chi tiết.' : 'Task 2 thường gồm mở bài, 2–3 đoạn thân bài và kết bài.'} Để một dòng trống giữa các đoạn.',
        CheckLevel.warn,
      ),
    );
  } else if (paras.length > wantParas.$2) {
    checks.add(WritingCheck('Nhiều đoạn ngắn', 'Bài có ${paras.length} đoạn – có thể đang chia ý quá vụn.', CheckLevel.info));
  } else {
    checks.add(WritingCheck('Bố cục đoạn', '${paras.length} đoạn.', CheckLevel.ok));
  }

  if (task == 1) {
    final overview = RegExp(
      r'\b(overall|in general|generally|it is (clear|evident|noticeable)|the most (striking|noticeable))\b',
    ).hasMatch(lower);
    checks.add(
      overview
          ? const WritingCheck('Có dấu hiệu overview', 'Tìm thấy cụm mở đầu overview (Overall / It is clear that…).', CheckLevel.ok)
          : const WritingCheck(
              'Chưa thấy overview',
              'Không tìm thấy cụm như "Overall," hay "It is clear that…". Overview là yêu cầu quan trọng của Task Achievement.',
              CheckLevel.warn,
            ),
    );
    if (RegExp(r'\b(i think|i believe|in my opinion|because of the government)\b').hasMatch(lower)) {
      checks.add(
        const WritingCheck('Có ý kiến cá nhân', 'Task 1 chỉ mô tả dữ liệu – không đưa ý kiến hoặc lý do ngoài biểu đồ.', CheckLevel.warn),
      );
    }
    final numbers = RegExp(r'\d').allMatches(text).length;
    if (numbers == 0 && words > 60) {
      checks.add(const WritingCheck('Thiếu số liệu', 'Bài chưa có số liệu cụ thể để minh họa các đặc điểm chính.', CheckLevel.warn));
    }
  } else {
    final first = paras.isEmpty ? '' : paras.first.toLowerCase();
    final last = paras.length < 2 ? '' : paras.last.toLowerCase();
    final position = RegExp(
      r'\b(i (strongly |firmly |partly |completely )?(believe|agree|disagree|think|would argue|am convinced)|in my (view|opinion)|this essay (will|argues)|i would argue)\b',
    ).hasMatch(first);
    checks.add(
      position
          ? const WritingCheck('Mở bài có quan điểm/hướng bài', 'Đoạn đầu có câu nêu quan điểm hoặc hướng triển khai.', CheckLevel.ok)
          : const WritingCheck(
              'Chưa rõ quan điểm ở mở bài',
              'Không tìm thấy câu nêu quan điểm trong đoạn đầu (ví dụ "I strongly believe that…", "This essay will argue…"). Với dạng Opinion/Discuss, quan điểm rõ ràng ảnh hưởng đến Task Response.',
              CheckLevel.info,
            ),
    );
    final concl = RegExp(r'\b(in conclusion|to conclude|to sum up|in summary|overall)\b').hasMatch(last);
    checks.add(
      concl
          ? const WritingCheck('Có kết bài', 'Đoạn cuối có cụm kết luận.', CheckLevel.ok)
          : const WritingCheck(
              'Chưa thấy kết bài rõ ràng',
              'Đoạn cuối chưa có cụm như "In conclusion,". Hãy tóm tắt lại quan điểm.',
              CheckLevel.info,
            ),
    );
    final contractions = RegExp(r"\b\w+n't\b|\b(i'm|it's|that's|there's|they're|we're|you're)\b").allMatches(lower).length;
    if (contractions > 0) {
      checks.add(
        WritingCheck(
          'Dạng viết tắt',
          'Có $contractions dạng viết tắt (don\'t, it\'s…). Văn học thuật nên viết đầy đủ: do not, it is.',
          CheckLevel.info,
        ),
      );
    }
  }
  final longSentences = sentences.where((s) => wordCount(s) > 45).length;
  if (longSentences > 0) {
    checks.add(
      WritingCheck('Câu quá dài', '$longSentences câu dài hơn 45 từ – dễ mất kiểm soát ngữ pháp. Cân nhắc tách câu.', CheckLevel.info),
    );
  }
  if (repeated.isNotEmpty) {
    checks.add(
      WritingCheck(
        'Từ lặp lại nhiều',
        '${repeated.take(5).map((e) => '"${e.$1}" ×${e.$2}').join(', ')} – thử dùng từ đồng nghĩa hoặc đại từ.',
        CheckLevel.info,
      ),
    );
  }
  return WritingReport(words, paras.length, sentences.length, avg, repeated, checks);
}

/// Guided self-review statements based on the official Writing criteria names (ielts.org).
List<(String, String, String)> writingChecklist(int task) => [
  if (task == 1) ...[
    ('ta1', 'Task achievement', 'Có overview nêu các xu hướng/đặc điểm chính.'),
    ('ta2', 'Task achievement', 'Chọn lọc số liệu quan trọng và có so sánh, không liệt kê mọi con số.'),
    ('ta3', 'Task achievement', 'Không đưa ý kiến hoặc lý do ngoài biểu đồ.'),
  ] else ...[
    ('tr1', 'Task response', 'Trả lời đủ mọi phần của đề và nêu quan điểm rõ ràng, nhất quán.'),
    ('tr2', 'Task response', 'Mỗi ý chính được giải thích và có ví dụ cụ thể.'),
    ('tr3', 'Task response', 'Kết bài tóm tắt quan điểm, không thêm ý mới.'),
  ],
  ('cc1', 'Coherence and cohesion', 'Mỗi đoạn có một ý trung tâm / câu chủ đề rõ ràng.'),
  ('cc2', 'Coherence and cohesion', 'Dùng từ nối đa dạng và tự nhiên, không lạm dụng.'),
  ('lr1', 'Lexical resource', 'Dùng collocation và từ vựng chính xác theo chủ đề; paraphrase đề bài.'),
  ('lr2', 'Lexical resource', 'Hạn chế lặp từ; kiểm tra chính tả.'),
  ('gr1', 'Grammatical range and accuracy', 'Có kết hợp câu đơn và câu phức (mệnh đề quan hệ, điều kiện, nhượng bộ…).'),
  ('gr2', 'Grammatical range and accuracy', 'Đã đọc lại để sửa lỗi thì, mạo từ, số ít/số nhiều, chia động từ.'),
];
