import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/core/domain/models/song.dart';
import 'package:jellyfit/features/cadence/domain/cadence_tracker.dart';
import 'package:jellyfit/features/player/domain/track_selector.dart';

void main() {
  test('calculates cadence from counter deltas', () {
    final tracker = CadenceTracker();
    final start = DateTime(2026, 1, 1);
    tracker.addSample(StepSample(totalSteps: 100, timestamp: start));
    tracker.addSample(StepSample(
      totalSteps: 120,
      timestamp: start.add(const Duration(minutes: 1)),
    ));
    expect(tracker.currentSpm, 20);
  });

  test('resets safely when the device counter goes backwards', () {
    final tracker = CadenceTracker();
    final start = DateTime(2026, 1, 1);
    tracker.addSample(StepSample(totalSteps: 100, timestamp: start));
    tracker.addSample(StepSample(totalSteps: 2, timestamp: start.add(const Duration(minutes: 1))));
    expect(tracker.currentSpm, isNull);
  });

  test('selects the closest cached BPM deterministically and skips current', () {
    const songs = [
      Song(itemId: 'b', title: 'B', artist: '', album: '', duration: '', bpm: 124, localAudioUri: 'file:///b'),
      Song(itemId: 'a', title: 'A', artist: '', album: '', duration: '', bpm: 116, localAudioUri: 'file:///a'),
      Song(itemId: 'missing', title: 'M', artist: '', album: '', duration: '', bpm: 120),
    ];
    expect(const TrackSelector().select(tracks: songs, cadenceSpm: 120, currentItemId: 'a')?.itemId, 'b');
  });
}
