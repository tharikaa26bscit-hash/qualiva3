import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';

class _AppNotification {
  _AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime timestamp;
  bool isRead;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final List<_AppNotification> _notifications = <_AppNotification>[
    _AppNotification(
      id: 'n1',
      title: 'Merit Scholarship Deadline Extended',
      message:
          'Applications for the 2026–27 Merit Scholarship Portal are now open until the 30th of next month.',
      type: 'Scheme Update',
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
    ),
    _AppNotification(
      id: 'n2',
      title: 'Income Certificate Application Received',
      message:
          'Your acknowledgement #QLV-8492 is under review by the Revenue Department.',
      type: 'Application Info',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    _AppNotification(
      id: 'n3',
      title: 'New Healthcare Coverage Limit',
      message:
          'Public Health Insurance Card now supports additional outpatient diagnostic benefits.',
      type: 'Scheme Update',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    _AppNotification(
      id: 'n4',
      title: 'Document Verification Complete',
      message:
          'Your submitted residency proof for Affordable Housing Subsidy has been verified.',
      type: 'Application Info',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (final _AppNotification item in _notifications) {
        item.isRead = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final int unreadCount =
        _notifications.where((_AppNotification n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: <Widget>[
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Notification History',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '$unreadCount unread',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final _AppNotification item in _notifications)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                onTap: () => setState(() => item.isRead = true),
                leading: CircleAvatar(
                  backgroundColor: (item.type == 'Scheme Update'
                          ? AppColors.primary
                          : AppColors.info)
                      .withOpacity(0.12),
                  child: Icon(
                    item.type == 'Scheme Update'
                        ? Icons.campaign_outlined
                        : Icons.assignment_turned_in_outlined,
                    color: item.type == 'Scheme Update'
                        ? AppColors.primary
                        : AppColors.info,
                  ),
                ),
                title: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                      ),
                    ),
                    if (!item.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.message,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.type} · ${DateFormatter.relative(item.timestamp)}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
