import 'package:material_ui/material_ui.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.notifications_active_outlined),
                title: Text('No reminders yet'),
                subtitle: Text('Add plant watering, pet feeding, or parcel reminders.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
