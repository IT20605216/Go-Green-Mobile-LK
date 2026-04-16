import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';
import 'package:gogreen/screen/function_2/task_details_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class MyTasksScreen extends StatefulWidget {
  @override
  _MyTasksScreenState createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late String userId;
  bool _showOngoing = true;
  final Color primaryColor = const Color(0xFF4CAF50);

  @override
  Widget build(BuildContext context) {
    userId = _auth.currentUser?.uid ?? 'anonymous';
    return Scaffold(
      appBar: CustomAppBar(
        title: 'My Tasks',
        leadingImage: null,
        actionImage: 'assets/icons/active.png',
        onLeadingPressed: () {
          print("Leading icon pressed");
        },
        onActionPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NotificationListScreen()),
          );
        },
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: SegmentedButton<bool>(
              segments: [
                const ButtonSegment(
                  value: true,
                  label: Text('Ongoing'),
                  icon: Icon(Icons.pending_actions),
                ),
                const ButtonSegment(
                  value: false,
                  label: Text('Completed'),
                  icon: Icon(Icons.check_circle_outline),
                ),
              ],
              selected: {_showOngoing},
              onSelectionChanged: (Set<bool> newSelection) {
                setState(() {
                  _showOngoing = newSelection.first;
                });
              },
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return primaryColor;
                    }
                    return Colors.grey[200]!;
                  },
                ),
                foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.white;
                    }
                    return Colors.black87;
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // Updated query to use arrayContains
              stream: _firestore
                  .collection('tasks')
                  .where('current_recommended_assigner', arrayContains: _auth.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                log(
                  "🚀 + _MyTasksScreenState + Widgetbuild + _auth.currentUser?.uid: ${_auth.currentUser?.uid}",
                );
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(color: primaryColor));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState('No tasks assigned');
                }

                var tasks = snapshot.data!.docs;
                var filteredTasks = tasks.where((task) {
                  var status = task['status'] as String? ?? 'pending';
                  return _showOngoing
                      ? (status == 'pending' || status == 'in_progress')
                      : (status == 'completed');
                }).toList();

                if (filteredTasks.isEmpty) {
                  return _buildEmptyState(
                      _showOngoing ? 'No ongoing tasks' : 'No completed tasks');
                }

                return ListView.builder(
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) {
                    return TaskCard(
                        task: filteredTasks[index], primaryColor: primaryColor);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class TaskCard extends StatefulWidget {
  final DocumentSnapshot task;
  final Color primaryColor;

  TaskCard({required this.task, required this.primaryColor});

  @override
  _TaskCardState createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late String userId;

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid ?? '';
  }
  @override
  Widget build(BuildContext context) {
    final data = widget.task.data() as Map<String, dynamic>;
    final status = data['status'] as String? ?? 'pending';
    final location = data['location'] as String?;
    final FirebaseAuth _auth = FirebaseAuth.instance;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    data['title'] ?? 'No Title',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data['description'] ?? 'No Description',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.delete_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Waste Type: ${data['waste_type'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Last Updated: ${_formatTimestamp(data['last_updated'])}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (status == 'pending')
                  _buildActionButton(
                    context: context,
                    icon: Icons.check,
                    label: 'Accept',
                    color: Colors.green,
                    onPressed: () => _acceptTask(context),
                  ),
                if (status == 'pending')
                  _buildActionButton(
                    context: context,
                    icon: Icons.close,
                    label: 'Reject',
                    color: Colors.red,
                    onPressed: () => _rejectTask(context),
                  ),
                if (status == 'in_progress')
                  _buildActionButton(
                    context: context,
                    icon: Icons.play_arrow,
                    label: 'Continue',
                    color: widget.primaryColor,
                    onPressed: () => _continueTask(context),
                  ),
                if (location != null)
                  IconButton(
                    icon: Icon(Icons.directions, color: widget.primaryColor),
                    onPressed: () => _launchMaps(location),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.capitalizeFirst(),
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'N/A';
    return DateFormat('yyyy-MM-dd HH:mm').format(timestamp.toDate());
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _launchMaps(String location) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$location';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      print('Could not launch $url');
    }
  }

  void _acceptTask(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      _continueTask(context);
    } catch (e) {
      print('Error accepting task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error accepting task. Please try again.')),
      );
    }
  }

  void _rejectTask(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      // Update to handle current_recommended_assigner as an array
      await FirebaseFirestore.instance.collection('tasks').doc(widget.task.id).update({
        'status': 'pending',
        'current_recommended_assigner': [], 
        'rejected_recommended_assigner_list': FieldValue.arrayUnion([userId]),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task rejected successfully')),
      );
    } catch (e) {
      print('Error rejecting task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error rejecting task. Please try again.')),
      );
    }
  }
  void _continueTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(taskId: widget.task.id),
      ),
    );
  }
}

extension TaskStringExtension on String {
  String capitalizeFirst() {
    return this.isEmpty ? '' : '${this[0].toUpperCase()}${this.substring(1)}';
  }
}
