import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'phone_screen.dart';

/// A finished recording, still only on this phone.
class VoiceRecording {
  const VoiceRecording(this.file, this.length);

  final File file;
  final Duration length;
}

/// Thin wrapper over the `record` plugin so the recorder sheet can be tested
/// with a fake.
abstract class VoiceRecorder {
  /// Asks for (or checks) the microphone permission.
  Future<bool> requestPermission();

  /// Starts recording to a new temporary .m4a file.
  Future<void> start();

  /// Stops and returns the recorded file, or null when nothing was recorded.
  Future<File?> stop();

  /// Stops and deletes whatever was recorded.
  Future<void> cancel();

  Future<void> dispose();
}

class RecordVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  String? _path;

  @override
  Future<bool> requestPermission() => _recorder.hasPermission();

  @override
  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    _path =
        '${dir.path}/memory_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 96000,
        sampleRate: 44100,
      ),
      path: _path!,
    );
    await PhoneScreen.keepOn(true);
  }

  @override
  Future<File?> stop() async {
    await PhoneScreen.keepOn(false);
    final path = await _recorder.stop() ?? _path;
    if (path == null) return null;
    final file = File(path);
    return await file.exists() ? file : null;
  }

  @override
  Future<void> cancel() async {
    await PhoneScreen.keepOn(false);
    await _recorder.cancel();
    final path = _path;
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    _path = null;
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
