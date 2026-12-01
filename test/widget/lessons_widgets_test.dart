import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ielts_vocabulary_master/app.dart';
import 'package:ielts_vocabulary_master/data/lessons/content_sync.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_models.dart';
import 'package:ielts_vocabulary_master/data/lessons/lesson_repository.dart';
import 'package:ielts_vocabulary_master/data/repositories/settings_repository.dart';
import 'package:ielts_vocabulary_master/domain/srs/srs_scheduler.dart';
import 'package:ielts_vocabulary_master/features/lessons/lesson_providers.dart';
import 'package:ielts_vocabulary_master/features/lessons/lesson_widgets.dart';
import 'package:ielts_vocabulary_master/providers.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_db.dart';

Future<void> pumpUntil(WidgetTester tester, Finder finder, {int maxTicks = 400}) async {
  for (var i = 0; i < maxTicks; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  late TestDb t;

  setUpAll(() async => initializeDateFormatting('vi'));

  setUp(() async {
    t = await TestDb.open(withLessons: true);
    await ContentSync(t.db.db, loadAsset: (p) => File(p).readAsString()).syncBundled();
  });
  tearDown(() => t.close());

  Future<ProviderContainer> pumpApp(WidgetTester tester, {String theme = 'light', Size size = const Size(1080, 2340)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(t.db),
        initialSettingsProvider.overrideWithValue(AppSettings(onboarded: true, userName: 'Lan', themeMode: theme)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const IeltsVocabularyApp()));
    await tester.pump(const Duration(milliseconds: 300));
    return container;
  }

  testWidgets('history keeps recordings of removed lessons with the original or a neutral title', (tester) async {
    final repo = LessonRepository(t.db.db, SrsScheduler(enableFuzzing: false));
    for (final id in ['p1-clothes-comfort-01', 'p1-never-known-99']) {
      final rec = await repo.addRecording(id, '$id.m4a', 15000);
      await repo.saveSpeakingSession(
        lessonId: id,
        part: 1,
        startedAt: DateTime.utc(2026, 11, 30),
        prepSeconds: 0,
        speakSeconds: 15,
        checklist: const {},
        recordingId: rec,
      );
    }
    final c = await pumpApp(tester);
    c.read(routerProvider).push('/speaking/history');
    await pumpUntil(tester, find.text('Bản ghi âm (2)'));
    expect(find.text('Do you prefer comfortable clothes or fashionable clothes?'), findsNWidgets(2)); // recording + session
    expect(find.text(kRetiredLessonLabel), findsNWidgets(2));
    expect(find.textContaining('câu hỏi đã gỡ khỏi thư viện'), findsWidgets);
    expect(find.byTooltip('Xóa bản ghi'), findsNWidgets(2));
    expect(find.byTooltip('Nghe lại'), findsNWidgets(2));

    // the practice route of a removed lesson shows its original question and recordings instead of a blank page
    c.read(routerProvider).push('/speaking/practice/p1-clothes-comfort-01');
    await pumpUntil(tester, find.textContaining('đã được gỡ khỏi thư viện'));
    expect(find.text('Do you prefer comfortable clothes or fashionable clothes?'), findsWidgets);
    await pumpUntil(tester, find.text('Bản ghi âm của bạn'));
    expect(find.text('Đã luyện 1 lần với câu hỏi này.'), findsOneWidget);
  });

  for (final scale in [1.3, 2.0]) {
    testWidgets('Speaking and Writing hubs lay out without overflow at text scale $scale on a small phone', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await pumpApp(tester, size: const Size(945, 1680)); // 360 × 640 dp
      c.read(routerProvider).push('/speaking');
      await pumpUntil(tester, find.text('IELTS Speaking'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(find.text('Part 3'), 300, scrollable: find.byType(Scrollable).last);
      expect(tester.takeException(), isNull);
      c.read(routerProvider).push('/writing');
      await pumpUntil(tester, find.text('IELTS Academic Writing'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(find.text('Task 2 – Essay'), 300, scrollable: find.byType(Scrollable).last);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Speaking hub shows Part 1/2/3 with lesson counts and opens a list', (tester) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).push('/speaking');
    await pumpUntil(tester, find.text('Part 1'));
    expect(find.textContaining('Part 2'), findsWidgets);
    expect(find.text('Part 3'), findsOneWidget);
    await tester.tap(find.text('Part 1'));
    await pumpUntil(tester, find.textContaining('bài •'));
  });

  testWidgets('Part 2 lesson: cue card, reveal model answer, keyword sheet saves a phrase', (tester) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).push('/lesson/p2-person-teacher');
    await pumpUntil(tester, find.text('Describe a teacher who has had a strong influence on you.'));
    expect(find.text('You should say:'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Hiện bài mẫu'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Hiện bài mẫu'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tiếng Anh'), findsOneWidget);
    await c.read(lessonPrefsProvider.notifier).set(const LessonPrefs(mode: TextMode.sentences));
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 6 && find.textContaining('Câu 1').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Câu 1'), findsOneWidget);

    // keyword bottom sheet (opened as a highlighted keyword tap does) → save to review + flashcards
    showKeywordSheet(tester.element(find.text('Speaking Part 2')), 'a sign of progress', lessonId: 'p2-person-teacher', area: 'speaking');
    await pumpUntil(tester, find.text('một dấu hiệu của sự tiến bộ'));
    for (var i = 0; i < 8 && find.text('Lưu vào từ vựng & flashcard').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.ensureVisible(find.text('Lưu vào từ vựng & flashcard'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Lưu vào từ vựng & flashcard'));
    await tester.pump(const Duration(milliseconds: 500));
    final saved = await t.db.db.query('saved_phrases');
    expect(saved.map((r) => r['phrase_key']), contains('a sign of progress'));
  });

  testWidgets('Task 1 lesson renders its chart from bundled data (dark mode)', (tester) async {
    final c = await pumpApp(tester, theme: 'dark');
    c.read(routerProvider).push('/lesson/t1-line-01');
    await pumpUntil(tester, find.byType(LineChart));
    expect(find.text('Coal'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Writing editor counts words live and autosaves a draft', (tester) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).push('/writing/editor?lesson=t2-edu-01');
    await pumpUntil(tester, find.textContaining('/ 250 từ'));
    await tester.enterText(find.byType(TextField).last, 'University should be free for poor students in 2026.');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('9 / 250 từ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    final drafts = await t.db.db.query('writing_drafts');
    expect(drafts.single['word_count'], 9);
    expect(drafts.single['lesson_id'], 't2-edu-01');
  });

  testWidgets('Forecast screen shows the disclaimer, periods and source class', (tester) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).push('/forecast/speaking');
    await pumpUntil(tester, find.textContaining('IELTS không công bố đề thi'));
    expect(find.textContaining('Tháng 9 – 12/2026'), findsOneWidget);
    for (var i = 0; i < 4 && find.textContaining('Thí sinh báo cáo (bên thứ ba)').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.textContaining('Thí sinh báo cáo (bên thứ ba)'), findsWidgets);
  });

  testWidgets('Small screen: Part 1 lesson renders without overflow', (tester) async {
    final c = await pumpApp(tester, size: const Size(945, 1680)); // 360 × 640 dp
    c.read(routerProvider).push('/lesson/p1-work-01');
    await pumpUntil(tester, find.text('Do you work or are you a student?'));
    expect(tester.takeException(), isNull);
  });
}
