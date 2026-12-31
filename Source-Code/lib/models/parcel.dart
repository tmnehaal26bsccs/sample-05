enum ParcelStatus { expected, received, stored, handedOver }

class Parcel {
  final String id;
  final String sitRequestId;
  final String carrier;
  final String description;
  final DateTime? expectedDate;
  final DateTime? receivedAt;
  final String? storageLocation;
  final ParcelStatus status;
  final String? receivedByUserId;

  const Parcel({
    required this.id,
    required this.sitRequestId,
    required this.carrier,
    required this.description,
    this.expectedDate,
    this.receivedAt,
    this.storageLocation,
    this.status = ParcelStatus.expected,
    this.receivedByUserId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'carrier': carrier,
        'description': description,
        'expectedDate': expectedDate?.toIso8601String(),
        'receivedAt': receivedAt?.toIso8601String(),
        'storageLocation': storageLocation,
        'status': status.name,
        'receivedByUserId': receivedByUserId,
      };

  factory Parcel.fromJson(Map<String, dynamic> json) => Parcel(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        carrier: json['carrier'] as String? ?? '',
        description: json['description'] as String? ?? '',
        expectedDate: json['expectedDate'] != null
            ? DateTime.parse(json['expectedDate'] as String)
            : null,
        receivedAt: json['receivedAt'] != null
            ? DateTime.parse(json['receivedAt'] as String)
            : null,
        storageLocation: json['storageLocation'] as String?,
        status:
            ParcelStatus.values.byName(json['status'] as String? ?? 'expected'),
        receivedByUserId: json['receivedByUserId'] as String?,
      );
}
