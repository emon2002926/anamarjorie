import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/features/memories/services/voice_recorder.dart';
import 'package:anamarjorie/features/memories/widgets/audio_recorder_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeRecorder implements VoiceRecorder {
  FakeRecorder({this.allowed = true, required this.dir});

  final bool allowed;
  final Directory dir;
  Completer<void>? startGate;
  int disposals = 0;
  int starts = 0;
  int cancels = 0;
  File? last;

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<void> start() async {
    if (startGate != null) await startGate!.future;
    starts++;
    last = File('${dir.path}/rec_$starts.m4a')..writeAsBytesSync([1, 2, 3]);
  }

  @override
  Future<File?> stop() async => last;

  @override
  Future<void> cancel() async {
    cancels++;
    if (last != null && last!.existsSync()) last!.deleteSync();
  }

  @override
  Future<void> dispose() async {
    disposals++;
  }
}

/// File deletion is real I/O, which FakeAsync never completes on its own.
Future<void> settleIo(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('rec_test'));
  tearDown(() => tmp.deleteSync(recursive: true));

  // The player on the "Keep this recording?" step has no phone to play on.
  setUp(
    () => TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.ryanheise.just_audio.methods'),
          (call) async => <String, dynamic>{},
        ),
  );

  // Opens the sheet from a button and stores what it resolves to.
  Future<ValueNotifier<VoiceRecording?>> open(
    WidgetTester tester,
    FakeRecorder recorder, {
    int maxSeconds = kMaxAudioSeconds,
  }) async {
    final result = ValueNotifier<VoiceRecording?>(null);
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result.value = await showAudioRecorderSheet(
                    recorder: recorder,
                    maxSeconds: maxSeconds,
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('formatAudioDuration', (tester) async {
    expect(formatAudioDuration(const Duration(seconds: 5)), '0:05');
    expect(formatAudioDuration(const Duration(seconds: 65)), '1:05');
    expect(formatAudioDuration(const Duration(minutes: 5)), '5:00');
  });

  testWidgets('record, stop and keep returns the file', (tester) async {
    final recorder = FakeRecorder(dir: tmp);
    final result = await open(tester, recorder);

    expect(find.text('Record a voice memory'), findsOneWidget);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump();
    expect(find.text('Recording…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(
      tester.widget<Text>(find.byKey(const Key('audio_timer'))).data,
      '0:03 / 5:00',
    );

    await tester.tap(find.byKey(const Key('audio_record_button'))); // stop
    await tester.pumpAndSettle();
    expect(find.text('Keep this recording?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('audio_use')));
    await tester.pumpAndSettle();
    expect(result.value?.file.path, recorder.last!.path);
    expect(result.value?.length, const Duration(seconds: 3));
    expect(recorder.last!.existsSync(), isTrue);
  });

  testWidgets('retake asks, then deletes the recording and starts over', (
    tester,
  ) async {
    final recorder = FakeRecorder(dir: tmp);
    await open(tester, recorder);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump(const Duration(seconds: 2));
    final first = recorder.last!;
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pumpAndSettle();

    // It can be heard before it is kept.
    expect(find.byKey(const Key('audio_play_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('audio_retake')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this recording?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(first.existsSync(), isTrue);
    expect(find.text('Keep this recording?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('audio_retake')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settleIo(tester);
    expect(first.existsSync(), isFalse);
    expect(find.text('Record a voice memory'), findsOneWidget);
  });

  testWidgets('cancel while recording asks, then discards the file', (
    tester,
  ) async {
    final recorder = FakeRecorder(dir: tmp);
    final result = await open(tester, recorder);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump(const Duration(seconds: 2));

    // The phone's back button asks too.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Recording…'), findsOneWidget);
    expect(recorder.cancels, 0);

    await tester.tap(find.byKey(const Key('audio_cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settleIo(tester);
    expect(recorder.cancels, greaterThanOrEqualTo(1));
    expect(recorder.last!.existsSync(), isFalse);
    expect(result.value, isNull);
    expect(find.byKey(const Key('audio_record_button')), findsNothing);
  });

  testWidgets('cancel during startup releases the late recording', (
    tester,
  ) async {
    final recorder = FakeRecorder(dir: tmp)..startGate = Completer<void>();
    await open(tester, recorder);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('audio_cancel')));
    await tester.pumpAndSettle();
    expect(recorder.disposals, 0);
    recorder.startGate!.complete();
    await tester.pump(const Duration(seconds: 2));
    expect(recorder.cancels, 1);
    expect(recorder.disposals, 1);
    expect(recorder.last!.existsSync(), isFalse);
  });

  testWidgets('a sub-second recording is rejected', (tester) async {
    final recorder = FakeRecorder(dir: tmp);
    await open(tester, recorder);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await settleIo(tester);
    expect(find.text('Record a voice memory'), findsOneWidget);
    // Said inside the sheet, not behind it.
    expect(
      find.descendant(
        of: find.byType(AudioRecorderSheet),
        matching: find.text('That recording was too short.'),
      ),
      findsOneWidget,
    );
    // It goes away with the next try.
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump();
    expect(find.text('That recording was too short.'), findsNothing);
    await tester.tap(find.byKey(const Key('audio_cancel')));
    await settleIo(tester);
    expect(recorder.last!.existsSync(), isFalse);
  });

  for (final (minutes, before) in const [
    (1, 'Up to 1 minute'),
    (5, 'Up to 5 minutes'),
    (10, 'Up to 10 minutes'),
  ]) {
    testWidgets('$minutes min: said before, and it stops by itself', (
      tester,
    ) async {
      final recorder = FakeRecorder(dir: tmp);
      final result = await open(tester, recorder, maxSeconds: minutes * 60);
      expect(find.text(before), findsOneWidget);
      await tester.tap(find.byKey(const Key('audio_record_button')));
      await tester.pump();
      for (var i = 0; i < minutes * 60 - 1; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('Recording…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Keep this recording?'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('audio_timer'))).data,
        '$minutes:00',
      );
      await tester.tap(find.byKey(const Key('audio_use')));
      await tester.pumpAndSettle();
      expect(result.value?.length, Duration(minutes: minutes));
    });
  }

  testWidgets('no microphone permission: never starts recording', (
    tester,
  ) async {
    final recorder = FakeRecorder(allowed: false, dir: tmp);
    await open(tester, recorder);
    await tester.tap(find.byKey(const Key('audio_record_button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(recorder.starts, 0);
    expect(find.text('Record a voice memory'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AudioRecorderSheet),
        matching: find.textContaining('Microphone access is needed'),
      ),
      findsOneWidget,
    );
  });
}
