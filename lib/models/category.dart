class CategorySummary {
  final String id;
  final String name;
  final String imageUrl;

  CategorySummary({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      id: json['id'] ?? json['href'] ?? '',
      name: json['name'] ?? '',
      imageUrl: (json['icons'] != null && (json['icons'] as List).isNotEmpty)
          ? json['icons'][0]['url']
          : '',
    );
  }
}
