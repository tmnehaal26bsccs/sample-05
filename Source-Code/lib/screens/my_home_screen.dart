import 'package:material_ui/material_ui.dart';

import 'edit_home_screen.dart';
import 'house_manual_screen.dart';
import 'location_sharing_screen.dart';
import 'maintenance_reports_screen.dart';
import 'parcel_log_screen.dart';
import 'reminders_screen.dart';

class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key, this.canManageHome = false});

  final bool canManageHome;

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {
  HomeDraft? _home;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _editHome() async {
    if (!widget.canManageHome) return;
    final saved = await Navigator.of(context).push<HomeDraft>(
      MaterialPageRoute(builder: (_) => EditHomeScreen(initial: _home)),
    );
    if (saved != null && mounted) {
      setState(() => _home = saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManageHome = widget.canManageHome;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Home'),
        actions: [
          if (canManageHome)
            IconButton(
              onPressed: _editHome,
              icon: Icon(_home == null ? Icons.add_home_outlined : Icons.edit_outlined),
              tooltip: _home == null ? 'Add Home' : 'Edit Home',
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: canManageHome
                  ? colorScheme.secondaryContainer
                  : colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      canManageHome ? Icons.lock_outline : Icons.shield_outlined,
                      color: canManageHome
                          ? colorScheme.onSecondaryContainer
                          : colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        canManageHome
                            ? 'Private address, Wi-Fi, and entry details are only shared with accepted sitters.'
                            : 'Homeowner role required to edit home details. Sitters can view assigned tools only.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: canManageHome
                              ? colorScheme.onSecondaryContainer
                              : colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_home != null) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: Text(_home!.title),
                  subtitle: Text(
                    '${_home!.approximateArea}\n'
                    '${_home!.plants.length} plants • ${_home!.petNeeds.length} pet needs • ${_home!.photos.length} photos',
                  ),
                  isThreeLine: true,
                  trailing: canManageHome
                      ? TextButton(
                          onPressed: _editHome,
                          child: const Text('Edit'),
                        )
                      : null,
                ),
              ),
            ] else if (canManageHome) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: _editHome,
                icon: const Icon(Icons.add_home_outlined),
                label: const Text('Add Your Home Details'),
              ),
            ],
            const SizedBox(height: 16),
            Text('Home Tools', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('House Manual'),
                    subtitle: Text(
                      canManageHome
                          ? 'Manage care guides and private instructions'
                          : 'View public care guides (private notes restricted)',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(context, const HouseManualScreen()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Reminders'),
                    subtitle: const Text('Watering, feeding, and parcel alerts'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(context, const RemindersScreen()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: const Text('Parcel Log'),
                    subtitle: const Text('Track deliveries received while away'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(context, const ParcelLogScreen()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.build_outlined),
                    title: const Text('Maintenance Reports'),
                    subtitle: const Text('Log and resolve household issues'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(context, const MaintenanceReportsScreen()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Location Sharing'),
                    subtitle: const Text('Optional, time-limited, off by default'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(context, const LocationSharingScreen()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
