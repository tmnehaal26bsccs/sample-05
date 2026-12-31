import 'package:material_ui/material_ui.dart';

class HomeDraft {
  final String title;
  final String approximateArea;
  final String description;
  final List<String> plants;
  final List<String> petNeeds;
  final String parcelInstructions;
  final String householdNotes;
  final List<String> photos;
  // Private fields — only shown to the owner or an accepted sitter.
  final String exactAddress;
  final String entryInstructions;

  const HomeDraft({
    this.title = '',
    this.approximateArea = '',
    this.description = '',
    this.plants = const [],
    this.petNeeds = const [],
    this.parcelInstructions = '',
    this.householdNotes = '',
    this.photos = const [],
    this.exactAddress = '',
    this.entryInstructions = '',
  });
}

class EditHomeScreen extends StatefulWidget {
  const EditHomeScreen({super.key, this.initial});

  final HomeDraft? initial;

  @override
  State<EditHomeScreen> createState() => _EditHomeScreenState();
}

class _EditHomeScreenState extends State<EditHomeScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _areaController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _plantsController;
  late final TextEditingController _petsController;
  late final TextEditingController _parcelController;
  late final TextEditingController _notesController;
  late final TextEditingController _photosController;
  late final TextEditingController _addressController;
  late final TextEditingController _entryController;

  String? _error;

  @override
  void initState() {
    super.initState();
    final d = widget.initial ?? const HomeDraft();
    _titleController = TextEditingController(text: d.title);
    _areaController = TextEditingController(text: d.approximateArea);
    _descriptionController = TextEditingController(text: d.description);
    _plantsController = TextEditingController(text: d.plants.join(', '));
    _petsController = TextEditingController(text: d.petNeeds.join(', '));
    _parcelController = TextEditingController(text: d.parcelInstructions);
    _notesController = TextEditingController(text: d.householdNotes);
    _photosController = TextEditingController(text: d.photos.join(', '));
    _addressController = TextEditingController(text: d.exactAddress);
    _entryController = TextEditingController(text: d.entryInstructions);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _descriptionController.dispose();
    _plantsController.dispose();
    _petsController.dispose();
    _parcelController.dispose();
    _notesController.dispose();
    _photosController.dispose();
    _addressController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  List<String> _parseCsv(String input) => input
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  void _save() {
    if (_titleController.text.trim().isEmpty ||
        _areaController.text.trim().isEmpty) {
      setState(() => _error = 'Home title and approximate area are required.');
      return;
    }

    Navigator.of(context).pop(
      HomeDraft(
        title: _titleController.text.trim(),
        approximateArea: _areaController.text.trim(),
        description: _descriptionController.text.trim(),
        plants: _parseCsv(_plantsController.text),
        petNeeds: _parseCsv(_petsController.text),
        parcelInstructions: _parcelController.text.trim(),
        householdNotes: _notesController.text.trim(),
        photos: _parseCsv(_photosController.text),
        exactAddress: _addressController.text.trim(),
        entryInstructions: _entryController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Add Home' : 'Edit Home'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Public Listing Details', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Home Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _areaController,
              decoration: const InputDecoration(
                labelText: 'Approximate Area / Neighbourhood',
                border: OutlineInputBorder(),
                hintText: 'e.g., Oakridge Lane (do not enter street number)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _plantsController,
              decoration: const InputDecoration(
                labelText: 'Plants (comma-separated)',
                border: OutlineInputBorder(),
                hintText: 'e.g., Monstera, Balcony herbs',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _petsController,
              decoration: const InputDecoration(
                labelText: 'Pet Needs (comma-separated)',
                border: OutlineInputBorder(),
                hintText: 'e.g., Tabby cat feeding 2x/day',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _parcelController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Parcel Instructions',
                border: OutlineInputBorder(),
                hintText: 'e.g., Store packages inside the hallway bench',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Household Notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _photosController,
              decoration: const InputDecoration(
                labelText: 'Photos (comma-separated URLs or labels)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              color: colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: colorScheme.onSecondaryContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Private Details — hidden from public listings and shared only with an accepted sitter.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Exact Address (Private)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _entryController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Entry Instructions (Private)',
                border: OutlineInputBorder(),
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
              label: const Text('Save Home'),
            ),
          ],
        ),
      ),
    );
  }
}
