class StepSample {
  const StepSample({required this.totalSteps, required this.timestamp});

  final int totalSteps;
  final DateTime timestamp;
}

class CadenceTracker {
  CadenceTracker({this.window = const Duration(minutes: 5)});

  final Duration window;
  final List<StepSample> _samples = [];

  void addSample(StepSample sample) {
    if (sample.totalSteps < 0 ||
        (_samples.isNotEmpty && sample.totalSteps < _samples.last.totalSteps)) {
      _samples.clear();
    }
    _samples.add(sample);
    final cutoff = sample.timestamp.subtract(window);
    _samples.removeWhere((value) => value.timestamp.isBefore(cutoff));
  }

  int? get currentSpm {
    if (_samples.length < 2) return null;
    final first = _samples.first;
    final last = _samples.last;
    final elapsed = last.timestamp.difference(first.timestamp).inMilliseconds;
    final steps = last.totalSteps - first.totalSteps;
    if (elapsed <= 0 || steps <= 0) return null;
    final spm = steps * Duration.millisecondsPerMinute / elapsed;
    if (!spm.isFinite || spm <= 0 || spm > 300) return null;
    return spm.round();
  }

  void clear() => _samples.clear();
}
