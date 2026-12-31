import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.account,
    required this.authService,
  });

  final AuthAccount account;
  final AuthService authService;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _photoController;
  late final TextEditingController _bioController;
  late final TextEditingController _neighbourhoodController;
  late final TextEditingController _experienceController;
  late final TextEditingController _availabilityController;
  late final TextEditingController _plantSkillsController;
  late final TextEditingController _petSkillsController;
  late UserRole _role;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final a = widget.account;
    _nameController = TextEditingController(text: a.displayName);
    _photoController = TextEditingController(text: a.photoUrl);
    _bioController = TextEditingController(text: a.bio);
    _neighbourhoodController = TextEditingController(text: a.neighbourhood);
    _experienceController = TextEditingController(text: a.experience);
    _availabilityController = TextEditingController(text: a.availability);
    _plantSkillsController =
        TextEditingController(text: a.plantCareSkills.join(', '));
    _petSkillsController =
        TextEditingController(text: a.petCareSkills.join(', '));
    _role = a.role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoController.dispose();
    _bioController.dispose();
    _neighbourhoodController.dispose();
    _experienceController.dispose();
    _availabilityController.dispose();
    _plantSkillsController.dispose();
    _petSkillsController.dispose();
    super.dispose();
  }

  List<String> _parseCsv(String input) => input
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    final updated = widget.account.copyWith(
      displayName: _nameController.text.trim(),
      photoUrl: _photoController.text.trim(),
      bio: _bioController.text.trim(),
      neighbourhood: _neighbourhoodController.text.trim(),
      role: _role,
      experience: _experienceController.text.trim(),
      availability: _availabilityController.text.trim(),
      plantCareSkills: _parseCsv(_plantSkillsController.text),
      petCareSkills: _parseCsv(_petSkillsController.text),
    );

    final result = await widget.authService.updateProfile(updated);
    if (!mounted) return;
    setState(() => _saving = false);

    if (result.success && result.account != null) {
      Navigator.of(context).pop(result.account);
    } else {
      setState(() => _error = result.error ?? 'Could not save profile.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _photoController,
              decoration: const InputDecoration(
                labelText: 'Photo URL or local label',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Bio',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _neighbourhoodController,
              decoration: const InputDecoration(
                labelText: 'Neighbourhood',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'Role',
                border: OutlineInputBorder(),
              ),
              items: UserRole.values
                  .map(
                    (role) => DropdownMenuItem(
                      value: role,
                      child: Text(role.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _experienceController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Experience',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _availabilityController,
              decoration: const InputDecoration(
                labelText: 'Availability',
                border: OutlineInputBorder(),
                hintText: 'e.g., Weekends, Jan 2–Jan 10',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _plantSkillsController,
              decoration: const InputDecoration(
                labelText: 'Plant Care Skills (comma-separated)',
                border: OutlineInputBorder(),
                hintText: 'e.g., Herbs, Orchids, Balcony watering',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _petSkillsController,
              decoration: const InputDecoration(
                labelText: 'Pet Care Skills (comma-separated)',
                border: OutlineInputBorder(),
                hintText: 'e.g., Cats, Small dogs, Medication',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
