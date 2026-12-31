enum ChecklistCategory { daily, weekly, plants, pets, parcels, arrival, departure }

class ChecklistItem {
  final String id;
  final String title;
  final String details;
  final bool isDone;
  final DateTime? completedAt;
  final String? completedByUserId;

  const ChecklistItem({
    required this.id,
    required this.title,
    this.details = '',
    this.isDone = false,
    this.completedAt,
    this.completedByUserId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'details': details,
        'isDone': isDone,
        'completedAt': completedAt?.toIso8601String(),
        'completedByUserId': completedByUserId,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        details: json['details'] as String? ?? '',
        isDone: json['isDone'] as bool? ?? false,
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        completedByUserId: json['completedByUserId'] as String?,
      );
}

class Checklist {
  final String id;
  final String sitRequestId;
  final String title;
  final ChecklistCategory category;
  final List<ChecklistItem> items;
  final DateTime updatedAt;

  const Checklist({
    required this.id,
    required this.sitRequestId,
    required this.title,
    this.category = ChecklistCategory.daily,
    this.items = const [],
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'title': title,
        'category': category.name,
        'items': items.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Checklist.fromJson(Map<String, dynamic> json) => Checklist(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        title: json['title'] as String,
        category: ChecklistCategory.values
            .byName(json['category'] as String? ?? 'daily'),
        items: (json['items'] as List<dynamic>? ?? const [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
