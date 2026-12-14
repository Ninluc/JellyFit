class DemoTrack {
  const DemoTrack({
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
  });

  final String title;
  final String artist;
  final String album;
  final String duration;
}

const demoTracks = <DemoTrack>[
  DemoTrack(
    title: 'Highway to Hell',
    artist: 'AC/DC',
    album: 'Highway to Hell',
    duration: '3:28',
  ),
  DemoTrack(
    title: 'Back In Black',
    artist: 'AC/DC',
    album: 'Back In Black',
    duration: '4:15',
  ),
  DemoTrack(
    title: 'Thunderstruck',
    artist: 'AC/DC',
    album: 'The Razors Edge',
    duration: '4:52',
  ),
  DemoTrack(
    title: 'You Shook Me All Night Long',
    artist: 'AC/DC',
    album: 'Back In Black',
    duration: '3:30',
  ),
];
