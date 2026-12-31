import 'package:material_ui/material_ui.dart';

class HouseManualScreen extends StatelessWidget {
  const HouseManualScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('House Manual')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Private Sections Protected'),
                subtitle: Text(
                  'Private Wi-Fi, alarm, and entry instructions are only shown to the owner or accepted sitter.',
                ),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.menu_book_outlined),
                title: Text('No manual sections yet'),
                subtitle: Text('Add care instructions for plants, pets, and appliances.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
