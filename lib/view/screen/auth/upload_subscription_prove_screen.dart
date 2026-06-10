import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';

class UploadSubscriptionProveScreen extends StatefulWidget {
  final String usersSubscriptionId;
  const UploadSubscriptionProveScreen(
      {super.key, required this.usersSubscriptionId});

  @override
  State<UploadSubscriptionProveScreen> createState() =>
      _UploadSubscriptionProveScreen();
}

class _UploadSubscriptionProveScreen
    extends State<UploadSubscriptionProveScreen> {
  File? _selectedImage;
  double _imageHeight = 200; // Default height for upload box

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85, // Optimize image size
    );

    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      // Get image dimensions
      final image = await decodeImageFromList(imageFile.readAsBytesSync());

      setState(() {
        _selectedImage = imageFile;
        _imageHeight =
            image.height / image.width * MediaQuery.of(context).size.width;
        print('1️⃣ $_imageHeight 1️⃣ and ${pickedFile.path}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 100),
              // Progress Bar
              LinearProgressIndicator(
                value: 0.5,
                minHeight: 15,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: Colors.grey.shade300,
                color: AppColors.primaryColor,
              ),
              const SizedBox(height: 20),

              // Title & Description
              Text(
                l.uploadProofTitle,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l.uploadProofSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.subtitleColor),
              ),
              const SizedBox(height: 20),

              // Upload Box
              GestureDetector(
                onTap: () => _pickImage(ImageSource.gallery),
                child: Container(
                  width: double.infinity,
                  height: _selectedImage == null
                      ? 200
                      : _imageHeight, // Dynamic height
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primaryColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const HugeIcon(icon: HugeIcons.strokeRoundedImage01,
                                size: 50, color: AppColors.subtitleColor),
                            const SizedBox(height: 8),
                            Text(l.selectFile,
                                style: const TextStyle(
                                    color: AppColors.subtitleColor)),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _selectedImage!,
                            width: double.infinity,
                            height: _imageHeight, // Adjusted dynamically
                            fit: BoxFit.cover, // Ensures proper fit
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),

              // OR Divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child:
                        Text(l.commonOr, style: const TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                ],
              ),
              const SizedBox(height: 10),

              // Capture Image Button
              ElevatedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedCamera01,
                  color: AppColors.primaryColor,
                ),
                label: Text(l.openCamera),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                  foregroundColor: AppColors.primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Continue Button
              ElevatedButton(
                onPressed: _selectedImage != null
                    ? () {
                        Provider.of<AuthProvider>(context, listen: false)
                            .uploadSubscriptionReceipt(
                                usersSubscriptionId: widget.usersSubscriptionId,
                                image: _selectedImage!,
                                context: context);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l.commonContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
