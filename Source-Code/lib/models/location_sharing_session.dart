enum LocationSessionStatus { active, expired, revoked }

/// Temporary, time-boxed location sharing session between owner and sitter.
class LocationSharingSession {
  final String id;
  final String sitRequestId;
  final String sharedByUserId;
  final String sharedWithUserId;
  final String? note;
  final double? approximateLatitude;
  final double? approximateLongitude;
  final DateTime startedAt;
  final DateTime expiresAt;
  final LocationSessionStatus status;

  const LocationSharingSession({
    required this.id,
    required this.sitRequestId,
    required this.sharedByUserId,
    required this.sharedWithUserId,
    this.note,
    this.approximateLatitude,
    this.approximateLongitude,
    required this.startedAt,
    required this.expiresAt,
    this.status = LocationSessionStatus.active,
  });

  bool isActiveAt(DateTime now) =>
      status == LocationSessionStatus.active && now.isBefore(expiresAt);

  Map<String, dynamic> toJson({bool includeCoordinates = false}) => {
        'id': id,
        'sitRequestId': sitRequestId,
        'sharedByUserId': sharedByUserId,
        'sharedWithUserId': sharedWithUserId,
        'note': note,
        if (includeCoordinates) 'approximateLatitude': approximateLatitude,
        if (includeCoordinates) 'approximateLongitude': approximateLongitude,
        'startedAt': startedAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'status': status.name,
      };

  factory LocationSharingSession.fromJson(Map<String, dynamic> json) =>
      LocationSharingSession(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        sharedByUserId: json['sharedByUserId'] as String,
        sharedWithUserId: json['sharedWithUserId'] as String,
        note: json['note'] as String?,
        approximateLatitude:
            (json['approximateLatitude'] as num?)?.toDouble(),
        approximateLongitude:
            (json['approximateLongitude'] as num?)?.toDouble(),
        startedAt: DateTime.parse(json['startedAt'] as String),
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        status: LocationSessionStatus.values
            .byName(json['status'] as String? ?? 'active'),
      );
}
