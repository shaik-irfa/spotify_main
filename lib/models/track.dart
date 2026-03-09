class Track {
  final String id;
  final String name;
  final String artist;
  final int durationMs;
  final String? previewUrl;

  Track({
    required this.id,
    required this.name,
    required this.artist,
    required this.durationMs,
    required this.previewUrl,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    // For playlist API, track object is nested: item['track']
    final obj = json['track'] ?? json;
    final artists = obj['artists'] as List<dynamic>? ?? [];
    final artistName = artists.isNotEmpty ? artists[0]['name'] ?? '' : '';
    return Track(
      id: obj['id'] ?? '',
      name: obj['name'] ?? '',
      artist: artistName,
      durationMs: obj['duration_ms'] ?? obj['durationMs'] ?? 0,
      previewUrl: obj['preview_url'],
    );
  }

  String get durationLabel {
    final totalSeconds = durationMs ~/ 1000;
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    final sStr = s < 10 ? '0$s' : '$s';
    return '$m:$sStr';
  }
}
