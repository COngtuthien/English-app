import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_models.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_store.dart';
import 'package:ielts_vocabulary_master/domain/writing/writing_checker.dart';

void main() {
  group('word count', () {
    test('counts words and numbers like the IELTS rule', () {
      expect(wordCount(''), 0);
      expect(wordCount('In 2015, 42% of commuters drove.'), 6);
      expect(wordCount("It's a well-known fact."), 4);
      expect(countWords('One two\n\nthree'), 3);
    });

    test('paragraphs split on blank lines, or single lines when there are none', () {
      expect(splitParagraphs('A b.\n\nC d.\n\nE f.').length, 3);
      expect(splitParagraphs('A b.\nC d.\nE f.').length, 3);
      expect(splitParagraphs('   '), isEmpty);
    });
  });

  group('rule-based writing assistance (not a score)', () {
    test('Task 1: flags missing overview and short answers', () {
      final r = checkWriting('The chart shows sales. Sales rose from 10 to 20.', task: 1);
      expect(r.checks.any((c) => c.title.contains('Chưa đủ số từ') && c.level == CheckLevel.warn), isTrue);
      expect(r.checks.any((c) => c.title.contains('Chưa thấy overview')), isTrue);
      final ok = checkWriting('Overall, sales rose. ${'word ' * 160}', task: 1);
      expect(ok.checks.any((c) => c.title.contains('Có dấu hiệu overview')), isTrue);
    });

    test('Task 2: detects position, conclusion, contractions and repetition', () {
      final body = [
        'Some people say technology is harmful. I strongly believe that technology is useful for students.',
        'Technology helps students learn faster because technology gives access to information. ${'Students learn. ' * 30}',
        "Technology also connects people, and it's cheap. ${'People connect. ' * 30}",
        'In conclusion, technology is mostly positive.',
      ].join('\n\n');
      final r = checkWriting(body, task: 2);
      expect(r.paragraphs, 4);
      expect(r.checks.any((c) => c.title.contains('Mở bài có quan điểm')), isTrue);
      expect(r.checks.any((c) => c.title.contains('Có kết bài')), isTrue);
      expect(r.checks.any((c) => c.title.contains('Dạng viết tắt')), isTrue);
      expect(r.repeated.map((e) => e.$1), contains('technology'));
    });

    test('self-review checklist uses the official criteria names', () {
      expect(
        writingChecklist(1).map((e) => e.$2).toSet(),
        containsAll(['Task achievement', 'Coherence and cohesion', 'Lexical resource', 'Grammatical range and accuracy']),
      );
      expect(writingChecklist(2).map((e) => e.$2), contains('Task response'));
    });
  });

  group('keyword markers', () {
    test('parseMarked splits plain text and keywords, honouring explicit keys', () {
      final runs = parseMarked('Prices [[fell steadily]] and then [[plummeted to|plummet to]] 20.');
      expect(runs.where((r) => r.isKeyword).map((r) => r.keywordKey), ['fell steadily', 'plummet to']);
      expect(runs.map((r) => r.text).join(), 'Prices fell steadily and then plummeted to 20.');
      expect(normKey('Day-to-Day  Life'), 'day to day life');
    });

    test('Dart fingerprints equal the ones computed by the Python builder', () {
      final manifest = jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map<String, dynamic>;
      var checked = 0;
      for (final p in (manifest['packs'] as List)) {
        final pack = jsonDecode(File(p['file'] as String).readAsStringSync()) as Map<String, dynamic>;
        for (final l in (pack['lessons'] as List).cast<Map<String, dynamic>>()) {
          expect(LessonStore.fingerprint(l['kind'] as String, l['q'] as String), l['fp'], reason: l['id'] as String);
          checked++;
        }
      }
      expect(checked, greaterThan(0));
    });

    test('every Task 1 chart in the packs is renderable data', () {
      final pack = jsonDecode(File('assets/content/packs/writing-core.json').readAsStringSync()) as Map<String, dynamic>;
      for (final l in (pack['lessons'] as List).cast<Map<String, dynamic>>().where((l) => l['kind'] == 'T1')) {
        final chart = l['chart'] as Map<String, dynamic>;
        expect(['line', 'bar', 'pie', 'table', 'process', 'map', 'multi'], contains(chart['type']), reason: l['id'] as String);
      }
    });
  });
}
