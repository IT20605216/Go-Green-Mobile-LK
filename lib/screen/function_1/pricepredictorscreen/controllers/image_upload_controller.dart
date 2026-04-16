import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ImageUploadController extends GetxController {
  File? _image;
  final picker = ImagePicker();
  String? _wasteType;
  String? _areaCleanStatus;
  bool _isProcessing = false;
  Position? _currentPosition;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController feedbackController = TextEditingController();
  final TextEditingController areaSizeController = TextEditingController();
  final TextEditingController waste_amounteController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final firebaseUser = FirebaseAuth.instance.currentUser;

  double? _imageQuality;

  File? get image => _image;
  String? get wasteType => _wasteType;
  String? get areaCleanStatus => _areaCleanStatus;
  bool get isProcessing => _isProcessing;
  Position? get currentPosition => _currentPosition;
  double? get imageQuality => _imageQuality;

  String? get mlIP => dotenv.env['MLIP']?.isEmpty ?? true
      ? dotenv.env['DEFAULT_IP']
      : dotenv.env['MLIP'];

  @override
  void onInit() {
    super.onInit();
    requestLocationPermission();
  }

  Future<void> requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error',
          'Location services are disabled. Please enable the services');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Error', 'Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Error',
          'Location permissions are permanently denied, we cannot request permissions.');
      return;
    }

    await getCurrentLocation();
  }

  Future<void> getImage(ImageSource source) async {
    try {
      final pickedFile = await picker.pickImage(source: source);

      if (pickedFile != null) {
        _image = File(pickedFile.path);
        update();
        await processImage();
      } else {
        print('No image selected.');
      }
    } catch (e) {
      print('Error picking image: $e');
      Get.snackbar('Error', 'Error selecting image. Please try again.');
    }
  }

  Future<void> processImage() async {
    if (_image == null) return;

    _isProcessing = true;
    update();

    try {
      EasyLoading.show(status: 'Processing image...');

      await checkAreaCleanliness();
      update();

      await Future.wait([
        detectGarbage(),
        validateImage(),
        getCurrentLocation(),
      ]);
    } catch (e) {
      print('Error processing image: $e');
      Get.snackbar('Error', 'Failed to process image. Please try again.');
    } finally {
      _isProcessing = false;
      EasyLoading.dismiss();
      update();
    }
  }

  Future<void> checkAreaCleanliness() async {
    if (_image == null || mlIP == null) return;

    try {
      _areaCleanStatus = 'Processing...';
      update(); // Update UI to show processing status

      var uri = Uri.parse('http://$mlIP:8000/clean-durty-predict');
      var request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('file', _image!.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var decodedResponse = json.decode(responseData);
        _areaCleanStatus = decodedResponse[
            'class']; // Update to use 'class' instead of 'status'
        print('Area Cleanliness Response: $_areaCleanStatus');
      } else {
        throw Exception(
            'Failed to check area cleanliness: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in checkAreaCleanliness: $e');
      _areaCleanStatus = 'Error';
    } finally {
      update(); // Ensure UI is updated after processing
    }
  }

  Future<void> detectGarbage() async {
    if (_image == null || mlIP == null) return;

    try {
      var uri = Uri.parse('http://$mlIP:8000/detect-garbage');
      var request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('file', _image!.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var decodedResponse = json.decode(responseData);
        _wasteType = decodedResponse['object'];
      } else {
        throw Exception('Failed to detect garbage: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in detectGarbage: $e');
      _wasteType = 'Error';
    }
  }

  Future<void> validateImage() async {
    if (_image == null || mlIP == null) return;

    try {
      var uri = Uri.parse('http://$mlIP:8000/validate-image-ssim');
      var request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('file', _image!.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var decodedResponse = json.decode(responseData);
        _imageQuality = decodedResponse['quality'];
      } else {
        print('Failed to validate image: ${response.statusCode}');
        print('Response body: ${await response.stream.bytesToString()}');
        _imageQuality = null;
      }
    } catch (e) {
      print('Error in validateImage: $e');
      _imageQuality = null;
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      _currentPosition = position;
    } catch (e) {
      print("Error getting location: $e");
      Get.snackbar('Error',
          'Failed to get current location. Please ensure location services are enabled.');
    }
  }

  Future<void> uploadTask() async {
    if (_image == null || _currentPosition == null) {
      Get.snackbar('Error', 'Please capture an image and location first.');
      return;
    }

    if (titleController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter a title for the cleaning task.');
      return;
    }

    if (areaSizeController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter the cleaning area size.');
      return;
    }

    if (waste_amounteController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter the average garbage amount.');
      return;
    }

    _isProcessing = true;
    update();

    try {
      String fileName =
          'cleaning_task_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('task_images/$fileName');
      UploadTask uploadTask = ref.putFile(_image!);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      String userId = _auth.currentUser?.uid ?? 'anonymous';
      DocumentReference taskRef = await _firestore.collection('tasks').add({
        'assigned_at': FieldValue.serverTimestamp(),
        'current_recommended_assigner': [],
        'rejected_recommended_assigner_list': [],
        'before_photo': downloadUrl,
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'description': feedbackController.text,
        'id': firebaseUser?.uid ?? '',
        'last_updated': FieldValue.serverTimestamp(),
        'location':
            "${_currentPosition!.latitude}, ${_currentPosition!.longitude}",
        'status': 'pending',
        'title': titleController.text,
        'waste_type': _wasteType,
        'image_quality': _imageQuality,
        'area_size': double.tryParse(areaSizeController.text),
        'waste_amount': double.tryParse(waste_amounteController.text),
        'area_clean_status': _areaCleanStatus,
      });

      Get.snackbar('Success', 'Task uploaded successfully!');
      clearForm();
    } catch (e) {
      print("Error uploading task: $e");
      Get.snackbar('Error', 'Failed to upload task. Please try again.');
    } finally {
      _isProcessing = false;
      update();
    }
  }

  void clearForm() {
    _image = null;
    _currentPosition = null;
    _wasteType = null;
    _imageQuality = null;
    _areaCleanStatus = null;
    titleController.clear();
    feedbackController.clear();
    areaSizeController.clear();
    waste_amounteController.clear();
    update();
  }

  @override
  void onClose() {
    titleController.dispose();
    feedbackController.dispose();
    areaSizeController.dispose();
    waste_amounteController.dispose();
    super.onClose();
  }
}
