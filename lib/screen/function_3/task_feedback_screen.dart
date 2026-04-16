import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class TaskFeedbackScreen extends StatefulWidget {
  final String taskId;
  final String completedByUserId;

  const TaskFeedbackScreen({
    Key? key,
    required this.taskId,
    required this.completedByUserId,
  }) : super(key: key);

  @override
  _TaskFeedbackScreenState createState() => _TaskFeedbackScreenState();
}

class _TaskFeedbackScreenState extends State<TaskFeedbackScreen> {
  final _feedbackController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  Map<String, dynamic>? taskData;
  String? _sentimentAnalysis;
  double? _environmentalCleanliness;
  String? _autoFeedback;
  int? _autoRating;
  bool _canProvideFeedback = false;

  final Color primaryColor = const Color(0xFF4CAF50);
  String? get mlIP => dotenv.env['MLIP']?.isEmpty ?? true
      ? dotenv.env['DEFAULT_IP']
      : dotenv.env['MLIP'];

  @override
  void initState() {
    super.initState();
    _fetchTaskData();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _fetchTaskData() async {
    try {
      final taskDoc = await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.taskId)
          .get();
      if (taskDoc.exists) {
        setState(() {
          taskData = taskDoc.data() as Map<String, dynamic>;
        });
        await _checkFeedbackEligibility();
      }
    } catch (e) {
      print('Error fetching task data: $e');
    }
  }

