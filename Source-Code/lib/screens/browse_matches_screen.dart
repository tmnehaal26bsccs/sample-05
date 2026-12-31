import 'package:material_ui/material_ui.dart';

import '../services/match_service.dart';
import '../services/seed_data.dart';

class BrowseMatchesScreen extends StatefulWidget {
  const BrowseMatchesScreen({
    super.key,
    this.isVerified = false,
    this.sitterNeighbourhood = 'Oakridge Lane',
    this.sitterExperience = 'plants pets',
    this.sitterSkills = const ['herbs', 'cat', 'dog', 'parcel'],
  });

  final bool isVerified;
  final String sitterNeighbourhood;
  final String sitterExperience;
  final List<String> sitterSkills;

  @override
  State<BrowseMatchesScreen> createState() => _BrowseMatchesScreenState();
}

class _BrowseMatchesScreenState extends State<BrowseMatchesScreen> {
  final _areaController = TextEditingController();
  final _careController = TextEditingController();
  final _expController = TextEditingController();
  DateTime? _preferredStart;

  @override
  void dispose() {
    _areaController.dispose();
    _careController.dispose();
    _expController.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredStart ?? DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _preferredStart = picked);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final matches = MatchService.rankOpenSits(
      requests: SeedData.sitRequests,
      homes: SeedData.homes,
      sitterNeighbourhood: widget.sitterNeighbourhood,
      sitterExperience: widget.sitterExperience,
      sitterSkills: widget.sitterSkills,
      areaFilter: _areaController.text,
      careFilter: _careController.text,
      experienceFilter: _expController.text,
      preferredStart: _preferredStart,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Browse Open Sits')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!widget.isVerified)
              Card(
                color: colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Preview mode: Get verified in Profile to apply to open sits. Rankings are suggestions — the final choice is always yours.',
                    style: TextStyle(color: colorScheme.onSecondaryContainer),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _areaController,
              decoration: const InputDecoration(
                labelText: 'Filter by area',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _careController,
              decoration: const InputDecoration(
                labelText: 'Filter by care needs (e.g., plants, dog, parcel)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _expController,
              decoration: const InputDecoration(
                labelText: 'Filter by experience',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _preferredStart == null
                    ? 'Filter by start date'
                    : 'Available from: ${_fmt(_preferredStart!)}',
              ),
            ),
            const SizedBox(height: 16),
            if (matches.isEmpty)
              const Card(
                child: ListTile(
                  title: Text('No matching open sits'),
                  subtitle: Text('Try clearing one or more filters.'),
                ),
              )
            else
              ...matches.map(
                (m) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                m.request.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Chip(label: Text('Match ${m.score}%')),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.home.neighbourhood} • ${_fmt(m.request.startDate)} → ${_fmt(m.request.endDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        const Text('Why it matched:'),
                        ...m.reasons.map((r) => Text('• $r')),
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
