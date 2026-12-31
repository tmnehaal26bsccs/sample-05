import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late final List<Reminder> _reminders = List<Reminder>.from(SeedData.reminders);
  int _reminderLeadMinutes = 30;
  String? _feedback;

  String _fmtTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _fmtDateTime(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${_fmtTime(d)}';

  bool _isMissed(Reminder r, DateTime now) =>
      !r.isCompleted && r.dueAt.isBefore(now);

  bool _isDuplicate(Reminder candidate) => _reminders.any(
        (existing) =>
            existing.title.trim().toLowerCase() ==
                candidate.title.trim().toLowerCase() &&
            existing.dueAt.hour == candidate.dueAt.hour &&
            existing.dueAt.minute == candidate.dueAt.minute &&
            existing.isRecurring == candidate.isRecurring,
      );

  void _toggleDone(int index, bool value) {
    final r = _reminders[index];
    final now = DateTime.now();
    setState(() {
      _reminders[index] = Reminder(
        id: r.id,
        sitRequestId: r.sitRequestId,
        title: r.title,
        notes: r.notes,
        type: r.type,
        dueAt: r.dueAt,
        isRecurring: r.isRecurring,
        recurrenceRule: r.recurrenceRule,
        isCompleted: value,
        completedAt: value ? now : null,
      );
      _feedback = value
          ? 'Marked "${r.title}" complete at ${_fmtTime(now)}.'
          : 'Marked "${r.title}" incomplete.';
    });
  }

  Future<void> _showCreateDialog() async {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    var category = 'Plant watering';
    var isDaily = true;
    var selectedTime = const TimeOfDay(hour: 8, minute: 30);

    final created = await showDialog<Reminder>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Task / Reminder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Plant watering', child: Text('Plant watering')),
                    DropdownMenuItem(value: 'Pet feeding', child: Text('Pet feeding')),
                    DropdownMenuItem(value: 'Walk', child: Text('Walk')),
                    DropdownMenuItem(value: 'Home check', child: Text('Home check')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Daily')),
                    ButtonSegment(value: false, label: Text('One-time')),
                  ],
                  selected: {isDaily},
                  onSelectionChanged: (sel) =>
                      setDialogState(() => isDaily = sel.first),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('Due time'),
                  subtitle: Text(selectedTime.format(ctx)),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setDialogState(() => selectedTime = picked);
                    }
                  },
                ),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                  ),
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
                final title = titleController.text.trim().isEmpty
                    ? category
                    : titleController.text.trim();
                final now = DateTime.now();
                final due = DateTime(
                  now.year,
                  now.month,
                  now.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                final type = switch (category) {
                  'Plant watering' => ReminderType.plants,
                  'Pet feeding' || 'Walk' => ReminderType.pets,
                  _ => ReminderType.general,
                };
                Navigator.of(ctx).pop(
                  Reminder(
                    id: 'rem-${DateTime.now().microsecondsSinceEpoch}',
                    sitRequestId: SeedData.sitRequests.first.id,
                    title: title,
                    notes: notesController.text.trim(),
                    type: type,
                    dueAt: due,
                    isRecurring: isDaily,
                    recurrenceRule: isDaily ? 'DAILY' : null,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    notesController.dispose();

    if (created != null && mounted) {
      if (_isDuplicate(created)) {
        setState(() {
          _feedback =
              'Duplicate prevented: "${created.title}" at ${_fmtTime(created.dueAt)} already exists.';
        });
        return;
      }
      setState(() {
        _reminders.insert(0, created);
        _feedback =
            'Added "${created.title}" with ${_reminderLeadMinutes}m advance reminder.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final total = _reminders.length;
    final completed = _reminders.where((r) => r.isCompleted).length;
    final missed = _reminders.where((r) => _isMissed(r, now)).length;
    final progress = total == 0 ? 0.0 : completed / total;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders & Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress: $completed / $total completed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 8),
                    Text(
                      missed > 0
                          ? 'Missed tasks: $missed (overdue)'
                          : 'No missed tasks',
                      style: TextStyle(
                        color: missed > 0 ? colorScheme.error : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Reminder Lead Time'),
                subtitle: Text('Alert $_reminderLeadMinutes minutes before due time'),
                trailing: DropdownButton<int>(
                  value: _reminderLeadMinutes,
                  items: const [
                    DropdownMenuItem(value: 15, child: Text('15 min')),
                    DropdownMenuItem(value: 30, child: Text('30 min')),
                    DropdownMenuItem(value: 60, child: Text('60 min')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _reminderLeadMinutes = v);
                  },
                ),
              ),
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 8),
              Text(_feedback!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            ...List.generate(_reminders.length, (index) {
              final r = _reminders[index];
              final isMissed = _isMissed(r, now);
              return Card(
                child: CheckboxListTile(
                  value: r.isCompleted,
                  onChanged: (v) => _toggleDone(index, v ?? false),
                  title: Text(r.title),
                  subtitle: Text(
                    '${r.isRecurring ? 'Daily' : 'One-time'} • Due ${_fmtTime(r.dueAt)}'
                    '${isMissed ? ' • MISSED' : ''}'
                    '${r.completedAt != null ? '\nCompleted: ${_fmtDateTime(r.completedAt!)}' : ''}'
                    '${r.notes.isNotEmpty ? '\n${r.notes}' : ''}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
