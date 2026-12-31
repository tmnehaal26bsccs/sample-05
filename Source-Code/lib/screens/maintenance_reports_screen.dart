import 'package:material_ui/material_ui.dart';

class MaintenanceReportsScreen extends StatelessWidget {
  const MaintenanceReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance Reports')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.build_outlined),
                title: Text('No issues reported'),
                subtitle: Text('Log household issues with severity and track them to resolution.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
