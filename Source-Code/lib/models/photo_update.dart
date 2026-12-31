enum PhotoUpdateCategory { plants, pets, parcels, home, general }

class PhotoUpdate {
  final String id;
  final String sitRequestId;
  final String authorId;
  final PhotoUpdateCategory category;
  final String caption;
  final String? imagePath;
  final DateTime createdAt;

  const PhotoUpdate({
    required this.id,
    required this.sitRequestId,
    required this.authorId,
    this.category = PhotoUpdateCategory.general,
    required this.caption,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'authorId': authorId,
        'category': category.name,
        'caption': caption,
        'imagePath': imagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PhotoUpdate.fromJson(Map<String, dynamic> json) => PhotoUpdate(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        authorId: json['authorId'] as String,
        category: PhotoUpdateCategory.values
            .byName(json['category'] as String? ?? 'general'),
        caption: json['caption'] as String? ?? '',
        imagePath: json['imagePath'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
