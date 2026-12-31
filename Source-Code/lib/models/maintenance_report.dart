enum IssueSeverity { low, medium, high, urgent }

enum MaintenanceStatus { open, acknowledged, inProgress, resolved }

class MaintenanceReport {
  final String id;
  final String sitRequestId;
  final String homeId;
  final String reportedByUserId;
  final String title;
  final String description;
  final IssueSeverity severity;
  final MaintenanceStatus status;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const MaintenanceReport({
    required this.id,
    required this.sitRequestId,
    required this.homeId,
    required this.reportedByUserId,
    required this.title,
    required this.description,
    this.severity = IssueSeverity.medium,
    this.status = MaintenanceStatus.open,
    this.photoPath,
    required this.createdAt,
    this.resolvedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'homeId': homeId,
        'reportedByUserId': reportedByUserId,
        'title': title,
        'description': description,
        'severity': severity.name,
        'status': status.name,
        'photoPath': photoPath,
        'createdAt': createdAt.toIso8601String(),
        'resolvedAt': resolvedAt?.toIso8601String(),
      };

  factory MaintenanceReport.fromJson(Map<String, dynamic> json) =>
      MaintenanceReport(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        homeId: json['homeId'] as String,
        reportedByUserId: json['reportedByUserId'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        severity: IssueSeverity.values
            .byName(json['severity'] as String? ?? 'medium'),
        status: MaintenanceStatus.values
            .byName(json['status'] as String? ?? 'open'),
        photoPath: json['photoPath'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        resolvedAt: json['resolvedAt'] != null
            ? DateTime.parse(json['resolvedAt'] as String)
            : null,
      );
}
