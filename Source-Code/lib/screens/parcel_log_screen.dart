import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class ParcelLogScreen extends StatefulWidget {
  const ParcelLogScreen({super.key});

  @override
  State<ParcelLogScreen> createState() => _ParcelLogScreenState();
}

class _ParcelLogScreenState extends State<ParcelLogScreen> {
  late final List<Parcel> _parcels = List<Parcel>.from(SeedData.parcels);
  final List<String> _notifications = [];

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _notifyOwner(String message) {
    setState(() => _notifications.insert(0, message));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Owner notified: $message')),
    );
  }

  Future<void> _showLogParcelDialog() async {
    final carrierController = TextEditingController();
    final noteController = TextEditingController();
    final locationController = TextEditingController();
    final photoController = TextEditingController();
    var receivedDate = DateTime.now();

    final logged = await showDialog<Parcel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Log Received Parcel'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: carrierController,
                  decoration: const InputDecoration(
                    labelText: 'Carrier',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description / Note',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Storage location',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Hallway bench',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: photoController,
                  decoration: const InputDecoration(
                    labelText: 'Optional photo filename',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., parcel_box.jpg',
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Received date'),
                  subtitle: Text(_fmtDate(receivedDate)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: receivedDate,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setDialogState(() => receivedDate = picked);
                    }
                  },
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
                final carrier = carrierController.text.trim().isEmpty
                    ? 'DemoPost'
                    : carrierController.text.trim();
                final note = noteController.text.trim().isEmpty
                    ? 'Received parcel'
                    : noteController.text.trim();
                final photo = photoController.text.trim();
                final fullNote = photo.isEmpty ? note : '$note (photo: $photo)';
                Navigator.of(ctx).pop(
                  Parcel(
                    id: 'parcel-${DateTime.now().microsecondsSinceEpoch}',
                    sitRequestId: SeedData.sitRequests.first.id,
                    carrier: carrier,
                    description: fullNote,
                    receivedAt: receivedDate,
                    storageLocation: locationController.text.trim(),
                    status: ParcelStatus.received,
                    receivedByUserId: 'user-sitter-1',
                  ),
                );
              },
              child: const Text('Log Parcel'),
            ),
          ],
        ),
      ),
    );

    carrierController.dispose();
    noteController.dispose();
    locationController.dispose();
    photoController.dispose();

    if (logged != null && mounted) {
      setState(() => _parcels.insert(0, logged));
      _notifyOwner(
        'Parcel received via ${logged.carrier}: ${logged.description}',
      );
    }
  }

  void _markCollected(int index) {
    final p = _parcels[index];
    setState(() {
      _parcels[index] = Parcel(
        id: p.id,
        sitRequestId: p.sitRequestId,
        carrier: p.carrier,
        description: p.description,
        expectedDate: p.expectedDate,
        receivedAt: p.receivedAt,
        storageLocation: p.storageLocation,
        status: ParcelStatus.handedOver,
        receivedByUserId: p.receivedByUserId,
      );
    });
    _notifyOwner('Parcel marked collected: ${p.description}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parcel Log')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showLogParcelDialog,
        icon: const Icon(Icons.add),
        label: const Text('Log Parcel'),
      ),
      body: SafeArea(
        child: ListView(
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
            ...List.generate(_parcels.length, (index) {
              final p = _parcels[index];
              final isCollected = p.status == ParcelStatus.handedOver;
              return Card(
                child: ListTile(
                  leading: Icon(
                    isCollected
                        ? Icons.check_circle_outline
                        : Icons.inventory_2_outlined,
                  ),
                  title: Text('${p.carrier} — ${p.description}'),
                  subtitle: Text(
                    'Status: ${isCollected ? 'collected' : p.status.name}'
                    '${p.receivedAt != null ? ' • Received ${_fmtDate(p.receivedAt!)}' : ''}'
                    '${(p.storageLocation ?? '').isNotEmpty ? '\nLocation: ${p.storageLocation}' : ''}',
                  ),
                  isThreeLine: (p.storageLocation ?? '').isNotEmpty,
                  trailing: isCollected
                      ? null
                      : TextButton(
                          onPressed: () => _markCollected(index),
                          child: const Text('Collected'),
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
