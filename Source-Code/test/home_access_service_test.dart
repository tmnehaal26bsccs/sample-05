import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/models.dart';
import 'package:rainwater_calculator/services/home_access_service.dart';

void main() {
  final start = DateTime(2026, 12, 31, 10, 0);
  final end = DateTime(2027, 1, 5, 18, 0);

  final home = Home(
    id: 'home-1',
    ownerId: 'owner-1',
    title: 'Demo Flat',
    neighbourhood: 'Oakridge Lane',
    fullAddress: '101 Fictional Row (Demo)',
    entryInstructions: 'Demo lockbox instructions',
    wifiDetails: 'Demo-WiFi',
    alarmNote: 'Demo alarm note',
    emergencyContact: '+00-000-000-0999',
    createdAt: DateTime(2026, 12, 1),
  );

  final acceptedSit = SitRequest(
    id: 'sit-1',
    homeId: 'home-1',
    ownerId: 'owner-1',
    acceptedSitterId: 'sitter-1',
    title: 'New Year Sit',
    startDate: start,
    endDate: end,
    status: SitRequestStatus.accepted,
    createdAt: DateTime(2026, 12, 10),
  );

  group('HomeAccessService', () {
    test('owner always sees private details', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'owner-1',
        now: start.subtract(const Duration(days: 30)),
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, home.fullAddress);
      expect(view.entryInstructions, home.entryInstructions);
    });

    test('accepted sitter sees private details inside 48h window before start', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'sitter-1',
        now: start.subtract(const Duration(hours: 24)),
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, home.fullAddress);
      expect(view.entryInstructions, home.entryInstructions);
    });

    test('accepted sitter sees private details during the sit', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'sitter-1',
        now: start.add(const Duration(days: 2)),
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, home.fullAddress);
    });

    test('accepted sitter is blocked too early (more than 48h before start)', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'sitter-1',
        now: start.subtract(const Duration(hours: 49)),
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, isNull);
      expect(view.entryInstructions, isNull);
    });

    test('accepted sitter is blocked after the sit ends', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'sitter-1',
        now: end.add(const Duration(minutes: 1)),
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, isNull);
      expect(view.entryInstructions, isNull);
    });

    test('unaccepted sitter / public viewer never sees private details', () {
      final view = HomeAccessService.getAuthorizedHomeView(
        home: home,
        viewerId: 'other-user',
        now: start,
        sitRequest: acceptedSit,
      );
      expect(view.fullAddress, isNull);
      expect(view.entryInstructions, isNull);
      expect(view.wifiDetails, isNull);
    });

    test('toPublicJson never includes private address or entry instructions', () {
      final json = HomeAccessService.toPublicJson(home);
      expect(json.containsKey('fullAddress'), isFalse);
      expect(json.containsKey('entryInstructions'), isFalse);
      expect(json.containsKey('wifiDetails'), isFalse);
      expect(json.containsKey('alarmNote'), isFalse);
      expect(json.containsKey('emergencyContact'), isFalse);
      expect(json['neighbourhood'], 'Oakridge Lane');
    });
  });
}
