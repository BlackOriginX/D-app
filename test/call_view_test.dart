import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/driver_features/rides/widgets/call_view.dart';

void main() {
  Future<List<String>> open(
    WidgetTester tester,
    CallStage stage, {
    bool micDenied = false,
  }) async {
    final taps = <String>[];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: CallView(
          stage: stage,
          name: 'Asha',
          micDenied: micDenied,
          onEnd: () => taps.add('end'),
          onClose: () => taps.add('close'),
          onSpeaker: () => taps.add('speaker'),
          onMute: () => taps.add('mute'),
        ),
      ),
    );
    return taps;
  }

  testWidgets('a connected call shows the name and working controls', (
    tester,
  ) async {
    final taps = await open(tester, CallStage.connected);
    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_down_rounded));
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.tap(find.byIcon(Icons.call_end_rounded));
    expect(taps, ['speaker', 'mute', 'end']);
  });

  testWidgets('a ringing call has no simulation or online badge', (
    tester,
  ) async {
    await open(tester, CallStage.ringing);
    expect(find.text('Call Ringing....'), findsOneWidget);
    expect(find.textContaining('Simulate'), findsNothing);
    expect(find.text('Online'), findsNothing);
  });

  testWidgets('a refused microphone offers Settings', (tester) async {
    final taps = await open(tester, CallStage.ended, micDenied: true);
    expect(find.text('Open Settings'), findsOneWidget);
    await tester.tap(find.text('Done'));
    expect(taps, ['close']);
  });
}
