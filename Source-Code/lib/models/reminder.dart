enum ReminderType { plants, pets, parcel, maintenance, general }

class Reminder {
  final String id;
  final String sitRequestId;
  final String title;
  final String notes;
  final ReminderType type;
  final DateTime dueAt;
  final bool isRecurring;
  final String? recurrenceRule;
  final bool isCompleted;
  final DateTime? completedAt;

  const Reminder({
    required this.id,
    required this.sitRequestId,
    required this.title,
    this.notes = '',
    this.type = ReminderType.general,
    required this.dueAt,
    this.isRecurring = false,
    this.recurrenceRule,
    this.isCompleted = false,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'title': title,
        'notes': notes,
        'type': type.name,
        'dueAt': dueAt.toIso8601String(),
        'isRecurring': isRecurring,
        'recurrenceRule': recurrenceRule,
        'isCompleted': isCompleted,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        type: ReminderType.values.byName(json['type'] as String? ?? 'general'),
        dueAt: DateTime.parse(json['dueAt'] as String),
        isRecurring: json['isRecurring'] as bool? ?? false,
        recurrenceRule: json['recurrenceRule'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
      );
}
