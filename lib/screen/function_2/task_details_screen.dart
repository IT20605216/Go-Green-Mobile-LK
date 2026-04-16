import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gogreen/core/constants/constants.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:gogreen/core/services/notification_service.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailsScreen({Key? key, required this.taskId}) : super(key: key);

  @override
  _TaskDetailsScreenState createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  GoogleMapController? _mapController;
  LatLng? _taskLocation;
  Set<Marker> _markers = {};
  LatLng? _userLocation;
  String _distance = '';
  String _duration = '';
  bool _isTaskStarted = false;
  DateTime? _startTime;
  Timer? _timer;
  String _elapsedTime = '00:00:00';
  Map<String, dynamic>? _taskData;
  File? _imageFile;
  final _feedbackController = TextEditingController();
  bool _isUploading = false;

  final NotificationService _notificationService = NotificationService();

  static const Color primaryColor = Colors.green;

  @override
  void initState() {
    super.initState();
    _loadTaskDetails();
    _getUserLocation();
    _notificationService.init();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;

    final fileName =
        'task_completion_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('task_images/$fileName');

    try {
      await ref.putFile(_imageFile!);
      return await ref.getDownloadURL();
    } catch (e) {
      log('Failed to upload image: $e');
      return null;
    }
  }

  Future<void> _loadTaskDetails() async {
    final taskDoc =
        await _firestore.collection('tasks').doc(widget.taskId).get();
    setState(() {
      _taskData = taskDoc.data();
      if (_taskData != null) {
        _taskLocation = _parseLocation(_taskData!['location']);
      }
    });
    _updateMarkers();
    _updateRouteInfo();
  }

  Future<void> _getUserLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
      });
      _updateMarkers();
      _updateRouteInfo();
    } catch (e) {
      log('Error getting user location: $e');
    }
  }

  LatLng? _parseLocation(dynamic location) {
    if (location is GeoPoint) {
      return LatLng(location.latitude, location.longitude);
    } else if (location is Map<String, dynamic>) {
      if (location.containsKey('latitude') &&
          location.containsKey('longitude')) {
        return LatLng(location['latitude'], location['longitude']);
      }
    } else if (location is String) {
      final locationParts = location.split(',');
      if (locationParts.length == 2) {
        try {
          return LatLng(double.parse(locationParts[0].trim()),
              double.parse(locationParts[1].trim()));
        } catch (e) {
          log('Error parsing location string: $e');
        }
      }
    }
    return null;
  }

  void _updateMarkers() {
    setState(() {
      _markers.clear();
      if (_taskLocation != null) {
        _markers.add(Marker(
          markerId: MarkerId('task'),
          position: _taskLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ));
      }
      if (_userLocation != null) {
        _markers.add(Marker(
          markerId: MarkerId('user'),
          position: _userLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ));
      }
    });
  }

  Future<void> _updateRouteInfo() async {
    if (_taskLocation != null && _userLocation != null) {
      final distanceInMeters = await Geolocator.distanceBetween(
        _userLocation!.latitude,
        _userLocation!.longitude,
        _taskLocation!.latitude,
        _taskLocation!.longitude,
      );
      setState(() {
        _distance = '${(distanceInMeters / 1000).toStringAsFixed(2)} km';
        _duration =
            '${(distanceInMeters / 1000 / 50 * 60).toStringAsFixed(0)} min';
      });
    }
  }

  Future<void> _startTask() async {
    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _isTaskStarted = true;
      _startTime = DateTime.now();
      _userLocation = LatLng(position.latitude, position.longitude);
    });
    _startTimer();

    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'is_available': false,
      });
    }

    await _firestore.collection('tasks').doc(widget.taskId).update({
      'status': 'in_progress',
      'current_recommended_assigner': [user?.uid],
      'started_at': FieldValue.serverTimestamp(),
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final elapsed = DateTime.now().difference(_startTime!);
      setState(() {
        _elapsedTime = _formatDuration(elapsed);
      });
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  Future<void> _completeTask() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please upload a completion photo')),
      );
      return;
    }

    if (_feedbackController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please provide feedback')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    _timer?.cancel();
    if (_startTime != null) {
      final duration = DateTime.now().difference(_startTime!);
      final imageUrl = await _uploadImage();

      if (imageUrl != null) {
        final user = _auth.currentUser;
        final userId = user?.uid ?? '';

        // Get current location
        final position = await Geolocator.getCurrentPosition();
        final currentLocation = GeoPoint(position.latitude, position.longitude);

        // Update task document
        await _firestore.collection('tasks').doc(widget.taskId).update({
          'status': 'completed',
          'completed_at': FieldValue.serverTimestamp(),
          'duration': duration.inMinutes,
          'completion_photo': imageUrl,
          'feedback': _feedbackController.text,
          'completed_by': userId,
          'elapsed_time': _elapsedTime,
          'completion_location': currentLocation,
        });

        // Update user document
        if (user != null) {
          await _firestore.collection('users').doc(user.uid).update({
            'is_available': true,
            'go_points': FieldValue.increment(1),
            'completed_tasks': FieldValue.arrayUnion([
              {widget.taskId: _elapsedTime}
            ]),
          });

          // Fetch the task assigner's details
          final taskDoc =
              await _firestore.collection('tasks').doc(widget.taskId).get();
          final taskData = taskDoc.data();
          if (taskData != null) {
            final assignersList =
                taskData['current_recommended_assigner'] as List<dynamic>?;
            final assignerId =
                assignersList?.isNotEmpty == true ? assignersList![0] : null;

            if (assignerId != null) {
              final assignerDoc = await _firestore
                  .collection('users')
                  .doc(assignerId.toString())
                  .get();
              final assignerData = assignerDoc.data();
              final assignerName = assignerData?['name'] ?? 'Unknown User';

              // Create notification data
              final notificationData = {
                'userId': assignerId,
                'title': 'Task Completed',
                'body':
                    '${user.displayName ?? 'A user'} has completed the task. Please review and provide feedback.',
                'taskId': widget.taskId,
                'completedByUserId': user.uid,
                'timestamp': FieldValue.serverTimestamp(),
                'read': false,
              };

              // Send notification to the task assigner
              try {
                await _firestore
                    .collection('notifications')
                    .add(notificationData);
                log('Notification created successfully');
              } catch (e) {
                log('Error creating notification: $e');
              }

              // Show local notification
              try {
                await _notificationService.showNotification(
                  'Task Completed',
                  '${user.displayName ?? 'A user'} has completed the task. Please review and provide feedback.',
                );
                log('Local notification shown successfully');
              } catch (e) {
                log('Error showing local notification: $e');
              }
            }
          }
        }

        setState(() {
          _isUploading = false;
        });

        // Show congratulations popup
        _showTaskCompletionPopup();
      } else {
        setState(() {
          _isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image. Please try again.')),
        );
      }
    }
  }

  void _showTaskCompletionPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  offset: Offset(0.0, 10.0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: primaryColor,
                    size: 64,
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Task Submitted!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Your task completion request has been submitted.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'You will receive 1 GO point after your submission is approved by the assigner.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  child: Text(
                    'OK',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context)
                        .pop(); // Return to the previous screen
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Task Details',
        leadingImage: 'assets/icons/Back.png',
        actionImage: null,
        onLeadingPressed: () => Navigator.of(context).pop(),
        onActionPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NotificationListScreen()),
          );
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMap(),
            if (_taskData != null) ...[
              _buildTaskInfo(),
              _buildLocationInfo(),
              if (_isTaskStarted) _buildTaskProgress(),
              if (_isTaskStarted) _buildTaskCompletion(),
            ],
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    return Container(
      height: 300,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: GoogleMap(
          onMapCreated: (controller) => _mapController = controller,
          initialCameraPosition: CameraPosition(
            target: _taskLocation ?? _userLocation ?? LatLng(7.8731, 80.7718),
            zoom: 6.0,
          ),
          markers: _markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: true,
          zoomGesturesEnabled: true,
          scrollGesturesEnabled: true,
          rotateGesturesEnabled: true,
          tiltGesturesEnabled: true,
          compassEnabled: true,
          mapToolbarEnabled: true,
        ),
      ),
    );
  }

  Widget _buildTaskInfo() {
    return _buildCard(
      'Task Info',
      [
        _buildInfoRow(Icons.title, 'Title', _taskData!['title'] ?? 'N/A'),
        _buildInfoRow(Icons.description, 'Description',
            _taskData!['description'] ?? 'N/A'),
        _buildInfoRow(
            Icons.delete, 'Waste Type', _taskData!['waste_type'] ?? 'N/A'),
        _buildInfoRow(
          Icons.update,
          'Last Updated',
          _taskData!['last_updated'] != null
              ? DateFormat.yMd()
                  .add_jm()
                  .format((_taskData!['last_updated'] as Timestamp).toDate())
              : 'N/A',
        ),
      ],
    );
  }

  Widget _buildLocationInfo() {
    return _buildCard(
      'Location Info',
      [
        _buildInfoRow(Icons.location_on, 'Distance', _distance),
        _buildInfoRow(Icons.timer, 'Estimated Time', _duration),
      ],
    );
  }

  Widget _buildTaskProgress() {
    return _buildCard(
      'Task Progress',
      [
        _buildInfoRow(Icons.timer, 'Elapsed Time', _elapsedTime),
      ],
    );
  }

  Widget _buildTaskCompletion() {
    return _buildCard(
      'Task Completion',
      [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: Icon(Icons.camera_alt, color: Colors.white),
                label: Text(
                  'Take Photo',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImageFromGallery,
                icon: Icon(Icons.photo_library, color: Colors.white),
                label: Text(
                  'From Gallery',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
        if (_imageFile != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(_imageFile!,
                  height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
          ),
        SizedBox(height: 16),
        TextField(
          controller: _feedbackController,
          decoration: InputDecoration(
            labelText: 'Feedback',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Widget _buildActionButton() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: ElevatedButton(
          onPressed: _isTaskStarted
              ? (_isUploading ? null : _completeTask)
              : _startTask,
          child: _isUploading
              ? CircularProgressIndicator(color: Colors.white)
              : Text(
                  _isTaskStarted ? 'Complete Task' : 'Start Task',
                  style: TextStyle(color: Colors.white),
                ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isTaskStarted ? Colors.green : primaryColor,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24, color: primaryColor),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}
