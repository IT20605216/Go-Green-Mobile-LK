import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class TaskUpdateScreen extends StatefulWidget {
  final String taskId;

  TaskUpdateScreen({required this.taskId});

  @override
  _TaskUpdateScreenState createState() => _TaskUpdateScreenState();
}

class _TaskUpdateScreenState extends State<TaskUpdateScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _status = 'in_progress';
  File? _image;
  final picker = ImagePicker();

  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  Future<void> _updateTaskStatus() async {
    try {
      await _firestore.collection('tasks').doc(widget.taskId).update({
        'status': _status,
        'last_updated': FieldValue.serverTimestamp(),
      });

      if (_status == 'completed' && _image != null) {
        // Here you would upload the image to Firebase Storage
        // and then update the task document with the image URL
        // For brevity, we're skipping the upload part
        await _firestore.collection('tasks').doc(widget.taskId).update({
          'completion_photo': 'URL_TO_UPLOADED_IMAGE',
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Task updated successfully')),
      );
    } catch (e) {
      print('Error updating task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update task')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Report Cleaning Task',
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
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Task Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: _status,
              onChanged: (String? newValue) {
                setState(() {
                  _status = newValue!;
                });
              },
              items: <String>['in_progress', 'completed']
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            if (_status == 'completed')
              Column(
                children: [
                  ElevatedButton(
                    onPressed: getImage,
                    child: Text('Take Completion Photo'),
                  ),
                  if (_image != null) Image.file(_image!),
                ],
              ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateTaskStatus,
              child: Text('Update Task'),
            ),
          ],
        ),
      ),
    );
  }
}
