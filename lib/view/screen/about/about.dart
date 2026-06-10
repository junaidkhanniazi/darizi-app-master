// import 'package:flutter/material.dart';
// import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
// import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
// import 'package:url_launcher/url_launcher.dart';

// class AboutScreen extends StatelessWidget {
//   const AboutScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         backgroundColor: AppColors.primaryColor.withOpacity(0.3),
//         elevation: 0,
//         centerTitle: true,
//         title: const Text(
//           "About GOFTECH",
//           style: TextStyle(
//               color: AppColors.textColor,
//               fontSize: 20,
//               fontWeight: FontWeight.bold),
//         ),
//       ),
//       body: SingleChildScrollView(
//         // padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Header Section
//             Stack(
//               alignment: Alignment.center,
//               clipBehavior: Clip.none,
//               children: [
//                 Container(
//                   height: 200,
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryColor.withOpacity(0.3),
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(50),
//                       bottomRight: Radius.circular(50),
//                     ),
//                   ),
//                 ),
//                 const Positioned(
//                   top: 150,
//                   child: CircleAvatar(
//                     radius: 50,
//                     backgroundColor: Colors.white,
//                     child: CircleAvatar(
//                       radius: 48,
//                       backgroundImage: AssetImage(Assetspath.adminlogo),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 80),

//             // Company Overview
//             Container(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     const Text(
//                       "GOFTECH is a leading software house specializing in development, marketing, and IT solutions. "
//                       "Our team is dedicated to delivering high-quality solutions that drive success and innovation for businesses worldwide.",
//                       textAlign: TextAlign.center,
//                       style:
//                           TextStyle(fontSize: 16, color: AppColors.textColor),
//                     ),

//                     const SizedBox(height: 10),

//                     // Services Section
//                     _buildSectionTitle("Our Services"),
//                     _buildBulletPoint("💻 Web Development"),
//                     _buildBulletPoint("📱 Mobile App Development"),
//                     _buildBulletPoint("📈 Digital Marketing & SEO"),
//                     _buildBulletPoint("🛒 E-commerce Solutions"),
//                     _buildBulletPoint("🎥 Video Production & Branding"),
//                     _buildBulletPoint("🔍 IT Consulting & Custom Software"),
//                     const SizedBox(height: 20),

//                     // Website Link Button
//                     ElevatedButton(
//                       onPressed: () =>
//                           _launchURL("https://goftechsolutions.com/"),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primaryColor,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8)),
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 12, horizontal: 24),
//                       ),
//                       child: const Text(
//                         "Visit Our Website",
//                         style: TextStyle(fontSize: 16, color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 )),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Text(
//         title,
//         style: const TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: AppColors.primaryColor),
//       ),
//     );
//   }

//   Widget _buildBulletPoint(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//               child: Text(text,
//                   style: const TextStyle(
//                       fontSize: 16, color: AppColors.textColor))),
//         ],
//       ),
//     );
//   }

//   void _launchURL(String url) async {
//     if (!await launchUrl(Uri.parse(url))) {
//       throw 'Could not launch $url';
//     }
//   }
// }


import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  final String phoneNumber = "+923394683250";
  final String email = "info@goftechsolutions.com";
  final String address = "F-2, Second Floor, Near Mini Minor, PWD Islamabad";

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor.withOpacity(0.3),
        elevation: 0,
         leading: IconButton(
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          l.aboutTitle,
          style: const TextStyle(
              color: AppColors.textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// HEADER
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                ),
                const Positioned(
                  top: 150,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 48,
                      backgroundImage: AssetImage(Assetspath.adminlogo),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 80),

            /// CONTENT
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// ABOUT TEXT
                  Text(
                    l.aboutCompanyDesc,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.textColor),
                  ),

                  const SizedBox(height: 15),

                  /// SERVICES
                  _buildSectionTitle(l.ourServices),
                  _buildBulletPoint("💻 Web Development"),
                  _buildBulletPoint("📱 Mobile App Development"),
                  _buildBulletPoint("📈 Digital Marketing & SEO"),
                  _buildBulletPoint("🛒 E-commerce Solutions"),
                  _buildBulletPoint("🎥 Video Production & Branding"),
                  _buildBulletPoint("🔍 IT Consulting & Custom Software"),

                  const SizedBox(height: 20),

                  /// WEBSITE BUTTON
                  ElevatedButton(
                    onPressed: () =>
                        _launchURL("https://goftechsolutions.com/"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 24),
                    ),
                    child: Text(
                      l.visitWebsite,
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// CONTACT SECTION
                  _buildSectionTitle(l.contactUs),

                  _buildBulletPoint("📞 +92 339 4683250"),
                  _buildBulletPoint("📧 info@goftechsolutions.com"),
                  _buildBulletPoint(
                      "📍 F-2, Second Floor, Near Mini Minor, PWD Islamabad"),

                  const SizedBox(height: 20),

                  /// CONTACT BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// CALL
                      ElevatedButton.icon(
                        onPressed: () =>
                            _launchURL("tel:$phoneNumber"),
                        icon: const HugeIcon(icon: HugeIcons.strokeRoundedCall, color: Colors.white),
                        label: Text(l.call),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),

                      const SizedBox(width: 15),

                      /// WHATSAPP
                      ElevatedButton.icon(
                        onPressed: () => _launchURL(
                            "https://wa.me/${phoneNumber.replaceAll('+', '')}"),
                        icon: const HugeIcon(icon: HugeIcons.strokeRoundedBubbleChat, color: Colors.white),
                        label: Text(l.whatsapp),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 16, color: AppColors.textColor))),
        ],
      ),
    );
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}