enum ApplicationStatus { pending, accepted, declined, withdrawn }

class SitApplication {
  final String id;
  final String sitRequestId;
  final String applicantId;
  final String message;
  final bool offersHouseSwap;
  final String? offeredHomeId;
  final ApplicationStatus status;
  final DateTime createdAt;

  const SitApplication({
    required this.id,
    required this.sitRequestId,
    required this.applicantId,
    this.message = '',
    this.offersHouseSwap = false,
    this.offeredHomeId,
    this.status = ApplicationStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'applicantId': applicantId,
        'message': message,
        'offersHouseSwap': offersHouseSwap,
        'offeredHomeId': offeredHomeId,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SitApplication.fromJson(Map<String, dynamic> json) => SitApplication(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        applicantId: json['applicantId'] as String,
        message: json['message'] as String? ?? '',
        offersHouseSwap: json['offersHouseSwap'] as bool? ?? false,
        offeredHomeId: json['offeredHomeId'] as String?,
        status: ApplicationStatus.values
            .byName(json['status'] as String? ?? 'pending'),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
