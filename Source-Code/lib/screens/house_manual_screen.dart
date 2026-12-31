import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/home_access_service.dart';
import '../services/seed_data.dart';

class HouseManualScreen extends StatefulWidget {
  const HouseManualScreen({
    super.key,
    this.viewerId = 'user-family-1',
  });

  final String viewerId;

  @override
  State<HouseManualScreen> createState() => _HouseManualScreenState();
}

class _HouseManualScreenState extends State<HouseManualScreen> {
  final _appliancesController = TextEditingController(
    text: 'Dishwasher runs on Eco mode; turn off kettle at wall after use.',
  );
  final _wifiController = TextEditingController(
    text: 'Network: Demo-Home-WiFi (private — do not share publicly).',
  );
  final _rubbishController = TextEditingController(
    text: 'Blue recycling bin goes out Tuesday evening; compost under sink.',
  );
  final _plantsController = TextEditingController(
    text: 'Water monstera every 5 days; mist balcony herbs lightly.',
  );
  final _petsController = TextEditingController(
    text: 'Feed Miso wet food at 8:00 AM and 6:00 PM with fresh water.',
  );
  final _accessController = TextEditingController(
    text: 'Collect spare key from lockbox; double-lock patio door on exit.',
  );

  bool _editing = false;

  @override
  void dispose() {
    _appliancesController.dispose();
    _wifiController.dispose();
    _rubbishController.dispose();
    _plantsController.dispose();
    _petsController.dispose();
    _accessController.dispose();
    super.dispose();
  }

  HouseManual _buildManual() {
    return HouseManual(
      id: 'manual-1',
      homeId: SeedData.homes.first.id,
      title: 'Private House Manual',
      updatedAt: DateTime.now(),
      sections: [
        HouseManualSection(
          title: 'Appliances',
          content: _appliancesController.text.trim(),
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Wi-Fi',
          content: _wifiController.text.trim(),
          isPrivate: true,
        ),
        HouseManualSection(
          title: 'Rubbish & Recycling',
          content: _rubbishController.text.trim(),
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Plants',
          content: _plantsController.text.trim(),
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Pets',
          content: _petsController.text.trim(),
          isPrivate: false,
        ),
        HouseManualSection(
          title: 'Access Details (Private)',
          content: _accessController.text.trim(),
          isPrivate: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = SeedData.homes.first;
    final sit = SeedData.sitRequests.first;
    final isOwner = widget.viewerId == home.ownerId;
    final canViewPrivate = HomeAccessService.canViewPrivateHomeDetails(
      home: home,
      viewerId: widget.viewerId,
      now: sit.startDate,
      sitRequest: sit,
    );

    final manual = _buildManual();
    final visibleSections =
        manual.toVisibleSections(includePrivate: canViewPrivate);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('House Manual'),
        actions: [
          if (isOwner)
            IconButton(
              tooltip: _editing ? 'Done' : 'Edit Manual',
              icon: Icon(_editing ? Icons.check : Icons.edit_outlined),
              onPressed: () => setState(() => _editing = !_editing),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: canViewPrivate
                  ? colorScheme.secondaryContainer
                  : colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  canViewPrivate ? Icons.lock_open_outlined : Icons.lock_outline,
                  color: canViewPrivate
                      ? colorScheme.onSecondaryContainer
                      : colorScheme.onErrorContainer,
                ),
                title: Text(
                  canViewPrivate
                      ? 'Authorized View (Owner / Accepted Sitter in Window)'
                      : 'Restricted View',
                ),
                subtitle: Text(
                  canViewPrivate
                      ? 'Private Wi-Fi and access details are visible only during the permitted period.'
                      : 'Wi-Fi and access details are hidden until you are the accepted sitter inside the sit window.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_editing && isOwner) ...[
              _ManualField(label: 'Appliances', controller: _appliancesController),
              _ManualField(label: 'Wi-Fi (Private)', controller: _wifiController),
              _ManualField(label: 'Rubbish & Recycling', controller: _rubbishController),
              _ManualField(label: 'Plants', controller: _plantsController),
              _ManualField(label: 'Pets', controller: _petsController),
              _ManualField(label: 'Access Details (Private)', controller: _accessController),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => setState(() => _editing = false),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Manual'),
              ),
            ] else
              ...visibleSections.map(
                (section) => Card(
                  child: ListTile(
                    leading: Icon(
                      section.isPrivate
                          ? Icons.lock_outline
                          : Icons.menu_book_outlined,
                    ),
                    title: Text(section.title),
                    subtitle: Text(section.content),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ManualField extends StatelessWidget {
  const _ManualField({
    required this.label,
    required this.controller,
  });

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: 2,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
