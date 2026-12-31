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

  String _fmtTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _toggleDone(int index, bool value) {
    final r = _reminders[index];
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
        completedAt: value ? DateTime.now() : null,
      );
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
      setState(() => _reminders.insert(0, created));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders & Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _reminders.length,
          itemBuilder: (context, index) {
            final r = _reminders[index];
            return Card(
              child: CheckboxListTile(
                value: r.isCompleted,
                onChanged: (v) => _toggleDone(index, v ?? false),
                title: Text(r.title),
                subtitle: Text(
                  '${r.isRecurring ? 'Daily' : 'One-time'} • Due ${_fmtTime(r.dueAt)}'
                  '${r.notes.isNotEmpty ? '\n${r.notes}' : ''}',
                ),
                isThreeLine: r.notes.isNotEmpty,
              ),
            );
          },
        ),
      ),
    );
  }
}
