import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart'; // Add provider import
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart'; // Import auth_provider
import 'package:tailor_managment_system/view%20model/provider/locale_provider.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int currentIndex = 3; // Profile is the 4th bottom-nav destination
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _fetchProfileImage();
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
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          // Profile Header Section
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 230,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(80),
                    bottomRight: Radius.circular(80),
                  ),
                ),
              ),
              Positioned(
                top: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: GestureDetector(
                        onTap: () {
                          print("Edit icon tapped"); // Debug print
                          _showImagePickerDialog(context);
                        },
                        child: CircleAvatar(
                          radius: 48,
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!) // Local image
                              : (user?.profileImgUrl != null
                                  ? NetworkImage(
                                      user!.profileImgUrl!) // Firebase image
                                  : const AssetImage(Assetspath.logo)
                                      as ImageProvider),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () {
                          print("Edit icon tapped"); // Debug print
                          _showImagePickerDialog(context);
                        },
                        child: const CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primaryColor,
                          child: HugeIcon(icon: HugeIcons.strokeRoundedEdit02,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 80),
          // Profile Options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildProfileOption(
                  context,
                  label: l.profileInformation,
                  icon: HugeIcons.strokeRoundedUser,
                  onTap: () {
                    Navigator.pushNamed(
                        context, AppRoutes.personalprofilescreen);
                  },
                ),
                _buildProfileOption(
                  context,
                  label: l.language,
                  icon: HugeIcons.strokeRoundedTranslate,
                  trailingText: context.watch<LocaleProvider>().isUrdu
                      ? l.languageUrdu
                      : l.languageEnglish,
                  onTap: () => _showLanguageDialog(context),
                ),
                _buildProfileOption(
                  context,
                  label: l.navAbout,
                  icon: HugeIcons.strokeRoundedInformationCircle,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.aboutscreen);
                  },
                ),
                _buildProfileOption(
                  context,
                  label: l.navChangePassword,
                  icon: HugeIcons.strokeRoundedLockPassword,
                  onTap: () {
                    Navigator.pushNamed(
                        context, AppRoutes.changepasswordscreen);
                  },
                ),
                const Divider(
                  height: 32,
                  thickness: 1,
                  color: Colors.grey,
                ),
                _buildProfileOption(
                  context,
                  label: l.navLogout,
                  icon: HugeIcons.strokeRoundedLogout01,
                  onTap: () async {
                    await authProvider
                        .logout(context); // ✅ Calls Logout Function
                  },
                  isLogout: true,
                ),
                _buildProfileOption(
                  context,
                  label: l.deleteAccount,
                  icon: HugeIcons.strokeRoundedDelete02,
                  onTap: () {
                    _showDeleteAccountDialog(context);
                  },
                  isLogout: true, // Red color
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addclient);
        },
        backgroundColor: AppColors.primaryColor,
        elevation: 6.0,
        shape: const CircleBorder(),
        child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomNavBar(
        currentIndex: currentIndex,
        onItemSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required String label,
    required HugeIconData icon,
    VoidCallback? onTap,
    bool isLogout = false,
    String? trailingText,
  }) {
    return ListTile(
      leading: HugeIcon(icon: icon,
        color: isLogout ? Colors.red : AppColors.primaryColor,
        size: 24,
      ),
      title: Text(
        label,
        style: AppTheme.subtitleStyle.copyWith(
          color: isLogout ? Colors.red : AppTheme.textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: isLogout
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText != null)
                  Text(
                    trailingText,
                    style: AppTheme.subtitleStyle.copyWith(
                      color: AppColors.subtitleColor,
                    ),
                  ),
                const SizedBox(width: 6),
                HugeIcon(icon: Directionality.of(context) == TextDirection.rtl
                      ? HugeIcons.strokeRoundedArrowLeft01
                      : HugeIcons.strokeRoundedArrowRight01,
                  size: 18,
                  color: AppColors.subtitleColor,
                ),
              ],
            ),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final l = AppLocalizations.of(context);
    final localeProvider = context.read<LocaleProvider>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l.languageEnglish),
              trailing: !localeProvider.isUrdu
                  ? const HugeIcon(icon: HugeIcons.strokeRoundedCheckmarkSquare02,
                      color: AppColors.primaryColor)
                  : null,
              onTap: () {
                localeProvider.setLocale(const Locale('en'));
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: Text(l.languageUrdu),
              trailing: localeProvider.isUrdu
                  ? const HugeIcon(icon: HugeIcons.strokeRoundedCheckmarkSquare02,
                      color: AppColors.primaryColor)
                  : null,
              onTap: () {
                localeProvider.setLocale(const Locale('ur'));
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePickerDialog(BuildContext context) {
    final l = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l.selectProfileImage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedImage01),
                title: Text(l.chooseFromGallery),
                onTap: () {
                  _pickAndSaveImage();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedCamera01),
                title: Text(l.takePhoto),
                onTap: () {
                  _pickAndSaveImage();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.commonCancel),
            ),
          ],
        );
      },
    );
  }

// 🔥 Pick Image and Upload
  Future<void> _pickAndSaveImage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    try {
      // ✅ Save Image in Local Storage
      final directory = await getApplicationDocumentsDirectory();
      final localImagePath = '${directory.path}/profile_image.jpg';
      final localImageFile = await imageFile.copy(localImagePath);

      // ✅ Update Firestore with Local File Path
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'profileImgUrl':
            localImagePath, // 🔥 Save local file path instead of URL
      });

      // ✅ Update UI with Local Image
      setState(() {
        _profileImage = localImageFile;
      });

      print("✅ Profile image saved locally: $localImagePath");
    } catch (e) {
      print("❌ Error saving image: $e");
    }
  }
}

void _showDeleteAccountDialog(BuildContext context) {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final user = authProvider.currentUser;

  if (user == null) return;

  final TextEditingController passwordController = TextEditingController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      final l = AppLocalizations.of(context);
      return AlertDialog(
        title: Text(l.deleteAccount),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.deleteAccountConfirm),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l.confirmPasswordLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text(l.commonCancel),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // close dialog

              authProvider.deleteAccount(
                email: user.email,
                password: passwordController.text.trim(),
                context: context,
              );

              Navigator.of(context, rootNavigator: true)
                  .pushNamedAndRemoveUntil(
                AppRoutes.login,
                (route) => true,
              );
            },
            child: Text(l.commonDelete),
          ),
        ],
      );
    },
  );
}
