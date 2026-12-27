class Song {
  const Song({
    this.itemId = '',
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    this.durationSeconds,
    this.bpm,
    this.audioExtension,
    this.localAudioUri,
    this.localArtworkUri,
  });

  final String itemId;
  final String title;
  final String artist;
  final String album;
  final String duration;
  final int? durationSeconds;
  final int? bpm;
  final String? audioExtension;
  final String? localAudioUri;
  final String? localArtworkUri;

  bool get isCached => localAudioUri != null;
}
