import '../models/models.dart';

class ApplicationActionResult {
  final bool success;
  final String? error;

  const ApplicationActionResult.ok()
      : success = true,
        error = null;

  const ApplicationActionResult.fail(this.error) : success = false;
}

/// Manages sit applications with verification checks, single accepted sitter
/// enforcement, and overlapping booking prevention.
class ApplicationService {
  final List<SitApplication> _applications = [];
  final List<SitRequest> _requests;

  ApplicationService(this._requests);

  List<SitApplication> applicationsForSit(String sitRequestId) =>
      _applications.where((a) => a.sitRequestId == sitRequestId).toList();

  ApplicationActionResult apply({
    required SitRequest request,
    required String applicantId,
    required bool isVerifiedSitter,
    required String message,
  }) {
    if (!isVerifiedSitter) {
      return const ApplicationActionResult.fail(
        'Only verified sitters can apply to sits.',
      );
    }
    if (request.status != SitRequestStatus.open) {
      return const ApplicationActionResult.fail(
        'This sit is no longer open for applications.',
      );
    }
    if (_applications.any(
      (a) =>
          a.sitRequestId == request.id &&
          a.applicantId == applicantId &&
          a.status == ApplicationStatus.pending,
    )) {
      return const ApplicationActionResult.fail(
        'You already have a pending application for this sit.',
      );
    }
    if (_hasOverlappingAcceptedBooking(applicantId, request)) {
      return const ApplicationActionResult.fail(
        'Booking conflict: you already have an accepted sit on overlapping dates.',
      );
    }

    _applications.add(
      SitApplication(
        id: 'app-${DateTime.now().microsecondsSinceEpoch}',
        sitRequestId: request.id,
        applicantId: applicantId,
        message: message.trim(),
        status: ApplicationStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    return const ApplicationActionResult.ok();
  }

  ApplicationActionResult accept({
    required String applicationId,
    required String ownerId,
  }) {
    final appIndex = _applications.indexWhere((a) => a.id == applicationId);
    if (appIndex == -1) {
      return const ApplicationActionResult.fail('Application not found.');
    }
    final app = _applications[appIndex];
    final reqIndex = _requests.indexWhere((r) => r.id == app.sitRequestId);
    if (reqIndex == -1) {
      return const ApplicationActionResult.fail('Sit request not found.');
    }
    final req = _requests[reqIndex];
    if (req.ownerId != ownerId) {
      return const ApplicationActionResult.fail(
        'Only the home owner can accept applications.',
      );
    }
    if (req.acceptedSitterId != null) {
      return const ApplicationActionResult.fail(
        'This sit already has an accepted sitter.',
      );
    }
    if (_hasOverlappingAcceptedBooking(app.applicantId, req)) {
      return const ApplicationActionResult.fail(
        'Cannot accept: sitter has an overlapping accepted booking.',
      );
    }

    // Mark selected application accepted; decline all other pending ones for this sit.
    for (var i = 0; i < _applications.length; i++) {
      final a = _applications[i];
      if (a.sitRequestId == req.id) {
        _applications[i] = SitApplication(
          id: a.id,
          sitRequestId: a.sitRequestId,
          applicantId: a.applicantId,
          message: a.message,
          offersHouseSwap: a.offersHouseSwap,
          offeredHomeId: a.offeredHomeId,
          status: a.id == app.id
              ? ApplicationStatus.accepted
              : (a.status == ApplicationStatus.pending
                  ? ApplicationStatus.declined
                  : a.status),
          createdAt: a.createdAt,
        );
      }
    }

    _requests[reqIndex] = SitRequest(
      id: req.id,
      homeId: req.homeId,
      ownerId: req.ownerId,
      acceptedSitterId: app.applicantId,
      title: req.title,
      notes: req.notes,
      startDate: req.startDate,
      endDate: req.endDate,
      mode: req.mode,
      status: SitRequestStatus.accepted,
      responsibilities: req.responsibilities,
      createdAt: req.createdAt,
    );

    return const ApplicationActionResult.ok();
  }

  ApplicationActionResult decline({
    required String applicationId,
    required String ownerId,
  }) {
    final appIndex = _applications.indexWhere((a) => a.id == applicationId);
    if (appIndex == -1) {
      return const ApplicationActionResult.fail('Application not found.');
    }
    final app = _applications[appIndex];
    final req = _requests.firstWhere((r) => r.id == app.sitRequestId);
    if (req.ownerId != ownerId) {
      return const ApplicationActionResult.fail(
        'Only the home owner can decline applications.',
      );
    }

    _applications[appIndex] = SitApplication(
      id: app.id,
      sitRequestId: app.sitRequestId,
      applicantId: app.applicantId,
      message: app.message,
      offersHouseSwap: app.offersHouseSwap,
      offeredHomeId: app.offeredHomeId,
      status: ApplicationStatus.declined,
      createdAt: app.createdAt,
    );
    return const ApplicationActionResult.ok();
  }

  bool _hasOverlappingAcceptedBooking(String sitterId, SitRequest target) {
    return _requests.any(
      (r) =>
          r.id != target.id &&
          r.acceptedSitterId == sitterId &&
          (r.status == SitRequestStatus.accepted ||
              r.status == SitRequestStatus.active) &&
          r.startDate.isBefore(target.endDate) &&
          target.startDate.isBefore(r.endDate),
    );
  }
}
