import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gogreen/core/constants/constants.dart';
import 'package:gogreen/core/services/notification_service.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';
import 'package:gogreen/screen/function_2/task_details_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class TaskAssignScreen extends StatefulWidget {
  const TaskAssignScreen({Key? key}) : super(key: key);

  @override
  _TaskAssignScreenState createState() => _TaskAssignScreenState();
}

class _TaskAssignScreenState extends State<TaskAssignScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  GoogleMapController? _mapController;
  Map<String, Marker> _markers = {};
  bool _isMapVisible = true;
  LatLngBounds? _defaultBounds;

  @override
  void initState() {
    super.initState();
    // Set default bounds for Sri Lanka
    _defaultBounds = LatLngBounds(
      southwest: LatLng(5.916667, 79.516667), // Sri Lanka's SW corner
      northeast: LatLng(9.850000, 81.883333), // Sri Lanka's NE corner
    );
    _listenToTasks();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  LatLng? _parseLocation(dynamic location) {
    if (location is GeoPoint) {
      return LatLng(location.latitude, location.longitude);
    } else if (location is Map) {
      final lat = location['latitude'];
      final lng = location['longitude'];
      if (lat is num && lng is num) {
        return LatLng(lat.toDouble(), lng.toDouble());
      }
    } else if (location is String) {
      // Parse string format "latitude,longitude"
      try {
        final parts = location.split(',');
        if (parts.length == 2) {
          final lat = double.parse(parts[0].trim());
          final lng = double.parse(parts[1].trim());
          return LatLng(lat, lng);
        }
      } catch (e) {
        print('Error parsing location string: $e');
      }
    }
    return null;
  }

  void _listenToTasks() {
    _firestore.collection('tasks').snapshots().listen((snapshot) {
      setState(() {
        _markers.clear();
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final location = data['location'];
          final latLng = _parseLocation(location);

          if (latLng != null) {
            final marker = Marker(
              markerId: MarkerId(doc.id),
              position: latLng,
              infoWindow: InfoWindow(
                title: data['title'] ?? 'Untitled Task',
                snippet: data['description'] ?? 'No description',
              ),
              onTap: () {
                // Optional: Navigate to task details when marker is tapped
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailsScreen(taskId: doc.id),
                  ),
                );
              },
            );
            _markers[doc.id] = marker;
          }
        }
      });
      _fitMapToBounds();
    });
  }

  void _fitMapToBounds() {
    if (_mapController == null) return;

    if (_markers.isEmpty) {
      // If no markers, use default bounds for Sri Lanka
      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(_defaultBounds!, 50.0),
      );
      return;
    }

    double minLat = 90;
    double maxLat = -90;
    double minLng = 180;
    double maxLng = -180;

    _markers.values.forEach((marker) {
      minLat = min(minLat, marker.position.latitude);
      maxLat = max(maxLat, marker.position.latitude);
      minLng = min(minLng, marker.position.longitude);
      maxLng = max(maxLng, marker.position.longitude);
    });

    // Add padding to bounds
    final double padLat = (maxLat - minLat) * 0.1;
    final double padLng = (maxLng - minLng) * 0.1;

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - padLat, minLng - padLng),
      northeast: LatLng(maxLat + padLat, maxLng + padLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Available Tasks',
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
          if (_isMapVisible)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 300,
                  child: GoogleMap(
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fitMapToBounds();
                    },
                    initialCameraPosition: CameraPosition(
                      target: LatLng(7.8731, 80.7718), // Center of Sri Lanka
                      zoom: 7.0,
                    ),
                    markers: Set<Marker>.of(_markers.values),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Public Cleaning Task List",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('tasks')
                  // .where('current_recommended_assigner', isEqualTo: 'none')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No public tasks available'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var task = snapshot.data!.docs[index];
                    return TaskCard(
                      task: task,
                      onAccept: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                TaskDetailsScreen(taskId: task.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final QueryDocumentSnapshot task;
  final VoidCallback onAccept;

  const TaskCard({Key? key, required this.task, required this.onAccept})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = task.data() as Map<String, dynamic>;
    final status = data['status'] as String? ?? 'pending';
    final lastUpdated = data['last_updated'] as Timestamp?;
    final wasteType = data['waste_type'] as String? ?? 'Unknown';

    Color statusColor;
    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'in_progress':
        statusColor = Colors.blue;
        break;
      case 'completed':
        statusColor = Colors.green;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title'] ?? '',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(data['description'] ?? ''),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.category, size: 16),
                SizedBox(width: 4),
                Text('Waste Type: $wasteType'),
              ],
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.update, size: 16),
                SizedBox(width: 4),
                Text(
                    'Last Updated: ${lastUpdated != null ? DateFormat.yMd().add_jm().format(lastUpdated.toDate()) : 'N/A'}'),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    status.capitalize(),
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: statusColor,
                ),
                if (status == 'pending')
                  ElevatedButton.icon(
                    onPressed: onAccept,
                    icon: Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'Accept Task',
                      style: TextStyle(color: Colors.white),
                    ),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                if (status == 'in_progress')
                  ElevatedButton.icon(
                    onPressed: onAccept,
                    icon: Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'Continue',
                      style: TextStyle(color: Colors.white),
                    ),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
