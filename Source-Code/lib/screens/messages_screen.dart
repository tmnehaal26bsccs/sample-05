import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({
    super.key,
    this.viewerId = 'user-sitter-1',
  });

  final String viewerId;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final Map<String, List<Message>> _threads = {};
  final _messageController = TextEditingController();
  late String _selectedSitId = SeedData.sitRequests.first.id;
  bool _aiHelpEnabled = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  List<Message> _messagesFor(String sitId) =>
      _threads.putIfAbsent(sitId, () => []);

  void _sendMessage(SitRequest sit) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final list = _messagesFor(sit.id);
    setState(() {
      list.add(
        Message(
          id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
          sitRequestId: sit.id,
          senderId: widget.viewerId,
          recipientId:
              widget.viewerId == sit.ownerId ? (sit.acceptedSitterId ?? '') : sit.ownerId,
          body: text,
          sentAt: DateTime.now(),
        ),
      );
      _messageController.clear();
    });

    if (_aiHelpEnabled) {
      final reply = _buildSafeAiReply(text, sit);
      setState(() {
        list.add(
          Message(
            id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
            sitRequestId: sit.id,
            senderId: 'assistant-helper',
            recipientId: widget.viewerId,
            body: reply,
            sentAt: DateTime.now(),
          ),
        );
      });
    }
  }

  String _buildSafeAiReply(String question, SitRequest sit) {
    final q = question.toLowerCase();
    const urgentTerms = [
      'fire',
      'smoke',
      'gas',
      'leak',
      'flood',
      'emergency',
      'injured',
      'bleeding',
      'vet',
      'hospital',
      'police',
      'break-in',
      'urgent',
      'safety',
    ];
    if (urgentTerms.any(q.contains)) {
      return 'AI Help (Safety Notice): For urgent or safety issues, contact the home owner or local emergency services immediately. Do not rely on automated help.';
    }

    final manual = SeedData.houseManuals.firstWhere(
      (m) => m.homeId == sit.homeId,
      orElse: () => SeedData.houseManuals.first,
    );
    for (final section in manual.sections) {
      if (section.isPrivate) continue;
      if (q.contains('plant') && section.title.toLowerCase().contains('plant')) {
        return 'AI Help (from manual — ${section.title}): ${section.content}';
      }
      if (q.contains('pet') && section.title.toLowerCase().contains('pet')) {
        return 'AI Help (from manual — ${section.title}): ${section.content}';
      }
      if (q.contains('bin') && section.title.toLowerCase().contains('bin')) {
        return 'AI Help (from manual — ${section.title}): ${section.content}';
      }
      if (q.contains('walk') && section.title.toLowerCase().contains('walk')) {
        return 'AI Help (from manual — ${section.title}): ${section.content}';
      }
    }

    return 'AI Help: I am not sure because this is not covered in the supplied house manual or checklist. Please message the home owner directly.';
  }

  @override
  Widget build(BuildContext context) {
    final sits = SeedData.sitRequests;
    final sit = sits.firstWhere((s) => s.id == _selectedSitId);
    final messages = _messagesFor(sit.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                initialValue: _selectedSitId,
                decoration: const InputDecoration(
                  labelText: 'Sit Thread (Private)',
                  border: OutlineInputBorder(),
                ),
                items: sits
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.title),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedSitId = v);
                },
              ),
            ),
            SwitchListTile(
              title: const Text('Optional AI Help'),
              subtitle: const Text(
                'Explains supplied manual/checklist only; directs urgent issues to owner or emergency contacts.',
              ),
              value: _aiHelpEnabled,
              onChanged: (v) => setState(() => _aiHelpEnabled = v),
            ),
            const Divider(height: 1),
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: Text('No messages in this thread yet.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final m = messages[index];
                        final isAi = m.senderId == 'assistant-helper';
                        return Card(
                          color: isAi
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : null,
                          child: ListTile(
                            leading: Icon(
                              isAi ? Icons.auto_awesome_outlined : Icons.chat_bubble_outline,
                            ),
                            title: Text(m.body),
                            subtitle: Text(isAi ? 'AI Help' : m.senderId),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _sendMessage(sit),
                    icon: const Icon(Icons.send),
                    tooltip: 'Send',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
