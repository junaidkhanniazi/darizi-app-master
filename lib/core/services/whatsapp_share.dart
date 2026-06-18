import 'dart:io';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Result of an attempt to share an invoice PDF to WhatsApp, so the caller can
/// surface an accurate message (we never silently fall back to the generic
/// picker without telling the user why).
class WhatsAppShareResult {
  const WhatsAppShareResult({required this.openedDirectChat, this.message});

  /// True when WhatsApp itself was launched directly for the customer (Android
  /// targeted intent). False means we used the OS share sheet instead.
  final bool openedDirectChat;

  /// Optional user-facing explanation (e.g. iOS limitation, WhatsApp missing).
  final String? message;
}

/// Bridges to the native `app/whatsapp` channel (Android) to push the invoice
/// PDF straight into a specific customer's chat. On iOS — where WhatsApp cannot
/// accept a file into a specific conversation — it uses the share sheet and
/// returns an explanation.
class WhatsAppShare {
  static const MethodChannel _channel = MethodChannel('app/whatsapp');

  static Future<bool> isInstalled() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isWhatsAppInstalled') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Shares [filePath] (a PDF) to WhatsApp. [normalizedPhone] is digits-only
  /// international format (e.g. 9230xxxxxxxx). [caption] is the message body.
  static Future<WhatsAppShareResult> sharePdf({
    required String filePath,
    required String normalizedPhone,
    required String caption,
  }) async {
    if (Platform.isAndroid) {
      try {
        final ok = await _channel.invokeMethod<bool>('sharePdfToWhatsApp', {
          'filePath': filePath,
          'phone': normalizedPhone,
          'caption': caption,
        });
        if (ok == true) {
          // WhatsApp opened directly for this customer with the PDF attached.
          return const WhatsAppShareResult(openedDirectChat: true);
        }
        // WhatsApp not installed → fall back so the PDF can still be sent.
        await _shareSheet(filePath, caption);
        return const WhatsAppShareResult(
          openedDirectChat: false,
          message: 'WhatsApp isn\'t installed — opened the share sheet instead.',
        );
      } on PlatformException {
        await _shareSheet(filePath, caption);
        return const WhatsAppShareResult(
          openedDirectChat: false,
          message:
              'Couldn\'t open WhatsApp directly — opened the share sheet instead.',
        );
      }
    }

    // iOS / other: a file cannot be attached to a specific WhatsApp chat, so the
    // share sheet (with the PDF pre-attached) is the closest possible UX.
    await _shareSheet(filePath, caption);
    return const WhatsAppShareResult(
      openedDirectChat: false,
      message:
          'On iOS, WhatsApp can\'t auto-attach a file to a specific chat — pick the customer in the share sheet.',
    );
  }

  static Future<void> _shareSheet(String filePath, String caption) async {
    await Share.shareXFiles(
      [XFile(filePath, mimeType: 'application/pdf')],
      text: caption,
    );
  }
}
