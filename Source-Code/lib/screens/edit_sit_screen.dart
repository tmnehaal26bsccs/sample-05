import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

class SitDraft {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final SitRequestMode mode;
  final List<String> tasks;
  final SitRequestStatus status;

  const SitDraft({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.mode = SitRequestMode.oneWay,
    this.tasks = const [],
    this.status = SitRequestStatus.open,
  });

  bool overlaps(DateTime otherStart, DateTime otherEnd) =>
      status != SitRequestStatus.cancelled &&
      startDate.isBefore(otherEnd) &&
      otherStart.isBefore(endDate);
}

class EditSitScreen extends StatefulWidget {
  const EditSitScreen({
    super.key,
    this.initial,
    required this.existingSits,
  });

  final SitDraft? initial;
  final List<SitDraft> existingSits;

  @override
  State<EditSitScreen> createState() => _EditSitScreenState();
}

class _EditSitScreenState extends State<EditSitScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _tasksController;
  late DateTime _startDate;
  late DateTime _endDate;
  late SitRequestMode _mode;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final i = widget.initial;
    _titleController = TextEditingController(text: i?.title ?? '');
    _tasksController = TextEditingController(text: i?.tasks.join('\n') ?? '');
    _startDate = i?.startDate ?? today.add(const Duration(days: 1));
    _endDate = i?.endDate ?? today.add(const Duration(days: 3));
    _mode = i?.mode ?? SitRequestMode.oneWay;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tasksController.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = picked;
      }
      _error = null;
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter a sit title.');
      return;
    }
    if (!_endDate.isAfter(_startDate)) {
      setState(() => _error = 'End date must be after start date.');
      return;
    }
    final hasConflict = widget.existingSits.any(
      (s) =>
          s.id != widget.initial?.id &&
          s.overlaps(_startDate, _endDate),
    );
    if (hasConflict) {
      setState(
        () => _error =
            'Booking conflict: dates overlap an existing active sit.',
      );
      return;
    }

    final tasks = _tasksController.text
        .split('\n')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    Navigator.of(context).pop(
      SitDraft(
        id: widget.initial?.id ?? 'sit-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        startDate: _startDate,
        endDate: _endDate,
        mode: _mode,
        tasks: tasks,
        status: widget.initial?.status ?? SitRequestStatus.open,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Create Sit' : 'Edit Sit'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Sit Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<SitRequestMode>(
              initialValue: _mode,
              decoration: const InputDecoration(
                labelText: 'Mode',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: SitRequestMode.oneWay,
                  child: Text('One-Way Sit'),
                ),
                DropdownMenuItem(
                  value: SitRequestMode.houseSwap,
                  child: Text('House Swap'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _mode = v);
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Start Date'),
                    subtitle: Text(_fmt(_startDate)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () => _pickDate(isStart: true),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('End Date'),
                    subtitle: Text(_fmt(_endDate)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () => _pickDate(isStart: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tasksController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Tasks (one per line)',
                border: OutlineInputBorder(),
                hintText: 'Feed cat morning & evening\nWater balcony herbs',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colorScheme.error)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Sit'),
            ),
          ],
        ),
      ),
    );
  }
}
