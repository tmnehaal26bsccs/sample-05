import 'package:material_ui/material_ui.dart';

enum NotificationType {
  application,
  acceptance,
  message,
  photo,
  parcel,
  report,
  reminder,
  missedTask,
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<AppNotification> _items = [
    AppNotification(
      id: 'n-1',
      type: NotificationType.application,
      title: 'New Sit Application',
      body: 'Samira (Demo Sitter) applied to "New Year Plant & Cat Care".',
      createdAt: DateTime(2026, 12, 31, 9, 10),
    ),
    AppNotification(
      id: 'n-2',
      type: NotificationType.acceptance,
      title: 'Sit Accepted',
      body: 'Your application for "New Year Plant & Cat Care" was accepted.',
      createdAt: DateTime(2026, 12, 31, 9, 25),
    ),
    AppNotification(
      id: 'n-3',
      type: NotificationType.message,
      title: 'New Message',
      body: 'The Maple Family sent a message in "New Year Plant & Cat Care".',
      createdAt: DateTime(2026, 12, 31, 10, 0),
    ),
    AppNotification(
      id: 'n-4',
      type: NotificationType.photo,
      title: 'Photo Update Posted',
      body: 'A new captioned photo was added to the private timeline.',
      createdAt: DateTime(2026, 12, 31, 10, 30),
    ),
    AppNotification(
      id: 'n-5',
      type: NotificationType.parcel,
      title: 'Parcel Received',
      body: 'Fictional Express parcel stored in hallway bench.',
      createdAt: DateTime(2026, 12, 31, 11, 0),
    ),
    AppNotification(
      id: 'n-6',
      type: NotificationType.report,
      title: 'Maintenance Report',
      body: 'Low-severity plumbing report opened: kitchen faucet drip.',
      createdAt: DateTime(2026, 12, 31, 11, 20),
    ),
    AppNotification(
      id: 'n-7',
      type: NotificationType.reminder,
      title: 'Upcoming Reminder',
      body: 'Water balcony herbs is due soon.',
      createdAt: DateTime(2026, 12, 31, 11, 45),
    ),
    AppNotification(
      id: 'n-8',
      type: NotificationType.missedTask,
      title: 'Missed Task Alert',
      body: '"Feed Miso (morning)" passed its scheduled due time.',
      createdAt: DateTime(2026, 12, 31, 12, 0),
    ),
  ];

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.application => Icons.assignment_outlined,
        NotificationType.acceptance => Icons.check_circle_outline,
        NotificationType.message => Icons.chat_bubble_outline,
        NotificationType.photo => Icons.photo_outlined,
        NotificationType.parcel => Icons.inventory_2_outlined,
        NotificationType.report => Icons.build_outlined,
        NotificationType.reminder => Icons.notifications_active_outlined,
        NotificationType.missedTask => Icons.warning_amber_outlined,
      };

  void _markRead(int index) {
    setState(() => _items[index] = _items[index].copyWith(isRead: true));
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.isRead).length;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications ($unread unread)'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final n = _items[index];
            return Card(
              color: n.isRead ? null : colorScheme.secondaryContainer,
              child: ListTile(
                leading: Icon(_iconFor(n.type)),
                title: Text(
                  n.title,
                  style: TextStyle(
                    fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Text(n.body),
                trailing: n.isRead
                    ? const Icon(Icons.done_all, size: 18)
                    : TextButton(
                        onPressed: () => _markRead(index),
                        child: const Text('Read'),
                      ),
                onTap: () => _markRead(index),
              ),
            );
          },
        ),
      ),
    );
  }
}
