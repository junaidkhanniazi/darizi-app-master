// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages shop logo upload and branding data used across invoice screens
/// and PDF generation.
///
/// Storage approach: mirrors the existing `profileImgUrl` pattern used by
/// [AuthProvider] / [ProfileScreen] — the logo is saved as a local file path
/// in Firestore under the user's document. No new storage system is introduced.
class ShopBrandingProvider with ChangeNotifier {
  // ── Keys ──────────────────────────────────────────────────────────────────
  static const String _prefKeyLogoPath = 'shop_logo_path';

  // ── Firebase ──────────────────────────────────────────────────────────────
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── State ─────────────────────────────────────────────────────────────────
  File? _logoFile;
  bool _isLoading = false;

  File? get logoFile => _logoFile;
  bool get isLoading => _isLoading;

  /// True when a shop logo has been uploaded.
  bool get hasLogo => _logoFile != null && _logoFile!.existsSync();

  // ── Init ──────────────────────────────────────────────────────────────────

  /// Load the previously saved logo path from SharedPreferences / Firestore.
  /// Call this once from [main] or the first screen that needs the logo.
  Future<void> loadLogo() async {
    try {
      // 1. Fast path: read cached path from SharedPreferences.
      final prefs = await SharedPreferences.getInstance();
      String? path = prefs.getString(_prefKeyLogoPath);

      // 2. If not cached locally, try Firestore.
      if (path == null) {
        final uid = _auth.currentUser?.uid;
        if (uid != null) {
          final doc = await _firestore.collection('users').doc(uid).get();
          path = doc.data()?['shopLogoPath'] as String?;
          if (path != null) {
            await prefs.setString(_prefKeyLogoPath, path);
          }
        }
      }

      if (path != null) {
        final file = File(path);
        if (file.existsSync()) {
          _logoFile = file;
          notifyListeners();
        }
      }
    } catch (e) {
      // Non-critical — fall back to no-logo gracefully.
      debugPrint('ShopBrandingProvider.loadLogo error: $e');
    }
  }

  // ── Logo Upload ───────────────────────────────────────────────────────────

  Future<void> pickAndUploadLogo(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      // Copy to app documents directory so the path survives cache clears.
      final appDir = await getApplicationDocumentsDirectory();
      final dest = '${appDir.path}/shop_logo.png';
      final destFile = await File(picked.path).copy(dest);

      _logoFile = destFile;

      // Persist path in SharedPreferences (fast) and Firestore (durable).
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyLogoPath, dest);

      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _firestore.collection('users').doc(uid).set(
          {'shopLogoPath': dest},
          SetOptions(merge: true),
        );
      }

      _showToast('Shop logo updated successfully!', isSuccess: true);
    } catch (e) {
      _showToast('Could not update logo: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeLogo() async {
    try {
      _logoFile = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKeyLogoPath);

      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _firestore.collection('users').doc(uid).update(
          {'shopLogoPath': FieldValue.delete()},
        );
      }

      _showToast('Shop logo removed.', isSuccess: true);
    } catch (e) {
      _showToast('Could not remove logo: $e');
    }
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
          isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFD32F2F),
      textColor: Colors.white,
      fontSize: 16,
    );
  }
}
