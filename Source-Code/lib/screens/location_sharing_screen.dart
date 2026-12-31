import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

/// Optional, time-limited location sharing during an active sit.
///
/// - Off by default
/// - Requires explicit sitter consent
/// - Shared only with the approved home owner
/// - Automatically capped/ended at the sit's end date
/// - Never stores or exposes location history
class LocationSharingScreen extends StatefulWidget {
  const LocationSharingScreen({
    super.key,
    this.viewerId = 'user-sitter-1',
  });

  final String viewerId;

  @override
  State<LocationSharingScreen> createState() => _LocationSharingScreenState();
}

class _LocationSharingScreenState extends State<LocationSharingScreen> {
  LocationSharingSession? _activeSession;
  bool _consentGiven = false;
  int _durationMinutes = 30;
  String? _statusMessage;

  String _fmtDateTime(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _startSharing(SitRequest sit) {
    if (!_consentGiven) {
      setState(
        () => _statusMessage =
            'Please confirm consent before starting location sharing.',
      );
      return;
    }
    final now = DateTime.now();
    final requestedEnd = now.add(Duration(minutes: _durationMinutes));
    final expiresAt =
        requestedEnd.isBefore(sit.endDate) ? requestedEnd : sit.endDate;

    setState(() {
      _activeSession = LocationSharingSession(
        id: 'loc-${now.microsecondsSinceEpoch}',
        sitRequestId: sit.id,
        sharedByUserId: widget.viewerId,
        sharedWithUserId: sit.ownerId,
        note: 'Shared with approved owner only (no history stored)',
        startedAt: now,
        expiresAt: expiresAt,
        status: LocationSessionStatus.active,
      );
      _statusMessage =
          'Sharing active until ${_fmtDateTime(expiresAt)} (owner only).';
    });
  }

  void _stopSharing() {
    setState(() {
      // Clear immediately; do not retain or store location history.
      _activeSession = null;
      _consentGiven = false;
      _statusMessage = 'Location sharing stopped and cleared.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final sit = SeedData.sitRequests.first;
    final isApprovedSitter = widget.viewerId == sit.acceptedSitterId;
    final isOwner = widget.viewerId == sit.ownerId;
    final isAuthorized = isApprovedSitter || isOwner;
    final now = DateTime.now();
    final isActive = _activeSession != null && _activeSession!.isActiveAt(now);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Location Sharing')),
      body: SafeArea(
        child: !isAuthorized
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Only the approved owner and accepted sitter can access location sharing.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: isActive
                        ? colorScheme.primaryContainer
                        : colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: Icon(
                        isActive ? Icons.location_on : Icons.location_off_outlined,
                      ),
                      title: Text(
                        isActive
                            ? 'Location Sharing Active'
                            : 'Location Sharing Off (Default)',
                      ),
                      subtitle: Text(
                        isActive
                            ? 'Shared only with owner (${sit.ownerId}) until '
                                '${_fmtDateTime(_activeSession!.expiresAt)}. '
                                'No location history is stored.'
                            : 'Optional and time-limited. Ends automatically with the sit. '
                                'No location history is stored.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!isActive) ...[
                    DropdownButtonFormField<int>(
                      initialValue: _durationMinutes,
                      decoration: const InputDecoration(
                        labelText: 'Duration limit',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 15, child: Text('15 minutes')),
                        DropdownMenuItem(value: 30, child: Text('30 minutes')),
                        DropdownMenuItem(value: 60, child: Text('1 hour')),
                        DropdownMenuItem(value: 120, child: Text('2 hours')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _durationMinutes = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _consentGiven,
                      onChanged: (v) =>
                          setState(() => _consentGiven = v ?? false),
                      title: const Text(
                        'I consent to share my temporary location with the approved owner only.',
                      ),
                      subtitle: const Text(
                        'Stops automatically when the timer or sit ends.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _startSharing(sit),
                      icon: const Icon(Icons.my_location),
                      label: const Text('Start Sharing'),
                    ),
                  ] else ...[
                    OutlinedButton.icon(
                      onPressed: _stopSharing,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Stop Sharing Now'),
                    ),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _statusMessage!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
