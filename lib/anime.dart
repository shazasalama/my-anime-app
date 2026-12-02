class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final num? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = _asMap(data['attributes']);

    final posterImage = _asMap(attributes['posterImage']);

    final id = data['id']?.toString() ?? '';

    final title = attributes['canonicalTitle'];
    final slug = attributes['slug'];

    final description = attributes['description'];
    final averageRating = attributes['averageRating'];
    final episodes = attributes['episodeCount'];

    final imageUrl = posterImage['medium'];

    return Anime(
      id: id,
      name: title is String && title.trim().isNotEmpty
          ? title
          : slug is String && slug.trim().isNotEmpty
          ? slug
          : 'Unknown title',
      desc: description is String && description.trim().isNotEmpty
          ? description
          : 'No description',
      image: imageUrl is String ? imageUrl : '',
      rating: averageRating is String && averageRating.trim().isNotEmpty
          ? averageRating
          : 'N/A',
      episodeCount: episodes is num ? episodes : null,
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    return {};
  }
}
