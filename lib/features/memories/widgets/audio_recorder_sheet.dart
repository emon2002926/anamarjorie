import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../services/voice_recorder.dart';
import 'audio_player_tile.dart';

/// Longest voice memory in seconds while the plan is not known. Recording stops
/// by itself at this point.
const int kMaxAudioSeconds = 5 * 60;

/// "1:05" for 65 seconds.
String formatAudioDuration(Duration d) {
  final minutes = d.inMinutes;
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Opens the recorder; resolves to the recording, or null if cancelled.
Future<VoiceRecording?> showAudioRecorderSheet({
  VoiceRecorder? recorder,
  int maxSeconds = kMaxAudioSeconds,
}) {
  return Get.bottomSheet<VoiceRecording>(
    AudioRecorderSheet(
      recorder: recorder ?? RecordVoiceRecorder(),
      maxSeconds: maxSeconds,
    ),
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
  );
}

enum _Phase { idle, recording, recorded }

/// Deletes a small temporary recording; never throws.
void _discard(File? file) {
  try {
    if (file != null && file.existsSync()) file.deleteSync();
  } catch (_) {}
}

class AudioRecorderSheet extends StatefulWidget {
  const AudioRecorderSheet({
    super.key,
    required this.recorder,
    this.maxSeconds = kMaxAudioSeconds,
  });

  final VoiceRecorder recorder;

  /// What the plan allows.
  final int maxSeconds;

  @override
  State<AudioRecorderSheet> createState() => _AudioRecorderSheetState();
}

class _AudioRecorderSheetState extends State<AudioRecorderSheet> {
  _Phase _phase = _Phase.idle;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  File? _file;
  bool _busy = false;

  /// Why nothing was recorded. Shown inside the sheet: a message at the bottom
  /// of the page would be hidden behind it.
  String? _problem;

  bool _closing = false;

  /// The question "Delete this recording?" is open.
  bool _asking = false;
  Future<void>? _pending;
  late final VoiceRecorder _recorder = widget.recorder;

  @override
  void dispose() {
    _closing = true;
    _timer?.cancel();
    unawaited(_release(_recorder));
    super.dispose();
  }

  Future<void> _release(VoiceRecorder recorder) async {
    try {
      await _pending;
      if (_phase == _Phase.recording) await recorder.cancel();
    } finally {
      _discard(_file);
      await recorder.dispose();
    }
  }

  void _recordAction() {
    if (_busy || _closing) return;
    _pending = _phase == _Phase.recording ? _stop() : _start();
  }

  Future<void> _start() async {
    // It must not be recorded too.
    pauseVoiceMemories();
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final allowed = await _recorder.requestPermission();
      if (_closing) return;
      if (!allowed) {
        _problem = MemoriesStrings.get('audio_mic_needed');
        return;
      }
      await _recorder.start();
      _phase = _Phase.recording;
      if (_closing) return;
      _elapsed = Duration.zero;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsed += const Duration(seconds: 1));
        if (_elapsed.inSeconds >= widget.maxSeconds) _recordAction();
      });
    } catch (_) {
      _problem = MemoriesStrings.get('audio_start_failed');
    } finally {
      if (!_closing) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    if (_phase != _Phase.recording || _busy) return;
    _timer?.cancel();
    setState(() => _busy = true);
    try {
      final file = await _recorder.stop();
      _phase = _Phase.idle;
      if (_closing) {
        _discard(file);
        return;
      }
      if (file == null || _elapsed.inSeconds < 1) {
        _discard(file);
        _problem = MemoriesStrings.get('audio_too_short');
        return;
      }
      _file = file;
      if (mounted) setState(() => _phase = _Phase.recorded);
    } catch (_) {
      _problem = MemoriesStrings.get('audio_save_failed');
      _phase = _Phase.idle;
    } finally {
      if (!_closing) setState(() => _busy = false);
    }
  }

  /// Something was said that closing or starting over would throw away.
  bool get _hasRecording =>
      _phase == _Phase.recorded ||
      _phase == _Phase.recording && _elapsed.inSeconds >= 1;

  /// True when the user wants the recording gone. It can't be made again.
  Future<bool> _sureToDiscard() async {
    if (_asking) return false;
    _asking = true;
    try {
      return await AppDialog.confirm(
        title: MemoriesStrings.get('audio_discard_title'),
        message: MemoriesStrings.get('audio_discard_body'),
        confirmLabel: MemoriesStrings.get('delete_confirm'),
        cancelLabel: MemoriesStrings.get('delete_keep'),
        destructive: true,
      );
    } finally {
      _asking = false;
    }
  }

  Future<void> _retake() async {
    if (!await _sureToDiscard() || !mounted || _closing) return;
    final file = _file;
    _file = null;
    _discard(file);
    if (mounted) setState(() => _phase = _Phase.idle);
  }

  Future<void> _cancel() async {
    if (_closing) return;
    if (_hasRecording && !await _sureToDiscard()) return;
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    pauseVoiceMemories();
    Navigator.of(context).pop();
  }

  void _use() {
    final file = _file;
    _file = null;
    _closing = true;
    pauseVoiceMemories();
    Navigator.of(
      context,
    ).pop(file == null ? null : VoiceRecording(file, _elapsed));
  }

  @override
  Widget build(BuildContext context) {
    final recording = _phase == _Phase.recording;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          context.w(24),
          context.h(20),
          context.w(24),
          context.h(24) + MediaQuery.of(context).padding.bottom,
        ),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(context.w(24)),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.w(40),
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: context.h(18)),
            Text(
              switch (_phase) {
                _Phase.idle => MemoriesStrings.get('audio_title_idle'),
                _Phase.recording => MemoriesStrings.get(
                  'audio_title_recording',
                ),
                _Phase.recorded => MemoriesStrings.get('audio_title_recorded'),
              },
              style: TextStyle(
                fontFamily: AppFonts.title,
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: context.h(6)),
            if (_problem case final problem? when _phase == _Phase.idle)
              Semantics(
                liveRegion: true,
                child: Text(
                  problem,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: AppColors.error,
                  ),
                ),
              )
            else
              Text(
                _phase == _Phase.idle
                    ? MemoriesStrings.get(
                        widget.maxSeconds == 60
                            ? 'audio_up_to_one'
                            : 'audio_up_to',
                        {'minutes': '${widget.maxSeconds ~/ 60}'},
                      )
                    : recording
                    ? '${formatAudioDuration(_elapsed)} / '
                          '${formatAudioDuration(Duration(seconds: widget.maxSeconds))}'
                    : formatAudioDuration(_elapsed),
                key: const Key('audio_timer'),
                style: TextStyle(
                  fontSize: context.sp(_phase == _Phase.idle ? 15.5 : 30),
                  color: recording
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            SizedBox(height: context.h(20)),
            // Hear it before keeping it.
            if (_phase == _Phase.recorded)
              if (_file case final file?) ...[
                AudioPlayerTile(
                  key: ValueKey(file.path),
                  // No saved recording has this number.
                  id: -1,
                  url: Uri.file(file.path).toString(),
                ),
                SizedBox(height: context.h(20)),
              ],
            if (_phase == _Phase.recorded)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('audio_retake'),
                      onPressed: _retake,
                      child: Text(MemoriesStrings.get('audio_retake')),
                    ),
                  ),
                  SizedBox(width: context.w(12)),
                  Expanded(
                    child: FilledButton(
                      key: const Key('audio_use'),
                      onPressed: _use,
                      child: Text(MemoriesStrings.get('audio_add')),
                    ),
                  ),
                ],
              )
            else
              GestureDetector(
                key: const Key('audio_record_button'),
                onTap: _recordAction,
                child: Container(
                  width: context.w(72),
                  height: context.w(72),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: recording ? AppColors.error : AppColors.primary,
                  ),
                  child: Icon(
                    recording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: context.sp(34),
                  ),
                ),
              ),
            SizedBox(height: context.h(12)),
            TextButton(
              key: const Key('audio_cancel'),
              onPressed: _cancel,
              child: Text(
                CommonStrings.get('cancel'),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
