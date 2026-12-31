/// Represents a home registered on HomeSitter.
///
/// Private fields (`fullAddress`, `entryInstructions`, `wifiDetails`,
/// `alarmNote`, `emergencyContact`) are omitted in [toPublicView] and when
/// `includePrivate` is false so unapproved users only see approximate area
/// and general care info.
class Home {
  final String id;
  final String ownerId;
  final String title;
  final String neighbourhood;
  final String description;
  final List<String> plantSummary;
  final List<String> petSummary;
  final bool acceptsParcels;
  final bool openToSwap;

  // Private home details — only visible to the owner or an accepted sitter.
  final String? fullAddress;
  final String? entryInstructions;
  final String? wifiDetails;
  final String? alarmNote;
  final String? emergencyContact;

  final DateTime createdAt;

  const Home({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.neighbourhood,
    this.description = '',
    this.plantSummary = const [],
    this.petSummary = const [],
    this.acceptsParcels = true,
    this.openToSwap = false,
    this.fullAddress,
    this.entryInstructions,
    this.wifiDetails,
    this.alarmNote,
    this.emergencyContact,
    required this.createdAt,
  });

  /// Returns a redacted copy safe for public listings and pending applicants.
  Home toPublicView() => Home(
        id: id,
        ownerId: ownerId,
        title: title,
        neighbourhood: neighbourhood,
        description: description,
        plantSummary: plantSummary,
        petSummary: petSummary,
        acceptsParcels: acceptsParcels,
        openToSwap: openToSwap,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson({bool includePrivate = false}) => {
        'id': id,
        'ownerId': ownerId,
        'title': title,
        'neighbourhood': neighbourhood,
        'description': description,
        'plantSummary': plantSummary,
        'petSummary': petSummary,
        'acceptsParcels': acceptsParcels,
        'openToSwap': openToSwap,
        if (includePrivate) 'fullAddress': fullAddress,
        if (includePrivate) 'entryInstructions': entryInstructions,
        if (includePrivate) 'wifiDetails': wifiDetails,
        if (includePrivate) 'alarmNote': alarmNote,
        if (includePrivate) 'emergencyContact': emergencyContact,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Home.fromJson(Map<String, dynamic> json) => Home(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String,
        title: json['title'] as String,
        neighbourhood: json['neighbourhood'] as String? ?? '',
        description: json['description'] as String? ?? '',
        plantSummary: List<String>.from(json['plantSummary'] ?? const []),
        petSummary: List<String>.from(json['petSummary'] ?? const []),
        acceptsParcels: json['acceptsParcels'] as bool? ?? true,
        openToSwap: json['openToSwap'] as bool? ?? false,
        fullAddress: json['fullAddress'] as String?,
        entryInstructions: json['entryInstructions'] as String?,
        wifiDetails: json['wifiDetails'] as String?,
        alarmNote: json['alarmNote'] as String?,
        emergencyContact: json['emergencyContact'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
