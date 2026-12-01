import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Local-only voice recording for Speaking practice. Audio files stay in the app's private
/// documents folder (`recordings/`), are never uploaded, and can be deleted by the user.
/// The microphone permission is requested only when the learner taps "record".
class RecordingService {
  AudioRecorder? _rec;
  final AudioPlayer player = AudioPlayer();
  DateTime? _startedAt;
  String? _path;

  static Future<Directory> dir() async {
    final d = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'recordings'));
    await d.create(recursive: true);
    return d;
  }

  static Future<String> pathFor(String fileName) async => p.join((await dir()).path, fileName);

  bool get isRecording => _startedAt != null;

  /// Returns false when the user denied the microphone permission.
  Future<bool> start(String lessonId) async {
    final rec = _rec ??= AudioRecorder();
    if (!await rec.hasPermission()) return false;
    final safe = lessonId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final name = '${safe}_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _path = await pathFor(name);
    await rec.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, sampleRate: 22050, numChannels: 1), path: _path!);
    _startedAt = DateTime.now();
    return true;
  }

  /// Stops and returns (fileName, durationMs), or null if nothing was recorded.
  Future<(String, int)?> stop() async {
    final rec = _rec;
    if (rec == null || _startedAt == null) return null;
    final path = await rec.stop() ?? _path;
    final ms = DateTime.now().difference(_startedAt!).inMilliseconds;
    _startedAt = null;
    if (path == null || !File(path).existsSync()) return null;
    return (p.basename(path), ms);
  }

  Future<void> play(String fileName) async {
    await player.stop();
    await player.play(DeviceFileSource(await pathFor(fileName)));
  }

  Future<void> stopPlayback() => player.stop();

  static Future<void> deleteFile(String fileName) async {
    final f = File(await pathFor(fileName));
    if (await f.exists()) await f.delete();
  }

  Future<void> dispose() async {
    try {
      if (_startedAt != null) await _rec?.stop();
    } catch (_) {}
    await _rec?.dispose();
    await player.dispose();
  }
}
