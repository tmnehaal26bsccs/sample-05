class HouseManualSection {
  final String title;
  final String content;
  final bool isPrivate;

  const HouseManualSection({
    required this.title,
    required this.content,
    this.isPrivate = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'content': content,
        'isPrivate': isPrivate,
      };

  factory HouseManualSection.fromJson(Map<String, dynamic> json) =>
      HouseManualSection(
        title: json['title'] as String,
        content: json['content'] as String? ?? '',
        isPrivate: json['isPrivate'] as bool? ?? false,
      );
}

/// House manual attached to a [Home].
///
/// Sections marked [HouseManualSection.isPrivate] are excluded from
/// [toVisibleSections] when the viewer is not the owner or accepted sitter.
class HouseManual {
  final String id;
  final String homeId;
  final String title;
  final List<HouseManualSection> sections;
  final DateTime updatedAt;

  const HouseManual({
    required this.id,
    required this.homeId,
    required this.title,
    this.sections = const [],
    required this.updatedAt,
  });

  List<HouseManualSection> toVisibleSections({required bool includePrivate}) =>
      includePrivate
          ? sections
          : sections.where((s) => !s.isPrivate).toList();

  Map<String, dynamic> toJson({bool includePrivate = false}) => {
        'id': id,
        'homeId': homeId,
        'title': title,
        'sections': toVisibleSections(includePrivate: includePrivate)
            .map((e) => e.toJson())
            .toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory HouseManual.fromJson(Map<String, dynamic> json) => HouseManual(
        id: json['id'] as String,
        homeId: json['homeId'] as String,
        title: json['title'] as String,
        sections: (json['sections'] as List<dynamic>? ?? const [])
            .map((e) => HouseManualSection.fromJson(e as Map<String, dynamic>))
            .toList(),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
