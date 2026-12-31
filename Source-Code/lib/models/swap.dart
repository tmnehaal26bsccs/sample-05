enum SwapStatus { proposed, accepted, active, completed, declined, cancelled }

class HouseSwap {
  final String id;
  final String sitRequestId;
  final String homeAId;
  final String ownerAId;
  final String homeBId;
  final String ownerBId;
  final DateTime startDate;
  final DateTime endDate;
  final String agreementNotes;
  final SwapStatus status;
  final DateTime createdAt;

  const HouseSwap({
    required this.id,
    required this.sitRequestId,
    required this.homeAId,
    required this.ownerAId,
    required this.homeBId,
    required this.ownerBId,
    required this.startDate,
    required this.endDate,
    this.agreementNotes = '',
    this.status = SwapStatus.proposed,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'homeAId': homeAId,
        'ownerAId': ownerAId,
        'homeBId': homeBId,
        'ownerBId': ownerBId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'agreementNotes': agreementNotes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HouseSwap.fromJson(Map<String, dynamic> json) => HouseSwap(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        homeAId: json['homeAId'] as String,
        ownerAId: json['ownerAId'] as String,
        homeBId: json['homeBId'] as String,
        ownerBId: json['ownerBId'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        agreementNotes: json['agreementNotes'] as String? ?? '',
        status:
            SwapStatus.values.byName(json['status'] as String? ?? 'proposed'),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
