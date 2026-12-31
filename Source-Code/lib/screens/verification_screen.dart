import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({
    super.key,
    required this.account,
    required this.authService,
    required this.onAccountUpdated,
  });

  final AuthAccount account;
  final AuthService authService;
  final ValueChanged<AuthAccount> onAccountUpdated;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _noteController = TextEditingController();
  late AuthAccount _account;
  List<AuthAccount> _pending = const [];
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _account = widget.account;
    _noteController.text = _account.verificationNote;
    if (_account.role.isAdmin) {
      _loadPending();
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadPending() async {
    final list = await widget.authService.listPendingVerifications(_account);
    if (!mounted) return;
    setState(() => _pending = list);
  }

  Future<void> _submitRequest() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await widget.authService.requestVerification(
      account: _account,
      note: _noteController.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.success && result.account != null) {
      setState(() {
        _account = result.account!;
        _message = 'Verification request submitted (Pending Review).';
      });
      widget.onAccountUpdated(_account);
      if (_account.role.isAdmin) _loadPending();
    } else {
      setState(() => _message = result.error);
    }
  }

  Future<void> _review(String targetId, bool approve) async {
    final result = await widget.authService.reviewVerification(
      actor: _account,
      targetUserId: targetId,
      approve: approve,
    );
    if (!mounted) return;
    if (result.success) {
      if (targetId == _account.id && result.account != null) {
        _account = result.account!;
        widget.onAccountUpdated(_account);
      }
      _loadPending();
      setState(() => _message = approve ? 'Approved.' : 'Marked unverified.');
    } else {
      setState(() => _message = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  _account.verificationStatus == VerificationStatus.verified
                      ? Icons.verified
                      : _account.verificationStatus == VerificationStatus.pending
                          ? Icons.hourglass_top
                          : Icons.info_outline,
                  color: _account.verificationStatus == VerificationStatus.verified
                      ? colorScheme.primary
                      : null,
                ),
                title: Text('Status: ${_account.verificationStatus.label}'),
                subtitle: const Text(
                  'Do not enter government ID numbers. Share only a neighbour reference or short intro.',
                ),
              ),
            ),
            if (_account.verificationStatus != VerificationStatus.verified) ...[
              const SizedBox(height: 16),
              Text('Request Verification', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Neighbour reference or intro note',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Referred by Oakridge neighbour (no ID numbers)',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _submitRequest,
                child: const Text('Submit Verification Request'),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(_message!, style: textTheme.bodySmall),
            ],
            if (_account.role.isAdmin) ...[
              const SizedBox(height: 24),
              Text('Admin Approval Queue', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (_pending.isEmpty)
                const Card(
                  child: ListTile(
                    title: Text('No pending verification requests'),
                  ),
                )
              else
                ..._pending.map(
                  (u) => Card(
                    child: ListTile(
                      title: Text(u.displayName),
                      subtitle: Text('${u.email}\n${u.verificationNote}'),
                      isThreeLine: true,
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Approve',
                            icon: const Icon(Icons.check_circle_outline),
                            onPressed: () => _review(u.id, true),
                          ),
                          IconButton(
                            tooltip: 'Reject',
                            icon: const Icon(Icons.cancel_outlined),
                            onPressed: () => _review(u.id, false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
