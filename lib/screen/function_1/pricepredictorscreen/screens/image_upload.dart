import 'package:flutter/material.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';
import 'package:gogreen/screen/function_1/pricepredictorscreen/components/action_button.dart';
import 'package:gogreen/screen/function_1/pricepredictorscreen/components/build_image_container.dart';
import 'package:gogreen/screen/function_1/pricepredictorscreen/components/text_field.dart';
import 'package:gogreen/screen/function_1/pricepredictorscreen/controllers/image_upload_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';

class ImageUploadScreen extends StatelessWidget {
  const ImageUploadScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ImageUploadController>(
      init: ImageUploadController(),
      builder: (controller) {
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
                MaterialPageRoute(
                    builder: (context) => NotificationListScreen()),
              );
            },
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'Take a photo of the area that needs cleaning',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Image.asset(
                    'assets/images/garbage.png',
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 30),
                  _buildImageContainer(controller),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      buildActionButton(
                        onPressed: () =>
                            controller.getImage(ImageSource.camera),
                        icon: Icons.camera_alt,
                        label: 'Camera',
                      ),
                      buildActionButton(
                        onPressed: () =>
                            controller.getImage(ImageSource.gallery),
                        icon: Icons.photo_library,
                        label: 'Gallery',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.image != null) ...[
                    buildTextField(
                      controller: controller.titleController,
                      labelText: 'Task Title',
                      icon: Icons.title,
                    ),
                    const SizedBox(height: 20),
                    buildTextField(
                      controller: controller.areaSizeController,
                      labelText: 'Cleaning Area Size (Square metre)',
                      icon: Icons.square_foot,
                    ),
                    const SizedBox(height: 20),
                    buildTextField(
                      controller: controller.waste_amounteController,
                      labelText: 'Average Garbage Amount (Kg)',
                      icon: Icons.local_grocery_store ,
                    ),
                    const SizedBox(height: 20),
                    buildInfoCard(
                        'Area Cleanliness',
                        controller.areaCleanStatus ?? 'Processing...',
                        Icons.cleaning_services),
                    const SizedBox(height: 10),
                    buildInfoCard(
                        'Waste Type',
                        controller.wasteType ?? 'Processing...',
                        Icons.category),
                    const SizedBox(height: 10),
                    buildInfoCard(
                      'Image Quality',
                      controller.imageQuality != null
                          ? controller.imageQuality!.toStringAsFixed(2)
                          : 'Processing...',
                      Icons.image,
                    ),
                    const SizedBox(height: 10),
                    buildInfoCard(
                      'Location',
                      controller.currentPosition != null
                          ? 'Lat: ${controller.currentPosition!.latitude.toStringAsFixed(4)}, Lon: ${controller.currentPosition!.longitude.toStringAsFixed(4)}'
                          : 'Fetching location...',
                      Icons.location_on,
                    ),
                    const SizedBox(height: 20),
                    buildTextField(
                      controller: controller.feedbackController,
                      labelText: 'Describe the cleaning task',
                      icon: Icons.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    buildActionButton(
                      onPressed: controller.isProcessing
                          ? null
                          : controller.uploadTask,
                      icon: Icons.cloud_upload,
                      label: 'Upload Task',
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageContainer(ImageUploadController controller) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: controller.image == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo, size: 80, color: Colors.grey[400]),
                SizedBox(height: 10),
                Text(
                  'Tap to add photo',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.file(controller.image!, fit: BoxFit.cover),
            ),
    );
  }
}
