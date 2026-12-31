import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class _SwapRecord {
  final HouseSwap swap;
  final bool familyAAccepted;
  final bool familyBAccepted;

  const _SwapRecord({
    required this.swap,
    this.familyAAccepted = false,
    this.familyBAccepted = false,
  });

  bool get bothAccepted => familyAAccepted && familyBAccepted;

  _SwapRecord copyWith({
    HouseSwap? swap,
    bool? familyAAccepted,
    bool? familyBAccepted,
  }) =>
      _SwapRecord(
        swap: swap ?? this.swap,
        familyAAccepted: familyAAccepted ?? this.familyAAccepted,
        familyBAccepted: familyBAccepted ?? this.familyBAccepted,
      );
}

class SwapsScreen extends StatefulWidget {
  const SwapsScreen({super.key});

  @override
  State<SwapsScreen> createState() => _SwapsScreenState();
}

class _SwapsScreenState extends State<SwapsScreen> {
  final List<_SwapRecord> _swaps = [];
  final _notesController = TextEditingController();
  bool _familyAVerified = true;
  bool _familyBVerified = true;
  int _familyACompletedSits = 2;
  int _familyBCompletedSits = 1;
  String? _feedback;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _proposeSwap() {
    if (!_familyAVerified || !_familyBVerified) {
      setState(
        () => _feedback =
            'Both families must be verified before proposing a house swap.',
      );
      return;
    }
    if (_familyACompletedSits < 1 || _familyBCompletedSits < 1) {
      setState(
        () => _feedback =
            'Both families must have at least one completed sit to swap.',
      );
      return;
    }

    final now = DateTime.now();
    final swap = HouseSwap(
      id: 'swap-${now.microsecondsSinceEpoch}',
      sitRequestId: SeedData.sitRequests.last.id,
      homeAId: SeedData.homes.first.id,
      ownerAId: SeedData.users[0].id,
      homeBId: SeedData.homes.last.id,
      ownerBId: SeedData.users[1].id,
      startDate: now.add(const Duration(days: 7)),
      endDate: now.add(const Duration(days: 12)),
      agreementNotes: _notesController.text.trim().isEmpty
          ? 'No-payment reciprocal swap agreement.'
          : _notesController.text.trim(),
      status: SwapStatus.proposed,
      createdAt: now,
    );

    setState(() {
      _swaps.insert(0, _SwapRecord(swap: swap));
      _notesController.clear();
      _feedback = 'Swap proposed (no payment). Waiting for both families to accept.';
    });
  }

  void _accept(int index, {required bool isFamilyA}) {
    final rec = _swaps[index];
    final updated = rec.copyWith(
      familyAAccepted: isFamilyA ? true : rec.familyAAccepted,
      familyBAccepted: isFamilyA ? rec.familyBAccepted : true,
    );
    final newStatus =
        updated.bothAccepted ? SwapStatus.accepted : SwapStatus.proposed;

    setState(() {
      _swaps[index] = updated.copyWith(
        swap: HouseSwap(
          id: rec.swap.id,
          sitRequestId: rec.swap.sitRequestId,
          homeAId: rec.swap.homeAId,
          ownerAId: rec.swap.ownerAId,
          homeBId: rec.swap.homeBId,
          ownerBId: rec.swap.ownerBId,
          startDate: rec.swap.startDate,
          endDate: rec.swap.endDate,
          agreementNotes: rec.swap.agreementNotes,
          status: newStatus,
          createdAt: rec.swap.createdAt,
        ),
      );
      _feedback = updated.bothAccepted
          ? 'Both families accepted! House swap is confirmed.'
          : 'Acceptance recorded. Waiting for the other family.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Optional House Swaps')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: const ListTile(
                leading: Icon(Icons.swap_horiz),
                title: Text('No-Payment Exchange'),
                subtitle: Text(
                  'Only two verified families with completed sits may propose a swap. Both families must accept.',
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Family A Verified (Completed Sits: 2)'),
              value: _familyAVerified,
              onChanged: (v) => setState(() => _familyAVerified = v),
            ),
            SwitchListTile(
              title: const Text('Family B Verified (Completed Sits: 1)'),
              value: _familyBVerified,
              onChanged: (v) => setState(() => _familyBVerified = v),
            ),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Agreement notes (no payment)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 8),
              Text(_feedback!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _proposeSwap,
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Propose House Swap'),
            ),
            const SizedBox(height: 16),
            if (_swaps.isEmpty)
              const Card(
                child: ListTile(
                  title: Text('No swap proposals yet'),
                ),
              )
            else
              ...List.generate(_swaps.length, (index) {
                final rec = _swaps[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${rec.swap.status.name.toUpperCase()}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(rec.swap.agreementNotes),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            FilterChip(
                              label: const Text('Family A Accept'),
                              selected: rec.familyAAccepted,
                              onSelected: (_) => _accept(index, isFamilyA: true),
                            ),
                            FilterChip(
                              label: const Text('Family B Accept'),
                              selected: rec.familyBAccepted,
                              onSelected: (_) => _accept(index, isFamilyA: false),
                            ),
                          ],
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
