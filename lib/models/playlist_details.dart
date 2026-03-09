import 'track.dart';

class PlaylistDetails {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<Track> tracks;

  PlaylistDetails({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.tracks,
  });

  factory PlaylistDetails.fromJson(Map<String, dynamic> json) {
    final tJson = json['tracks']?['items'] as List<dynamic>? ?? [];
    final tracks = tJson.map((e) => Track.fromJson(e)).toList();
    return PlaylistDetails(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: (json['images'] != null && (json['images'] as List).isNotEmpty)
          ? json['images'][0]['url']
          : '',
      tracks: tracks,
    );
  }
}
