import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class MaintenanceReportsScreen extends StatefulWidget {
  const MaintenanceReportsScreen({
    super.key,
    this.viewerId = 'user-sitter-1',
  });

  final String viewerId;

  @override
  State<MaintenanceReportsScreen> createState() =>
      _MaintenanceReportsScreenState();
}

class _MaintenanceReportsScreenState extends State<MaintenanceReportsScreen> {
  late final List<MaintenanceReport> _reports =
      List<MaintenanceReport>.from(SeedData.maintenanceReports);
  final List<String> _notifications = [];

  bool _isAuthorized(SitRequest sit) =>
      widget.viewerId == sit.ownerId ||
      widget.viewerId == sit.acceptedSitterId;

  void _notifyOwner(String message) {
    setState(() => _notifications.insert(0, message));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Owner notified: $message')),
    );
  }

  Future<void> _showReportDialog(SitRequest sit) async {
    final descController = TextEditingController();
    final photoController = TextEditingController();
    var category = 'Plumbing';
    var severity = IssueSeverity.medium;

    final created = await showDialog<MaintenanceReport>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Report Home Issue'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Plumbing', child: Text('Plumbing')),
                    DropdownMenuItem(value: 'Electrical', child: Text('Electrical')),
                    DropdownMenuItem(value: 'Appliance', child: Text('Appliance')),
                    DropdownMenuItem(value: 'Security', child: Text('Security')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<IssueSeverity>(
                  initialValue: severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    border: OutlineInputBorder(),
                  ),
                  items: IssueSeverity.values
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => severity = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: photoController,
                  decoration: const InputDecoration(
                    labelText: 'Optional photo filename',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final desc = descController.text.trim();
                if (desc.isEmpty) return;
                final photo = photoController.text.trim();
                Navigator.of(ctx).pop(
                  MaintenanceReport(
                    id: 'maint-${DateTime.now().microsecondsSinceEpoch}',
                    sitRequestId: sit.id,
                    homeId: sit.homeId,
                    reportedByUserId: widget.viewerId,
                    title: category,
                    description: desc,
                    severity: severity,
                    status: MaintenanceStatus.open,
                    photoPath: photo.isEmpty ? null : photo,
                    createdAt: DateTime.now(),
                  ),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    descController.dispose();
    photoController.dispose();

    if (created != null && mounted) {
      setState(() => _reports.insert(0, created));
      _notifyOwner('New ${created.title} issue (${created.severity.name})');
    }
  }

  void _updateStatus(int index, MaintenanceStatus status) {
    final r = _reports[index];
    setState(() {
      _reports[index] = MaintenanceReport(
        id: r.id,
        sitRequestId: r.sitRequestId,
        homeId: r.homeId,
        reportedByUserId: r.reportedByUserId,
        title: r.title,
        description: r.description,
        severity: r.severity,
        status: status,
        photoPath: r.photoPath,
        createdAt: r.createdAt,
        resolvedAt: status == MaintenanceStatus.resolved ? DateTime.now() : null,
      );
    });
    _notifyOwner('"${r.title}" status updated to ${status.name}');
  }

  @override
  Widget build(BuildContext context) {
    final sit = SeedData.sitRequests.first;
    final authorized = _isAuthorized(sit);

    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance Reports')),
      floatingActionButton: authorized
          ? FloatingActionButton.extended(
              onPressed: () => _showReportDialog(sit),
              icon: const Icon(Icons.add),
              label: const Text('Report Issue'),
            )
          : null,
      body: SafeArea(
        child: !authorized
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Private reports: visible only to the home owner and accepted sitter.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_notifications.isNotEmpty)
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: ListTile(
                        leading: const Icon(Icons.notifications_active_outlined),
                        title: const Text('Latest Owner Notification'),
                        subtitle: Text(_notifications.first),
                      ),
                    ),
                  ...List.generate(_reports.length, (index) {
                    final r = _reports[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.build_outlined),
                        title: Text('${r.title} (${r.severity.name})'),
                        subtitle: Text(
                          '${r.description}\nStatus: ${r.status.name}'
                          '${r.photoPath != null ? ' • photo: ${r.photoPath}' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<MaintenanceStatus>(
                          onSelected: (s) => _updateStatus(index, s),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: MaintenanceStatus.open,
                              child: Text('Open'),
                            ),
                            PopupMenuItem(
                              value: MaintenanceStatus.inProgress,
                              child: Text('In Progress'),
                            ),
                            PopupMenuItem(
                              value: MaintenanceStatus.resolved,
                              child: Text('Resolved'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
