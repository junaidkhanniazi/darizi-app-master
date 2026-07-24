// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/locale_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/shop_branding_provider.dart';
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
    // Make sure the logo is loaded when the profile screen opens.
    Future.microtask(() {
      Provider.of<ShopBrandingProvider>(context, listen: false).loadLogo();
    });
  }

  Future<void> _fetchProfileImage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists && userDoc['profileImgUrl'] != null) {
        String localImagePath = userDoc['profileImgUrl'];
        File localImageFile = File(localImagePath);

        if (await localImageFile.exists()) {
          setState(() {
            _profileImage = localImageFile;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching local profile image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final branding = Provider.of<ShopBrandingProvider>(context);
    final user = authProvider.currentUser;
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          // ── Profile Header ──────────────────────────────────────────────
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
                        onTap: () => _showImagePickerDialog(context),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor:
                              AppColors.primaryColor.withOpacity(0.12),
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!)
                              : (user?.profileImgUrl != null
                                  ? CachedNetworkImageProvider(
                                      user!.profileImgUrl!)
                                  : null) as ImageProvider?,
                          // No photo yet → clean person-icon placeholder instead
                          // of the app logo.
                          child: (_profileImage == null &&
                                  user?.profileImgUrl == null)
                              ? const Icon(SolarIconsOutline.user,
                                  size: 44, color: AppColors.primaryColor)
                              : null,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => _showImagePickerDialog(context),
                        child: const CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primaryColor,
                          child: Icon(SolarIconsOutline.pen,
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

          // ── Profile Options ─────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildProfileOption(
                  context,
                  label: l.profileInformation,
                  icon: SolarIconsOutline.user,
                  onTap: () => Navigator.pushNamed(
                      context, AppRoutes.personalprofilescreen),
                ),
                _buildProfileOption(
                  context,
                  label: l.language,
                  icon: SolarIconsOutline.global,
                  trailingText: context.watch<LocaleProvider>().isUrdu
                      ? l.languageUrdu
                      : l.languageEnglish,
                  onTap: () => _showLanguageDialog(context),
                ),

                // ── Shop Logo tile ────────────────────────────────────────
                _buildShopLogoTile(context, branding),

                _buildProfileOption(
                  context,
                  label: l.navAbout,
                  icon: SolarIconsOutline.infoCircle,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.aboutscreen),
                ),
                _buildProfileOption(
                  context,
                  label: l.navChangePassword,
                  icon: SolarIconsOutline.lockPassword,
                  onTap: () => Navigator.pushNamed(
                      context, AppRoutes.changepasswordscreen),
                ),
                const Divider(
                  height: 32,
                  thickness: 1,
                  color: Colors.grey,
                ),
                _buildProfileOption(
                  context,
                  label: l.navLogout,
                  icon: SolarIconsOutline.logout,
                  onTap: () async => await authProvider.logout(context),
                  isLogout: true,
                ),
                _buildProfileOption(
                  context,
                  label: l.deleteAccount,
                  icon: SolarIconsOutline.trashBinMinimalistic_2,
                  onTap: () => _showDeleteAccountDialog(context),
                  isLogout: true,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addclient),
        backgroundColor: AppColors.primaryColor,
        elevation: 6.0,
        shape: const CircleBorder(),
        child: const Icon(SolarIconsOutline.addCircle, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomNavBar(
        currentIndex: currentIndex,
        onItemSelected: (index) => setState(() => currentIndex = index),
      ),
    );
  }

  // ── Shop Logo tile ──────────────────────────────────────────────────────

  Widget _buildShopLogoTile(
      BuildContext context, ShopBrandingProvider branding) {
    return ListTile(
      leading: branding.hasLogo
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                branding.logoFile!,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            )
          : const Icon(SolarIconsOutline.gallery,
              color: AppColors.primaryColor,
              size: 24,
            ),
      title: Text(
        'Shop Logo',
        style: AppTheme.subtitleStyle.copyWith(
          color: AppTheme.textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        branding.hasLogo ? 'Tap to change or remove' : 'Add your shop logo',
        style: AppTheme.subtitleStyle.copyWith(
          fontSize: 12,
          color: AppColors.subtitleColor,
        ),
      ),
      trailing: branding.isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (branding.hasLogo)
                  IconButton(
                    icon: const Icon(SolarIconsOutline.trashBinMinimalistic_2,
                      color: AppColors.errorColor,
                      size: 20,
                    ),
                    tooltip: 'Remove logo',
                    onPressed: () => _confirmRemoveLogo(context, branding),
                  ),
                Icon(Directionality.of(context) == TextDirection.rtl
                      ? SolarIconsOutline.altArrowLeft
                      : SolarIconsOutline.altArrowRight,
                  size: 18,
                  color: AppColors.subtitleColor,
                ),
              ],
            ),
      onTap:
          branding.isLoading ? null : () => branding.pickAndUploadLogo(context),
    );
  }

  void _confirmRemoveLogo(BuildContext context, ShopBrandingProvider branding) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove shop logo?'),
        content: const Text('The logo will be removed from invoices and PDFs.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.errorColor),
            onPressed: () {
              Navigator.pop(ctx);
              branding.removeLogo();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildProfileOption(
    BuildContext context, {
    required String label,
    required IconData icon,
    VoidCallback? onTap,
    bool isLogout = false,
    String? trailingText,
  }) {
    return ListTile(
      leading: Icon(icon,
        color: isLogout ? AppColors.errorColor : AppColors.primaryColor,
        size: 24,
      ),
      title: Text(
        label,
        style: AppTheme.subtitleStyle.copyWith(
          color: isLogout ? AppColors.errorColor : AppTheme.textColor,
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
                Icon(Directionality.of(context) == TextDirection.rtl
                      ? SolarIconsOutline.altArrowLeft
                      : SolarIconsOutline.altArrowRight,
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
                  ? const Icon(SolarIconsOutline.checkSquare,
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
                  ? const Icon(SolarIconsOutline.checkSquare,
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
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    final bool hasPhoto =
        _profileImage != null || user?.profileImgUrl != null;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l.selectProfileImage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(SolarIconsOutline.gallery),
                title: Text(l.chooseFromGallery),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndSaveImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(SolarIconsOutline.camera),
                title: Text(l.takePhoto),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndSaveImage(ImageSource.camera);
                },
              ),
              // Only offer removal when there IS a photo to remove.
              if (hasPhoto)
                ListTile(
                  leading: const Icon(SolarIconsOutline.trashBinMinimalistic_2,
                      color: AppColors.errorColor),
                  title: Text(
                    l.removePhoto,
                    style: const TextStyle(color: AppColors.errorColor),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _removeProfileImage();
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

  Future<void> _pickAndSaveImage(ImageSource source) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    try {
      final directory = await getApplicationDocumentsDirectory();
      // Unique filename so the image cache never serves a stale photo after an
      // update (same reasoning as the shop logo).
      final localImagePath =
          '${directory.path}/profile_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final localImageFile = await imageFile.copy(localImagePath);

      final File? previous = _profileImage;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'profileImgUrl': localImagePath});

      if (previous != null) {
        await FileImage(previous).evict();
        try {
          if (previous.existsSync()) await previous.delete();
        } catch (_) {/* best-effort */}
      }

      setState(() {
        _profileImage = localImageFile;
      });
    } catch (e) {
      debugPrint('Error saving image: $e');
    }
  }

  /// Removes the profile photo: clears it from Firestore, the UI, the image
  /// cache and local storage, so the person-icon placeholder shows again.
  Future<void> _removeProfileImage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'profileImgUrl': FieldValue.delete()});

      final File? previous = _profileImage;
      setState(() => _profileImage = null);

      if (previous != null) {
        await FileImage(previous).evict();
        try {
          if (previous.existsSync()) await previous.delete();
        } catch (_) {/* best-effort */}
      }
    } catch (e) {
      debugPrint('Error removing image: $e');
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
            style: TextButton.styleFrom(foregroundColor: AppColors.errorColor),
            onPressed: () {
              Navigator.pop(context);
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
