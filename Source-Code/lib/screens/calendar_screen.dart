import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';
import 'parcel_log_screen.dart';
import 'reminders_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _showOwner = true;

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final sits = SeedData.sitRequests.where((r) {
      if (_showOwner) {
        return r.ownerId == 'user-family-1' || r.ownerId == 'user-family-2';
      }
      return r.acceptedSitterId != null || r.status == SitRequestStatus.open;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Owner Calendar')),
                ButtonSegment(value: false, label: Text('Sitter Calendar')),
              ],
              selected: {_showOwner},
              onSelectionChanged: (sel) => setState(() => _showOwner = sel.first),
            ),
            const SizedBox(height: 16),
            ...sits.map(
              (sit) => Card(
                child: ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(sit.title),
                  subtitle: Text(
                    '${_fmt(sit.startDate)} → ${_fmt(sit.endDate)} • ${sit.mode.name} • ${sit.status.name}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Reminders Schedule'),
                subtitle: const Text('View plant, pet, and routine reminders.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RemindersScreen()),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: const Text('Expected Parcels'),
                subtitle: const Text('Check upcoming deliveries.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ParcelLogScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
