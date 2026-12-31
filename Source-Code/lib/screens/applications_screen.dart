import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/application_service.dart';
import '../services/seed_data.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  late final List<SitRequest> _requests = List<SitRequest>.from(SeedData.sitRequests);
  late final ApplicationService _service = ApplicationService(_requests);
  final _messageController = TextEditingController();
  bool _isVerifiedSitter = true;
  String? _feedback;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _apply(SitRequest req) {
    final result = _service.apply(
      request: req,
      applicantId: 'user-sitter-1',
      isVerifiedSitter: _isVerifiedSitter,
      message: _messageController.text.isEmpty
          ? 'Happy to help with plant and pet care!'
          : _messageController.text,
    );
    setState(() {
      _feedback = result.success ? 'Application submitted.' : result.error;
      if (result.success) _messageController.clear();
    });
  }

  void _accept(SitApplication app, String ownerId) {
    final result = _service.accept(applicationId: app.id, ownerId: ownerId);
    setState(() {
      _feedback = result.success
          ? 'Sitter accepted. Other pending applications declined.'
          : result.error;
    });
  }

  void _decline(SitApplication app, String ownerId) {
    final result = _service.decline(applicationId: app.id, ownerId: ownerId);
    setState(() {
      _feedback = result.success ? 'Application declined.' : result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sit Applications')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Simulate Verified Sitter'),
              subtitle: const Text('Only verified sitters can submit applications.'),
              value: _isVerifiedSitter,
              onChanged: (v) => setState(() => _isVerifiedSitter = v),
            ),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Application message',
                border: OutlineInputBorder(),
              ),
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 8),
              Text(_feedback!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            ..._requests.map((req) {
              final apps = _service.applicationsForSit(req.id);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.title, style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        'Status: ${req.status.name}'
                        '${req.acceptedSitterId != null ? ' • Accepted: ${req.acceptedSitterId}' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      if (req.status == SitRequestStatus.open)
                        FilledButton.tonal(
                          onPressed: () => _apply(req),
                          child: const Text('Apply as Sitter'),
                        ),
                      ...apps.map(
                        (app) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${app.applicantId} (${app.status.name})'),
                          subtitle: Text(app.message),
                          trailing: app.status == ApplicationStatus.pending
                              ? Wrap(
                                  spacing: 4,
                                  children: [
                                    IconButton(
                                      tooltip: 'Accept',
                                      icon: const Icon(Icons.check_circle_outline),
                                      onPressed: () => _accept(app, req.ownerId),
                                    ),
                                    IconButton(
                                      tooltip: 'Decline',
                                      icon: const Icon(Icons.cancel_outlined),
                                      onPressed: () => _decline(app, req.ownerId),
                                    ),
                                  ],
                                )
                              : null,
                        ),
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
