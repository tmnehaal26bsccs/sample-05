import 'package:material_ui/material_ui.dart';

import 'house_manual_screen.dart';
import 'maintenance_reports_screen.dart';
import 'notifications_screen.dart';
import 'parcel_log_screen.dart';
import 'photo_updates_screen.dart';
import 'reminders_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onNavigateToTab});

  final ValueChanged<int>? onNavigateToTab;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeSitter'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _open(context, const NotificationsScreen()),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back',
                      style: textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Manage trusted home sits, plants, pets, parcels, and optional swaps.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => onNavigateToTab?.call(1),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Browse Sits'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Quick Access', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                _EntryCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Reminders',
                  subtitle: 'Plants, pets & due tasks',
                  onTap: () => _open(context, const RemindersScreen()),
                ),
                _EntryCard(
                  icon: Icons.menu_book_outlined,
                  title: 'House Manual',
                  subtitle: 'Care guides & private notes',
                  onTap: () => _open(context, const HouseManualScreen()),
                ),
                _EntryCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Parcel Log',
                  subtitle: 'Expected & received mail',
                  onTap: () => _open(context, const ParcelLogScreen()),
                ),
                _EntryCard(
                  icon: Icons.build_outlined,
                  title: 'Maintenance',
                  subtitle: 'Report & track issues',
                  onTap: () => _open(context, const MaintenanceReportsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Active Sit Snapshot', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Icon(Icons.photo_library_outlined, color: colorScheme.onSecondaryContainer),
                ),
                title: const Text('Photo Updates Timeline'),
                subtitle: const Text('Share captioned updates privately with both parties.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, const PhotoUpdatesScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: colorScheme.primary, size: 28),
              const SizedBox(height: 10),
              Text(title, style: textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
