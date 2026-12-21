import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cadence_tracker.dart';

final cadenceTrackerProvider = Provider<CadenceTracker>((ref) => CadenceTracker());

final cadenceSpmProvider = Provider<int?>((ref) {
  return ref.watch(cadenceTrackerProvider).currentSpm;
});
