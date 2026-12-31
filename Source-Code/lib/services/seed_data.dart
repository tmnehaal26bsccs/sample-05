import '../models/models.dart';

/// Clearly fictional seed data for local development and demos.
/// Contains no real people, real contact details, or real addresses.
abstract final class SeedData {
  static final DateTime _baseDate = DateTime(2026, 12, 31, 9, 0);

  // Fictional families and sitters
  static final List<User> users = [
    User(
      id: 'user-family-1',
      displayName: 'The Maple Family',
      neighbourhood: 'Oakridge Lane (Fictional)',
      bio: 'We travel twice a year and love trading plant and cat care with neighbours.',
      isTrustedNeighbour: true,
      rating: 4.9,
      completedSits: 6,
      contactEmail: 'maple.family@example.invalid',
      contactPhone: '+00-000-000-0101',
      createdAt: _baseDate.subtract(const Duration(days: 180)),
    ),
    User(
      id: 'user-family-2',
      displayName: 'The Harbor Household',
      neighbourhood: 'Willow Creek (Fictional)',
      bio: 'Quiet townhouse with two balcony gardens and a friendly terrier.',
      isTrustedNeighbour: true,
      rating: 4.8,
      completedSits: 4,
      contactEmail: 'harbor.home@example.invalid',
      contactPhone: '+00-000-000-0102',
      createdAt: _baseDate.subtract(const Duration(days: 140)),
    ),
    User(
      id: 'user-sitter-1',
      displayName: 'Samira (Demo Sitter)',
      neighbourhood: 'Oakridge Lane (Fictional)',
      bio: 'Remote designer who enjoys morning dog walks and caring for houseplants.',
      isTrustedNeighbour: true,
      rating: 5.0,
      completedSits: 11,
      contactEmail: 'samira.demo@example.invalid',
      contactPhone: '+00-000-000-0201',
      createdAt: _baseDate.subtract(const Duration(days: 220)),
    ),
    User(
      id: 'user-sitter-2',
      displayName: 'Devon (Demo Sitter)',
      neighbourhood: 'Pinecrest Court (Fictional)',
      bio: 'Retired teacher available for parcel receiving and weekend home checks.',
      isTrustedNeighbour: true,
      rating: 4.9,
      completedSits: 8,
      contactEmail: 'devon.demo@example.invalid',
      contactPhone: '+00-000-000-0202',
      createdAt: _baseDate.subtract(const Duration(days: 160)),
    ),
  ];

  // Fictional homes (private details stay redacted in Home.toPublicView())
  static final List<Home> homes = [
    Home(
      id: 'home-1',
      ownerId: 'user-family-1',
      title: 'Sunny Terrace Flat',
      neighbourhood: 'Oakridge Lane (Fictional)',
      description: 'Two-bedroom flat with indoor ferns, herbs on the balcony, and a calm tabby cat.',
      plantSummary: const [
        'Living room monstera (water every 5 days)',
        'Balcony basil & mint (mist daily in warm weather)',
      ],
      petSummary: const [
        'Miso (tabby cat) — wet food morning & evening, fresh water daily',
      ],
      acceptsParcels: true,
      openToSwap: true,
      fullAddress: '101 Fictional Maple Row, Unit 2B (Demo Only)',
      entryInstructions: 'Collect spare key from lockbox after sit is accepted.',
      wifiDetails: 'Demo-Network (shown only to accepted sitter)',
      alarmNote: 'Panel is inside the hallway closet (demo note).',
      emergencyContact: 'Neighbour Desk: +00-000-000-0999 (Demo Only)',
      createdAt: _baseDate.subtract(const Duration(days: 150)),
    ),
    Home(
      id: 'home-2',
      ownerId: 'user-family-2',
      title: 'Willow Creek Townhouse',
      neighbourhood: 'Willow Creek (Fictional)',
      description: 'Cozy corner townhouse with patio planters and a playful small dog.',
      plantSummary: const [
        'Patio rosemary & lavender (water twice a week)',
        'Kitchen pothos (indirect light, water weekly)',
      ],
      petSummary: const [
        'Pip (terrier mix) — 20 min morning walk, evening meal at 6 PM',
      ],
      acceptsParcels: true,
      openToSwap: false,
      fullAddress: '204 Imaginary Harbor Walk (Demo Only)',
      entryInstructions: 'Side gate latch stays unlocked only during handover.',
      wifiDetails: 'Willow-Demo-WiFi (shown only to accepted sitter)',
      alarmNote: 'No active alarm; double-lock patio slider.',
      emergencyContact: 'Local Demo Vet: +00-000-000-0888 (Demo Only)',
      createdAt: _baseDate.subtract(const Duration(days: 120)),
    ),
  ];

