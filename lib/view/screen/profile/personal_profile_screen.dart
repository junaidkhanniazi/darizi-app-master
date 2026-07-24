import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class PersonalProfileScreen extends StatefulWidget {
  const PersonalProfileScreen({super.key});

  @override
  _PersonalProfileScreenState createState() => _PersonalProfileScreenState();
}

class _PersonalProfileScreenState extends State<PersonalProfileScreen> {
  late TextEditingController shopNameController;
  late TextEditingController shopAddressController;
  late TextEditingController shopTaglineController;
  late TextEditingController emailController;
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _fetchProfileImage();
  }

  void _initializeControllers() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    shopNameController = TextEditingController(text: user?.shopName ?? "");
    shopAddressController =
        TextEditingController(text: user?.shopAddress ?? "");
    shopTaglineController =
        TextEditingController(text: user?.shopTagline ?? "");
    emailController = TextEditingController(text: user?.email ?? "");
  }

  Future<void> _fetchProfileImage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    try {
      // ✅ Fetch `profileImageUrl` from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists && userDoc['profileImgUrl'] != null) {
        String localImagePath = userDoc['profileImgUrl']; // 🔥 Local file path
        File localImageFile = File(localImagePath);

        // ✅ Check if file exists locally
        if (await localImageFile.exists()) {
          setState(() {
            _profileImage = localImageFile; // ✅ Load local image
          });
        } else {
          print("⚠️ Profile image file not found locally.");
        }
      }
    } catch (e) {
      print("❌ Error fetching local profile image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final l = AppLocalizations.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          l.personalProfile,
          style: AppTheme.headingStyle,
        ),
        centerTitle: true,
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture Section
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 35,
                backgroundColor: AppColors.primaryColor.withOpacity(0.12),
                backgroundImage:
                    _profileImage != null ? FileImage(_profileImage!) : null,
                // No photo → clean person-icon placeholder (not the app logo).
                child: _profileImage == null
                    ? const Icon(SolarIconsOutline.user,
                        size: 34, color: AppColors.primaryColor)
                    : null,
              ),
            ),
            const SizedBox(height: 24),

            // Shop Name Field
            CustomTextField(
              controller: shopNameController,
              label: l.shopNameLabel,
              hint: l.shopNameHint,
              prefixIcon: const Icon(SolarIconsOutline.user),
            ),
            const SizedBox(height: 16),

            // Shop Address Field
            CustomTextField(
              controller: shopAddressController,
              label: l.shopAddressLabel,
              hint: l.shopAddressHint,
              prefixIcon: const Icon(SolarIconsOutline.mapPoint),
            ),
            const SizedBox(height: 16),

            // Shop Tagline Field (shown under the shop name on invoices)
            CustomTextField(
              controller: shopTaglineController,
              label: l.shopTaglineLabel,
              hint: l.shopTaglineHint,
              prefixIcon: const Icon(SolarIconsOutline.pen),
            ),
            const SizedBox(height: 16),

            // Email Field
            CustomTextField(
              controller: emailController,
              label: l.emailLabel,
              hint: l.emailHint,
              prefixIcon: const Icon(SolarIconsOutline.letter),
            ),
            const SizedBox(height: 24),

            // Update Button
            CustomButton(
              text: authProvider.isLoading ? l.updating : l.updateProfile,
              isLoading: authProvider.isLoading,
              onPressed: () {
                if (authProvider.isLoading) return;
                authProvider.updateUserDetails(
                  shopName: shopNameController.text.isNotEmpty
                      ? shopNameController.text
                      : null,
                  shopAddress: shopAddressController.text.isNotEmpty
                      ? shopAddressController.text
                      : null,
                  // Passed as-is (incl. empty) so the owner can clear it.
                  shopTagline: shopTaglineController.text.trim(),
                  email: emailController.text.isNotEmpty
                      ? emailController.text
                      : null,
                  context: context,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
