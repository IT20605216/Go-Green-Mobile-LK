import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gogreen/core/services/notification_service.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/task_feedback_screen.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class NotificationListScreen extends StatefulWidget {
  @override
  _NotificationListScreenState createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  final NotificationService _notificationService = NotificationService();
  List<DocumentSnapshot> _previousNotifications = [];

  @override
  void initState() {
    super.initState();
    _notificationService.init();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notifications',
        leadingImage: 'assets/icons/Back.png',
        actionImage: null,
        onLeadingPressed: () => Navigator.of(context).pop(),
        onActionPressed: null,
      ),
      body: StreamBuilder<List<DocumentSnapshot>>(
        stream: CombineLatestStream.combine2(
          FirebaseFirestore.instance
              .collection('notifications')
              .where('userId', isEqualTo: user?.uid)
              .snapshots(),
          FirebaseFirestore.instance
              .collection('auto_notification')
              .where('userId', isEqualTo: user?.uid)
              .snapshots(),
          (QuerySnapshot notifications, QuerySnapshot autoNotifications) {
            List<DocumentSnapshot> allDocs = [
              ...notifications.docs,
              ...autoNotifications.docs,
            ];
            allDocs.sort((a, b) => (b['timestamp'] as Timestamp)
                .compareTo(a['timestamp'] as Timestamp));
            return allDocs;
          },
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: const Text(
                'An error occurred. Please try again later.',
                style: TextStyle(color: Colors.red),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No notifications',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          // Check for new notifications and send local notifications
          _checkAndSendLocalNotifications(snapshot.data!);

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              DocumentSnapshot doc = snapshot.data![index];
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              bool isAutoNotification =
                  doc.reference.path.startsWith('auto_notification');
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          isAutoNotification ? Colors.orange : Colors.green,
                      child: Icon(
                          _getIconForNotificationType(
                              isAutoNotification ? 'auto' : data['type']),
                          color: Colors.white),
                    ),
                    title: Text(
                      isAutoNotification
                          ? 'Auto Feedback'
                          : (data['title'] ?? 'No title'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isAutoNotification
                            ? (data['autoFeedback'] ?? 'No feedback')
                            : (data['body'] ?? 'No body')),
                        if (isAutoNotification && data['autoRating'] != null)
                          Row(
                            children: List.generate(
                                5,
                                (index) => Icon(
                                      index < data['autoRating']
                                          ? Icons.star
                                          : Icons.star_border,
                                      size: 18,
                                      color: Colors.amber,
                                    )),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTimestamp(data['timestamp'] as Timestamp),
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    trailing: (!isAutoNotification && data['read'] == false)
                        ? Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue,
                            ),
                          )
                        : null,
                    onTap: () => _handleNotificationTap(
                        context, doc.id, data, isAutoNotification),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _checkAndSendLocalNotifications(
      List<DocumentSnapshot> currentNotifications) {
    for (var notification in currentNotifications) {
      if (!_previousNotifications.contains(notification)) {
        Map<String, dynamic> data = notification.data() as Map<String, dynamic>;
        bool isAutoNotification =
            notification.reference.path.startsWith('auto_notification');

        String title = isAutoNotification
            ? 'Auto Feedback'
            : (data['title'] ?? 'New Notification');
        String body = isAutoNotification
            ? (data['autoFeedback'] ?? 'You received auto feedback')
            : (data['body'] ?? 'You have a new notification');

        _notificationService.showNotification(
          title,
          body,
          payload: notification.id,
        );
      }
    }
    _previousNotifications = currentNotifications;
  }

  IconData _getIconForNotificationType(String? type) {
    switch (type) {
      case 'task':
        return Icons.assignment;
      case 'message':
        return Icons.message;
      case 'alert':
        return Icons.warning;
      case 'auto':
        return Icons.auto_awesome;
      default:
        return Icons.notifications;
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat.yMMMd().add_jm().format(date);
  }

  void _handleNotificationTap(BuildContext context, String docId,
      Map<String, dynamic> data, bool isAutoNotification) async {
    if (!isAutoNotification) {
      // Mark as read
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(docId)
          .update({'read': true});
    }

    // Handle userId which might be a List or String
    String? userId;
    if (data['userId'] is List) {
      final userList = data['userId'] as List;
      userId = userList.isNotEmpty ? userList[0].toString() : null;
    } else {
      userId = data['userId']?.toString();
    }

    // Handle completedByUserId which might be in different formats
    String? completedByUserId = data['completedByUserId']?.toString();

    // Get the final user ID to use
    final String finalUserId = completedByUserId ?? userId ?? '';

    // Navigate to feedback screen if we have both required IDs
    if (data['taskId'] != null && finalUserId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TaskFeedbackScreen(
            taskId: data['taskId'].toString(),
            completedByUserId: finalUserId,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Unable to open feedback screen: Missing required information'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