  // Fictional sit requests
  static final List<SitRequest> sitRequests = [
    SitRequest(
      id: 'sit-1',
      homeId: 'home-1',
      ownerId: 'user-family-1',
      acceptedSitterId: 'user-sitter-1',
      title: 'New Year Plant & Cat Care',
      notes: 'Looking for someone to check on Miso, water the herbs, and hold two deliveries.',
      startDate: _baseDate.add(const Duration(days: 1)),
      endDate: _baseDate.add(const Duration(days: 6)),
      mode: SitRequestMode.oneWay,
      status: SitRequestStatus.accepted,
      responsibilities: const [
        'Feed Miso twice daily',
        'Water balcony herbs every other day',
        'Receive expected parcels and place in hallway bench',
      ],
      createdAt: _baseDate.subtract(const Duration(days: 10)),
    ),
    SitRequest(
      id: 'sit-2',
      homeId: 'home-2',
      ownerId: 'user-family-2',
      title: 'Weekend Dog Walk & Swap Option',
      notes: 'Short weekend sit; open to a reciprocal house swap later this quarter.',
      startDate: _baseDate.add(const Duration(days: 12)),
      endDate: _baseDate.add(const Duration(days: 15)),
      mode: SitRequestMode.houseSwap,
      status: SitRequestStatus.open,
      responsibilities: const [
        'Morning walk for Pip',
        'Water patio planters once',
        'Post one daily photo update',
      ],
      createdAt: _baseDate.subtract(const Duration(days: 5)),
    ),
  ];

  // Fictional reminders
  static final List<Reminder> reminders = [
    Reminder(
      id: 'rem-1',
      sitRequestId: 'sit-1',
      title: 'Feed Miso (morning)',
      notes: 'Half pouch of salmon wet food plus fresh water.',
      type: ReminderType.pets,
      dueAt: _baseDate.add(const Duration(days: 1, hours: 8)),
      isRecurring: true,
      recurrenceRule: 'DAILY',
    ),
    Reminder(
      id: 'rem-2',
      sitRequestId: 'sit-1',
      title: 'Water balcony herbs',
      notes: 'Light soak for basil and mint pots only.',
      type: ReminderType.plants,
      dueAt: _baseDate.add(const Duration(days: 2, hours: 9)),
      isRecurring: true,
      recurrenceRule: 'EVERY_2_DAYS',
    ),
    Reminder(
      id: 'rem-3',
      sitRequestId: 'sit-1',
      title: 'Expect parcel delivery',
      notes: 'Small book box — store inside the hallway bench.',
      type: ReminderType.parcel,
      dueAt: _baseDate.add(const Duration(days: 3, hours: 14)),
    ),
  ];

  // Fictional parcels
  static final List<Parcel> parcels = [
    Parcel(
      id: 'parcel-1',
      sitRequestId: 'sit-1',
      carrier: 'DemoPost',
      description: 'Medium cardboard box (gardening supplies)',
      expectedDate: _baseDate.add(const Duration(days: 2)),
      status: ParcelStatus.expected,
    ),
    Parcel(
      id: 'parcel-2',
      sitRequestId: 'sit-1',
      carrier: 'Fictional Express',
      description: 'Small padded envelope (cat toys)',
      expectedDate: _baseDate,
      receivedAt: _baseDate.subtract(const Duration(hours: 2)),
      storageLocation: 'Hallway bench compartment',
      status: ParcelStatus.received,
      receivedByUserId: 'user-sitter-1',
    ),
  ];

  // Fictional maintenance reports
  static final List<MaintenanceReport> maintenanceReports = [
    MaintenanceReport(
      id: 'maint-1',
      sitRequestId: 'sit-1',
      homeId: 'home-1',
      reportedByUserId: 'user-sitter-1',
      title: 'Kitchen faucet slow drip',
      description: 'Noticed a very slow drip from the cold handle after watering plants. Bucket placed underneath just in case.',
      severity: IssueSeverity.low,
      status: MaintenanceStatus.open,
      createdAt: _baseDate.subtract(const Duration(hours: 6)),
    ),
    MaintenanceReport(
      id: 'maint-2',
      sitRequestId: 'sit-2',
      homeId: 'home-2',
      reportedByUserId: 'user-family-2',
      title: 'Patio light bulb flickering',
      description: 'Outdoor sconce near the back step occasionally flickers; spare bulbs are in the utility shelf.',
      severity: IssueSeverity.low,
      status: MaintenanceStatus.acknowledged,
      createdAt: _baseDate.subtract(const Duration(days: 3)),
    ),
  ];

  // Fictional house manual entries (with public vs private sections)
  static final List<HouseManual> houseManuals = [
    HouseManual(
      id: 'manual-1',
      homeId: 'home-1',
      title: 'Sunny Terrace Flat — Care Manual',
      updatedAt: _baseDate.subtract(const Duration(days: 4)),
      sections: const [
        HouseManualSection(
          title: 'Plant Watering Guide',
          content: 'Water the living room monstera every 5 days with ~250 ml. Mist balcony herbs lightly in dry weather.',
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Pet Routine (Miso)',
          content: 'Feed wet food at 8:00 AM and 6:00 PM. Litter tray scoop is inside the laundry cupboard.',
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Entry & Utility Notes',
          content: 'Private demo instructions: water shut-off valve is under the sink; spare key returns to lockbox at checkout.',
          isPrivate: true,
        ),
      ],
    ),
    HouseManual(
      id: 'manual-2',
      homeId: 'home-2',
      title: 'Willow Creek Townhouse — Care Manual',
      updatedAt: _baseDate.subtract(const Duration(days: 8)),
      sections: const [
        HouseManualSection(
          title: 'Walks & Feeding (Pip)',
          content: '20-minute morning walk around Willow Creek path. Evening meal at 6:00 PM.',
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Bin & Recycling Day',
          content: 'Blue recycling bin goes to the curb on Tuesday evenings.',
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Gate & Security Note',
          content: 'Private demo note: double-check the patio slider lock before leaving.',
          isPrivate: true,
        ),
      ],
    ),
  ];
}
