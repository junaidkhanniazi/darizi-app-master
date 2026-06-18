package com.goftech.tailor_managment_system

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Hosts the "app/whatsapp" MethodChannel used to share an invoice PDF straight
 * into a specific customer's WhatsApp chat.
 *
 * Why native: WhatsApp deep links (wa.me / whatsapp://send) open a specific
 * chat but accept text only — they cannot attach a file. A file can only be
 * sent through ACTION_SEND. By setting the WhatsApp package on that intent we
 * skip the Android app-chooser, and the unofficial `jid` extra asks WhatsApp to
 * open the given contact's conversation directly with the attachment. If a
 * WhatsApp build ignores `jid`, it still opens inside WhatsApp (no system
 * chooser) on its own picker — the closest technically possible behavior.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "app/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isWhatsAppInstalled" ->
                        result.success(isInstalled("com.whatsapp") || isInstalled("com.whatsapp.w4b"))

                    "sharePdfToWhatsApp" -> {
                        val path = call.argument<String>("filePath")
                        val phone = call.argument<String>("phone")
                        val caption = call.argument<String>("caption") ?: ""
                        if (path == null) {
                            result.error("NO_FILE", "filePath is null", null)
                        } else {
                            result.success(shareToWhatsApp(path, phone, caption))
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun isInstalled(pkg: String): Boolean = try {
        packageManager.getPackageInfo(pkg, 0)
        true
    } catch (e: Exception) {
        false
    }

    /** Returns true if the intent was launched into a WhatsApp variant. */
    private fun shareToWhatsApp(path: String, phone: String?, caption: String): Boolean {
        val file = File(path)
        if (!file.exists()) return false

        // Prefer standard WhatsApp, then WhatsApp Business.
        val pkg = when {
            isInstalled("com.whatsapp") -> "com.whatsapp"
            isInstalled("com.whatsapp.w4b") -> "com.whatsapp.w4b"
            else -> return false
        }

        return try {
            val uri: Uri =
                FileProvider.getUriForFile(this, "$packageName.fileprovider", file)

            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "application/pdf"
                putExtra(Intent.EXTRA_STREAM, uri)
                if (caption.isNotEmpty()) putExtra(Intent.EXTRA_TEXT, caption)
                // Opens the specific conversation directly when supported.
                if (!phone.isNullOrEmpty()) putExtra("jid", "$phone@s.whatsapp.net")
                setPackage(pkg)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }
}
