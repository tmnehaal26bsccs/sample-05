import 'package:material_ui/material_ui.dart';

class ParcelLogScreen extends StatelessWidget {
  const ParcelLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parcel Log')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.inventory_2_outlined),
                title: Text('No parcels logged'),
                subtitle: Text('Track expected, received, stored, and handed-over deliveries.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
