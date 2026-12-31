class User {
  final String id;
  final String displayName;
  final String neighbourhood;
  final String bio;
  final bool isTrustedNeighbour;
  final double? rating;
  final int completedSits;
  final String? contactEmail;
  final String? contactPhone;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.displayName,
    required this.neighbourhood,
    this.bio = '',
    this.isTrustedNeighbour = false,
    this.rating,
    this.completedSits = 0,
    this.contactEmail,
    this.contactPhone,
    required this.createdAt,
  });

  /// Returns a public-safe copy with private contact fields removed.
  User toPublicView() => User(
        id: id,
        displayName: displayName,
        neighbourhood: neighbourhood,
        bio: bio,
        isTrustedNeighbour: isTrustedNeighbour,
        rating: rating,
        completedSits: completedSits,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson({bool includePrivate = true}) => {
        'id': id,
        'displayName': displayName,
        'neighbourhood': neighbourhood,
        'bio': bio,
        'isTrustedNeighbour': isTrustedNeighbour,
        'rating': rating,
        'completedSits': completedSits,
        if (includePrivate) 'contactEmail': contactEmail,
        if (includePrivate) 'contactPhone': contactPhone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        displayName: json['displayName'] as String,
        neighbourhood: json['neighbourhood'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        isTrustedNeighbour: json['isTrustedNeighbour'] as bool? ?? false,
        rating: (json['rating'] as num?)?.toDouble(),
        completedSits: json['completedSits'] as int? ?? 0,
        contactEmail: json['contactEmail'] as String?,
        contactPhone: json['contactPhone'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
