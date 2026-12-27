import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/core/design/tactile_music_widgets.dart';

void main() {
  testWidgets('AcrylicCdCase, WaveformProgressBar, FloatingGlassMiniPlayer, and TactileRotaryKnob render cleanly', (tester) async {
    double seekVal = 0.25;
    double knobVal = 0.5;
    bool playTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const AcrylicCdCase(
                  size: 180,
                  isPlaying: false,
                  labelText: 'Red Room',
                ),
                const SizedBox(height: 24),
                WaveformProgressBar(
                  progress: seekVal,
                  onSeek: (v) => seekVal = v,
                ),
                const SizedBox(height: 24),
                FloatingGlassMiniPlayer(
                  title: 'SomaFM · Groove Salad',
                  subtitle: 'Live Radio',
                  isPlaying: true,
                  onTogglePlay: () => playTapped = true,
                ),
                const SizedBox(height: 24),
                TactileRotaryKnob(
                  value: knobVal,
                  label: 'GAIN',
                  onChanged: (v) => knobVal = v,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Red Room'), findsOneWidget);
    expect(find.text('SomaFM · Groove Salad'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    expect(playTapped, isTrue);
  });
}
