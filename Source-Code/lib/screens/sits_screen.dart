import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';
import 'applications_screen.dart';
import 'browse_matches_screen.dart';
import 'edit_sit_screen.dart';
import 'swaps_screen.dart';

class SitsScreen extends StatefulWidget {
  const SitsScreen({super.key});

  @override
  State<SitsScreen> createState() => _SitsScreenState();
}

class _SitsScreenState extends State<SitsScreen> {
  late final List<SitDraft> _sits = SeedData.sitRequests
      .map(
        (r) => SitDraft(
          id: r.id,
          title: r.title,
          startDate: r.startDate,
          endDate: r.endDate,
          mode: r.mode,
          tasks: r.responsibilities,
          status: r.status,
        ),
      )
      .toList();

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _openEditor([SitDraft? existing]) async {
    final result = await Navigator.of(context).push<SitDraft>(
      MaterialPageRoute(
        builder: (_) => EditSitScreen(
          initial: existing,
          existingSits: _sits,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _sits.indexWhere((s) => s.id == result.id);
      if (index == -1) {
        _sits.add(result);
      } else {
        _sits[index] = result;
      }
    });
  }

  void _cancelSit(SitDraft sit) {
    setState(() {
      final index = _sits.indexWhere((s) => s.id == sit.id);
      if (index != -1) {
        _sits[index] = SitDraft(
          id: sit.id,
          title: sit.title,
          startDate: sit.startDate,
          endDate: sit.endDate,
          mode: sit.mode,
          tasks: sit.tasks,
          status: SitRequestStatus.cancelled,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('New Sit'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(Icons.swap_horiz, color: colorScheme.onPrimaryContainer),
                ),
                title: const Text('One-Way Sits & House Swaps'),
                subtitle: const Text(
                  'Dates are validated to prevent booking conflicts. Private addresses stay hidden until accepted.',
                ),
                trailing: Wrap(
                  spacing: 0,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ApplicationsScreen(),
                        ),
                      ),
                      child: const Text('Apps'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BrowseMatchesScreen(),
                        ),
                      ),
                      child: const Text('Matches'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SwapsScreen(),
                        ),
                      ),
                      child: const Text('Swaps'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ..._sits.map(
              (sit) => Card(
                child: ListTile(
                  leading: Icon(
                    sit.mode == SitRequestMode.houseSwap
                        ? Icons.swap_horiz
                        : Icons.yard_outlined,
                  ),
                  title: Text(sit.title),
                  subtitle: Text(
                    '${_fmt(sit.startDate)} → ${_fmt(sit.endDate)} • ${sit.status.name}\n'
                    '${sit.tasks.length} task(s)',
                  ),
                  isThreeLine: true,
                  trailing: sit.status == SitRequestStatus.cancelled
                      ? const Chip(label: Text('Cancelled'))
                      : PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') _openEditor(sit);
                            if (value == 'cancel') _cancelSit(sit);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
