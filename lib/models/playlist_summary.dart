class PlaylistSummary {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  PlaylistSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  factory PlaylistSummary.fromJson(Map<String, dynamic> json) {
    return PlaylistSummary(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      imageUrl: (json['images'] != null && (json['images'] as List).isNotEmpty)
          ? json['images'][0]['url']
          : '',
      description: json['description'] ?? '',
    );
  }
}