  Future<void> _checkFeedbackEligibility() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && taskData != null) {
      final assignersList = taskData!['current_recommended_assigner'] as List?;
      setState(() {
        _canProvideFeedback = assignersList?.contains(currentUser.uid) ?? false;
      });
    }
  }

  Future<void> _performSentimentAnalysis(String feedback) async {
    try {
      var uri = Uri.parse('http://${mlIP}:8000/senti-analysis');
      var response = await http.post(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'usertxt=${Uri.encodeComponent(feedback)}',
      );

      log(feedback);

      if (response.statusCode == 200) {
        var decodedResponse = json.decode(response.body);
        setState(() {
          _sentimentAnalysis = decodedResponse['senti_Prediction'];
        });
        print("Sentiment Analysis Response: ${response.body}");
      } else {
        print('Failed to perform sentiment analysis: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error in performSentimentAnalysis: $e');
    }
  }

  Future<void> _predictEnvironmentalCleanliness() async {
    try {
      File beforeImage = await _downloadImage(taskData!['before_photo']);
      File afterImage = await _downloadImage(taskData!['completion_photo']);

      var uri = Uri.parse('http://${mlIP}:8000/predict-env-clearity');
      var request = http.MultipartRequest('POST', uri)
        ..files
            .add(await http.MultipartFile.fromPath('file1', beforeImage.path))
        ..files
            .add(await http.MultipartFile.fromPath('file2', afterImage.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        print("Environmental Cleanliness Response: $responseData");
        var decodedResponse = json.decode(responseData);
        setState(() {
          _environmentalCleanliness =
              double.tryParse(decodedResponse['Similarity'].toString()) ?? 0.0;
        });
      } else {
        print(
            'Failed to predict environmental cleanliness: ${response.statusCode}');
        print('Response body: ${await response.stream.bytesToString()}');
      }

      await beforeImage.delete();
      await afterImage.delete();
    } catch (e) {
      print('Error in predictEnvironmentalCleanliness: $e');
    }
  }

  Future<void> _getAutoFeedback() async {
    try {
      // Get clean_count
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.completedByUserId)
          .get();
      final cleanCount =
          (userDoc.data()?['completed_tasks'] as List?)?.length ?? 0;

      // Get cleaning_area
      final areaSize = (taskData?['area_size'] as num?)?.toInt() ?? 0;

      // Get task_completeness (environmental_cleanliness)
      final taskCompleteness = _environmentalCleanliness ?? 0.0;

      // Get task_duration
      final taskDuration = int.tryParse(taskData?['elapsed_time'] ?? '0') ?? 0;

      final inputList = [cleanCount, areaSize, taskCompleteness, taskDuration];
      print("Auto Feedback Input: $inputList");

      var uri = Uri.parse('http://${mlIP}:8000/auto-feedback');
      var response = await http.post(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'clean_count=$cleanCount&cleaning_area=$areaSize&task_completeness=$taskCompleteness&task_duration=$taskDuration',
      );

      print("Auto Feedback Response: ${response.body}");

      if (response.statusCode == 200) {
        var decodedResponse = json.decode(response.body);
        setState(() {
          _autoRating = int.tryParse(decodedResponse['reward']?.toString() ?? '0') ?? 0;
          _autoFeedback = decodedResponse['feedback'];
        });

        // Save auto feedback to auto_notification collection
        await FirebaseFirestore.instance.collection('auto_notification').add({
          'taskId': widget.taskId,
          'userId': widget.completedByUserId,
          'autoRating': _autoRating,
          'autoFeedback': _autoFeedback,
          'timestamp': FieldValue.serverTimestamp(),
        });

        print("Auto Feedback: $_autoFeedback");
        print("Auto Rating: $_autoRating");
      } else {
        print('Failed to get auto feedback: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error in getAutoFeedback: $e');
    }
  }

  Widget _buildFeedbackForm() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Provide Feedback',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _feedbackController,
                decoration: InputDecoration(
                  labelText: 'Feedback',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your feedback';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitFeedback,
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit Feedback',
                        style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (_sentimentAnalysis != null ||
                  _environmentalCleanliness != null)
                _buildMLResultsCard(),
              if (_autoFeedback != null && _autoRating != null)
                _buildAutoFeedbackCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMLResultsCard() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(top: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ML Analysis Results',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (_sentimentAnalysis != null)
              Text('Sentiment Analysis: $_sentimentAnalysis',
                  style: const TextStyle(fontSize: 16)),
            if (_environmentalCleanliness != null)
              Text(
                'Environmental Cleanliness: ${(_environmentalCleanliness! * 100).toStringAsFixed(2)}%',
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoFeedbackCard() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(top: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Auto-generated Feedback',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Rating: ', style: TextStyle(fontSize: 16)),
                ...List.generate(
                    5,
                    (index) => Icon(
                          index < (_autoRating ?? 0)
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                        )),
              ],
            ),
            const SizedBox(height: 8),
            Text(_autoFeedback ?? '', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Future<void> _submitFeedback() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });
      try {
        final feedback = _feedbackController.text;

        await _performSentimentAnalysis(feedback);
        await _predictEnvironmentalCleanliness();
        await _getAutoFeedback();

        print("Sentiment Analysis: $_sentimentAnalysis");
        print("Environmental Cleanliness: $_environmentalCleanliness");
        print("Auto Feedback: $_autoFeedback");
        print("Auto Rating: $_autoRating");

        // Update task document
        await FirebaseFirestore.instance
            .collection('tasks')
            .doc(widget.taskId)
            .update({
          'assigner_feedback': feedback,
          'sentiment_analysis': _sentimentAnalysis,
          'environmental_cleanliness': _environmentalCleanliness,
          'auto_rating': _autoRating,
          'auto_feedback': _autoFeedback,
        });

        // Update user's feedback
        await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.completedByUserId)
            .update({'feedback': _sentimentAnalysis});

        // Update GO points based on sentiment analysis
        await _updateGoPoints();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback submitted successfully')),
        );

        setState(() {});
      } catch (e) {
        print('Error submitting feedback: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Error submitting feedback. Please try again.')),
        );
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _updateGoPoints() async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.completedByUserId)
          .get();

      if (!userDoc.exists) {
        print('User document does not exist');
        return;
      }

      int currentGoPoints = userDoc.data()?['go_points'] ?? 0;
      int pointsChange = (_sentimentAnalysis == 'Positive') ? 1 : -1;
      int newGoPoints = currentGoPoints + pointsChange;

      // Ensure GO points don't go below 0
      newGoPoints = newGoPoints < 0 ? 0 : newGoPoints;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.completedByUserId)
          .update({'go_points': newGoPoints});

      String message = (_sentimentAnalysis == 'Positive')
          ? 'You gained 1 GO point!'
          : 'You lost 1 GO point.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      print('Updated GO points. New total: $newGoPoints');
    } catch (e) {
      print('Error updating GO points: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error updating GO points. Please try again.')),
      );
    }
  }

  Future<File> _downloadImage(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    final documentDirectory = await getApplicationDocumentsDirectory();
    final file = File(
        '${documentDirectory.path}/${DateTime.now().toIso8601String()}.jpg');
    file.writeAsBytesSync(response.bodyBytes);
    return file;
  }

  Widget _buildTaskDetails() {
    if (taskData == null) {
      return Center(child: CircularProgressIndicator(color: primaryColor));
    }

    return ListView(
      children: [
        _buildTaskHeader(),
        _buildImageSection('Before', taskData!['before_photo']),
        _buildImageSection('After', taskData!['completion_photo']),
        _buildInfoCard(),
        if (_canProvideFeedback) _buildFeedbackForm(),
      ],
    );
  }

  Widget _buildTaskHeader() {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              taskData!['title'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              taskData!['description'],
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.location_on, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  taskData!['location'],
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(String title, String imageUrl) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(12)),
            child: Image.network(
              imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey[300],
                  child:
                      const Center(child: Icon(Icons.error, color: Colors.red)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Task Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildInfoRow(
                Icons.calendar_today, 'Assigned', taskData!['assigned_at']),
            _buildInfoRow(
                Icons.access_time, 'Created', taskData!['created_at']),
            _buildInfoRow(Icons.person, 'Assigned to',
                taskData!['current_recommended_assigner']),
            _buildInfoRow(
                Icons.timelapse, 'Elapsed Time', taskData!['elapsed_time']),
            _buildInfoRow(
                Icons.feedback, 'Feedback from cleaner', taskData!['feedback']),
            _buildInfoRow(Icons.flag, 'Status', taskData!['status']),
            _buildInfoRow(Icons.delete, 'Waste Type', taskData!['waste_type']),
            _buildInfoRow(Icons.autorenew, 'Recommended Assign',
                taskData!['current_recommended_assigner']),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, dynamic value) {
    // Convert value to displayable string
    String displayValue = '';
    if (value is List) {
      displayValue = value.isNotEmpty ? value[0].toString() : 'None';
    } else if (value is Timestamp) {
      displayValue =
          DateFormat('MMMM d, yyyy \'at\' h:mm a').format(value.toDate());
    } else {
      displayValue = value?.toString() ?? 'N/A';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                const SizedBox(height: 4),
                Text(displayValue, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(Timestamp timestamp) {
    return DateFormat('MMMM d, yyyy \'at\' h:mm a').format(timestamp.toDate());
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    return DateFormat('MMMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Task Details & Feedback',
        leadingImage: 'assets/icons/Back.png',
        actionImage: null,
        onLeadingPressed: () => Navigator.of(context).pop(),
        onActionPressed: null,
      ),
      body: _buildTaskDetails(),
    );
  }
}
