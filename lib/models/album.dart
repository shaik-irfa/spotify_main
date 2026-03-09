import 'track.dart';

class Album {
  final String id;
  final String name;
  final String artist;
  final String imageUrl;
  final List<Track> tracks;

  Album({
    required this.id,
    required this.name,
    required this.artist,
    required this.imageUrl,
    required this.tracks,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    final items = json['tracks'] != null
        ? (json['tracks'] as Map)['items'] as List<dynamic>? ?? []
        : (json['tracks'] as List<dynamic>? ?? []);
    final tracks = items.map((e) => Track.fromJson(e)).toList();

    final artists = json['artists'] as List<dynamic>? ?? [];
    final artist = artists.isNotEmpty ? artists[0]['name'] ?? '' : '';

    return Album(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      artist: artist,
      imageUrl: (json['images'] != null && (json['images'] as List).isNotEmpty)
          ? json['images'][0]['url']
          : '',
      tracks: tracks,
    );
  }
}
