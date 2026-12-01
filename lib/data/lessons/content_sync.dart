import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'lesson_store.dart';

Map<String, dynamic> _decode(String s) => jsonDecode(s) as Map<String, dynamic>;

class SyncReport {
  final bool rebuilt;
  final List<ImportResult> imported;

  /// Bundled packs that could not be imported (id → reason). The app still starts; a failed pack is retried on
  /// the next launch because its version was not recorded.
  final Map<String, String> failed;
  const SyncReport(this.rebuilt, this.imported, [this.failed = const {}]);
}

/// Keeps lessons.db in step with the packs bundled in the APK and the packs the user imported.
/// Fully offline: packs come from app assets or from files the user picks.
class ContentSync {
  final Database db;
  final Future<String> Function(String asset) loadAsset;
  final Directory? importedDir;

  ContentSync(this.db, {Future<String> Function(String asset)? loadAsset, this.importedDir})
    : loadAsset = loadAsset ?? rootBundle.loadString;

  LessonStore get store => LessonStore(db);

  Future<SyncReport> syncBundled() async {
    final rebuilt = await store.ensureSchema();
    final manifest = _decode(await loadAsset('assets/content/manifest.json'));
    final installed = await store.installedVersions();
    final results = <ImportResult>[];
    final failed = <String, String>{};
    for (final m in (manifest['packs'] as List).cast<Map<String, dynamic>>()) {
      final id = m['id'] as String;
      final version = m['version'] as int;
      if (!rebuilt && installed[id] != null && installed[id]! >= version) continue;
      // One broken pack must not stop the others (or the app) from loading; each import is atomic, so a failed
      // pack leaves its previous version in place.
      try {
        final text = await loadAsset(m['file'] as String);
        final pack = text.length > 200000 ? await compute(_decode, text) : _decode(text);
        results.add(await store.importPack(pack, origin: 'bundled', force: true));
      } catch (e) {
        failed[id] = '$e';
      }
    }
    if (rebuilt && importedDir != null && importedDir!.existsSync()) {
      for (final f in importedDir!.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
        try {
          results.add(await store.importPack(_decode(await f.readAsString()), origin: 'imported', force: true));
        } catch (_) {
          // a broken imported file must never block the app; it stays on disk for inspection
        }
      }
    }
    return SyncReport(rebuilt, results, failed);
  }

  /// Imports a pack file chosen by the user. The file is validated first; the import is atomic.
  Future<ImportResult> importUserPack(Uint8List bytes) async {
    Map<String, dynamic> pack;
    try {
      pack = await compute(_decode, utf8.decode(bytes));
    } catch (_) {
      throw PackException('Không đọc được tệp (cần tệp JSON của gói bài học).');
    }
    final result = await store.importPack(pack, origin: 'imported');
    if (!result.skipped && importedDir != null) {
      await importedDir!.create(recursive: true);
      final safe = (pack['id'] as String).replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
      await File(p.join(importedDir!.path, '$safe.json')).writeAsBytes(bytes, flush: true);
    }
    return result;
  }
}
