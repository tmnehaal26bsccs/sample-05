import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'house_manual_screen.dart';
import 'maintenance_reports_screen.dart';
import 'reviews_screen.dart';
import 'verification_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.account,
    required this.authService,
    required this.onAccountUpdated,
    required this.onLogout,
  });

  final AuthAccount account;
  final AuthService authService;
  final ValueChanged<AuthAccount> onAccountUpdated;
  final VoidCallback onLogout;

  Future<void> _editProfile(BuildContext context) async {
    final updated = await Navigator.of(context).push<AuthAccount>(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          account: account,
          authService: authService,
        ),
      ),
    );
    if (updated != null) onAccountUpdated(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    account.photoUrl.isNotEmpty
                        ? Icons.account_circle
                        : Icons.person_outline,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Row(
                  children: [
                    Flexible(child: Text(account.displayName)),
                    if (account.verificationStatus == VerificationStatus.verified) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.verified, size: 18, color: colorScheme.primary),
                    ],
                  ],
                ),
                subtitle: Text(
                  '${account.email} • ${account.role.label} • ${account.verificationStatus.label}',
                ),
                trailing: TextButton(
                  onPressed: () => _editProfile(context),
                  child: const Text('Edit'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileField(label: 'Neighbourhood', value: account.neighbourhood),
                    _ProfileField(label: 'Bio', value: account.bio),
                    _ProfileField(label: 'Experience', value: account.experience),
                    _ProfileField(label: 'Availability', value: account.availability),
                    if (account.plantCareSkills.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Plant Care Skills', style: textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: account.plantCareSkills
                            .map((s) => Chip(label: Text(s)))
                            .toList(),
                      ),
                    ],
                    if (account.petCareSkills.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Pet Care Skills', style: textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: account.petCareSkills
                            .map((s) => Chip(label: Text(s)))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: const Text('Verification'),
                    subtitle: Text(account.verificationStatus.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VerificationScreen(
                          account: account,
                          authService: authService,
                          onAccountUpdated: onAccountUpdated,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: const Text('Reviews & Ratings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReviewsScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('House Manual'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const HouseManualScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.build_outlined),
                    title: const Text('Maintenance Reports'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MaintenanceReportsScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium),
          Text(value.isEmpty ? 'Not set' : value, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
