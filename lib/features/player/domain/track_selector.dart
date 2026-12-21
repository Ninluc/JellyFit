import '../../../core/domain/models/song.dart';

class TrackSelector {
  const TrackSelector();

  Song? select({
    required Iterable<Song> tracks,
    required int? cadenceSpm,
    String? currentItemId,
  }) {
    final eligible = tracks.where((song) =>
        song.isCached && song.bpm != null && song.bpm! > 0 &&
        song.itemId != currentItemId).toList();
    if (eligible.isEmpty) return null;
    eligible.sort((left, right) {
      final leftDistance = cadenceSpm == null
          ? 0
          : (left.bpm! - cadenceSpm).abs();
      final rightDistance = cadenceSpm == null
          ? 0
          : (right.bpm! - cadenceSpm).abs();
      final comparison = leftDistance.compareTo(rightDistance);
      return comparison != 0
          ? comparison
          : left.itemId.compareTo(right.itemId);
    });
    return eligible.first;
  }
}
