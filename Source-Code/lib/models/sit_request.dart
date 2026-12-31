enum SitRequestMode { oneWay, houseSwap }

enum SitRequestStatus { open, accepted, active, completed, cancelled }

class SitRequest {
  final String id;
  final String homeId;
  final String ownerId;
  final String? acceptedSitterId;
  final String title;
  final String notes;
  final DateTime startDate;
  final DateTime endDate;
  final SitRequestMode mode;
  final SitRequestStatus status;
  final List<String> responsibilities;
  final DateTime createdAt;

  const SitRequest({
    required this.id,
    required this.homeId,
    required this.ownerId,
    this.acceptedSitterId,
    required this.title,
    this.notes = '',
    required this.startDate,
    required this.endDate,
    this.mode = SitRequestMode.oneWay,
    this.status = SitRequestStatus.open,
    this.responsibilities = const [],
    required this.createdAt,
  });

  bool canViewPrivateHome(String userId) =>
      userId == ownerId ||
      (acceptedSitterId == userId &&
          (status == SitRequestStatus.accepted ||
              status == SitRequestStatus.active));

  Map<String, dynamic> toJson() => {
        'id': id,
        'homeId': homeId,
        'ownerId': ownerId,
        'acceptedSitterId': acceptedSitterId,
        'title': title,
        'notes': notes,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'mode': mode.name,
        'status': status.name,
        'responsibilities': responsibilities,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SitRequest.fromJson(Map<String, dynamic> json) => SitRequest(
        id: json['id'] as String,
        homeId: json['homeId'] as String,
        ownerId: json['ownerId'] as String,
        acceptedSitterId: json['acceptedSitterId'] as String?,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        mode: SitRequestMode.values.byName(json['mode'] as String? ?? 'oneWay'),
        status:
            SitRequestStatus.values.byName(json['status'] as String? ?? 'open'),
        responsibilities:
            List<String>.from(json['responsibilities'] ?? const []),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
