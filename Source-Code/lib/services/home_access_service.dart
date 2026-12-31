import '../models/models.dart';

/// Enforces server/service-side access control for private home details.
///
/// Exact addresses and entry instructions are never exposed publicly and are
/// returned only to:
/// - the home owner, or
/// - the accepted sitter during the active access window (starting
///   [leadTime] before [SitRequest.startDate] until [SitRequest.endDate]).
abstract final class HomeAccessService {
  static const Duration defaultLeadTime = Duration(hours: 48);

  static bool canViewPrivateHomeDetails({
    required Home home,
    required String viewerId,
    required DateTime now,
    SitRequest? sitRequest,
    Duration leadTime = defaultLeadTime,
  }) {
    if (viewerId == home.ownerId) {
      return true;
    }

    if (sitRequest == null) return false;
    if (sitRequest.homeId != home.id) return false;
    if (sitRequest.acceptedSitterId != viewerId) return false;
    if (sitRequest.status != SitRequestStatus.accepted &&
        sitRequest.status != SitRequestStatus.active) {
      return false;
    }

    final windowStart = sitRequest.startDate.subtract(leadTime);
    final inWindow =
        !now.isBefore(windowStart) && !now.isAfter(sitRequest.endDate);
    return inWindow;
  }

  /// Returns a [Home] with private fields populated only when authorized;
  /// otherwise returns [Home.toPublicView()].
  static Home getAuthorizedHomeView({
    required Home home,
    required String viewerId,
    required DateTime now,
    SitRequest? sitRequest,
    Duration leadTime = defaultLeadTime,
  }) {
    final allowed = canViewPrivateHomeDetails(
      home: home,
      viewerId: viewerId,
      now: now,
      sitRequest: sitRequest,
      leadTime: leadTime,
    );
    return allowed ? home : home.toPublicView();
  }

  /// Public JSON representation guaranteed never to include private details.
  static Map<String, dynamic> toPublicJson(Home home) =>
      home.toJson(includePrivate: false);
}
