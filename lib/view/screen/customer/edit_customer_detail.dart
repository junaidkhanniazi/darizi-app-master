// import 'package:flutter/material.dart';
// import 'package:iconly/iconly.dart';
// import 'package:provider/provider.dart';
// import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
// import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
// import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';

// class EditDetailScreen extends StatefulWidget {
//   final String customerId;

//   const EditDetailScreen({super.key, required this.customerId});

//   @override
//   _EditDetailScreenState createState() => _EditDetailScreenState();
// }

// class _EditDetailScreenState extends State<EditDetailScreen> {
//   bool isUrgent = false;
//   bool measurementGiven = false;
//   String armLengthType = 'Half';
//   String clothingType = '';

//   // Controllers for client details
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController addressController = TextEditingController();

//   // Controllers for measurements
//   Map<String, TextEditingController> measurementControllers = {};

//   // Clothing Type Based Measurement Fields
//   final Map<String, List<String>> clothingMeasurements = {
//     'Shalwar Kameez': ['Length', 'Shoulder', 'Chest', 'Waist', 'Hip'],
//     'Coat': ['Length', 'Shoulder', 'Chest', 'Waist', 'Sleeve Length'],
//     'Paint': ['Hip', 'Length', 'Waist'],
//     'Kurta': ['Length', 'Shoulder', 'Chest', 'Waist', 'Hip', 'Sleeve Length'],
//   };

//   @override
//   void initState() {
//     super.initState();
//     _fetchClientData();
//   }

//   // Fetch Client Data from Provider
//   void _fetchClientData() async {
//     final clientProvider = Provider.of<ClientProvider>(context, listen: false);
//     await clientProvider.fetchClientById(widget.customerId);
//     final client = clientProvider.client;

//     if (client != null) {
//       setState(() {
//         isUrgent = client.isUrgent;
//         measurementGiven = client.measurementGiven;
//         armLengthType = client.armLengthType;
//         clothingType =
//             client.clothingType.isNotEmpty ? client.clothingType : '';

//         // Pre-fill client details
//         nameController.text = client.name;
//         phoneController.text = client.phone;
//         addressController.text = client.address;

//         // Ensure only relevant measurement fields are shown
//         List<String> requiredMeasurements =
//             clothingMeasurements[clothingType] ?? [];

//         // Initialize the controllers for the relevant measurements
//         for (var measurement in requiredMeasurements) {
//           if (!measurementControllers.containsKey(measurement)) {
//             measurementControllers[measurement] = TextEditingController(
//               text: client.measurements.containsKey(clothingType) &&
//                       client.measurements[clothingType]!
//                           .containsKey(measurement)
//                   ? client.measurements[clothingType]![measurement]
//                           ?.toString() ??
//                       '0.0'
//                   : '0.0',
//             );
//           }
//         }
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'Edit Client Details',
//           style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
//         ),
//         backgroundColor: AppColors.backgroundColor,
//         elevation: 0,
//       ),
//       body: clothingType.isEmpty
//           ? const Center(
//               child: CircularProgressIndicator()) // Loader while fetching data
//           : SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Client Details Section
//                     Text('Client Details:',
//                         style: AppTheme.subtitleStyle.copyWith(
//                             fontWeight: FontWeight.bold, fontSize: 16)),
//                     const SizedBox(height: 8),
//                     _buildTextField(
//                         'Name', nameController, IconlyLight.profile),
//                     const SizedBox(height: 8),
//                     _buildTextField(
//                         'Phone Number', phoneController, IconlyLight.call),
//                     const SizedBox(height: 8),
//                     _buildTextField(
//                         'Address', addressController, IconlyLight.location),
//                     const Divider(),
//                     const SizedBox(height: 16),

//                     // Clothing Type Display
//                     Text(
//                       'Clothing Type: $clothingType',
//                       style: AppTheme.subtitleStyle.copyWith(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                     const SizedBox(height: 8),

//                     // Measurement Dress Given Toggle
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text('Measurement Dress Given?',
//                             style: AppTheme.subtitleStyle.copyWith(
//                                 fontSize: 10, fontWeight: FontWeight.bold)),
//                         Transform.scale(
//                           scale: 0.6,
//                           child: Switch(
//                             value: measurementGiven,
//                             activeColor: AppColors.primaryColor,
//                             onChanged: (value) =>
//                                 setState(() => measurementGiven = value),
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 16),

//                     // Only Show Measurements Based on Clothing Type
//                     Text('Add Measurement:',
//                         style: AppTheme.subtitleStyle.copyWith(
//                             fontWeight: FontWeight.bold, fontSize: 16)),
//                     const SizedBox(height: 8),

//                     if (clothingMeasurements.containsKey(clothingType))
//                       ...clothingMeasurements[clothingType]!.map(
//                         (item) => _buildMeasurementField(item),
//                       ),

//                     const SizedBox(height: 24),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton(
//                         onPressed: () {
//                           // Save Updated Client Data
//                           final clientProvider = Provider.of<ClientProvider>(
//                               context,
//                               listen: false);
//                           final updatedClient = clientProvider.client!.copyWith(
//                             name: nameController.text,
//                             phone: phoneController.text,
//                             address: addressController.text,
//                             isUrgent: isUrgent,
//                             measurementGiven: measurementGiven,
//                           );

//                           clientProvider.updateClient(updatedClient);
//                           Navigator.pop(context); // Navigate back after saving
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.primaryColor,
//                           foregroundColor: Colors.white,
//                         ),
//                         child: Text('Save',
//                             style: AppTheme.subtitleStyle.copyWith(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold)),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildTextField(
//       String label, TextEditingController controller, prefixIcon) {
//     return TextField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         border: const UnderlineInputBorder(
//           borderSide: BorderSide(color: AppColors.textColor),
//         ),
//         prefixIcon: Icon(prefixIcon, color: AppColors.primaryColor),
//       ),
//       style: AppTheme.subtitleStyle.copyWith(fontSize: 14),
//     );
//   }

//   Widget _buildMeasurementField(String label) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: AppTheme.subtitleStyle.copyWith(
//                 color: AppColors.textColor,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: measurementControllers[label],
//               decoration: const InputDecoration(
//                 border: InputBorder.none,
//                 enabledBorder: UnderlineInputBorder(
//                   borderSide: BorderSide(color: AppColors.textColor),
//                 ),
//               ),
//               keyboardType: TextInputType.number,
//               textAlign: TextAlign.center,
//               style: AppTheme.subtitleStyle.copyWith(fontSize: 14),
//             ),
//           ),
//           const SizedBox(width: 29),
//           Text('inc', style: AppTheme.subtitleStyle),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';

class EditDetailScreen extends StatefulWidget {
  final String customerId;

  const EditDetailScreen({super.key, required this.customerId});

  @override
  _EditDetailScreenState createState() => _EditDetailScreenState();
}

class _EditDetailScreenState extends State<EditDetailScreen> {

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchClientData();
  }

  /// Fetch Client Basic Info
  void _fetchClientData() async {

    final clientProvider = Provider.of<ClientProvider>(context, listen: false);

    await clientProvider.fetchClientById(widget.customerId);

    final client = clientProvider.client;

    if (client != null) {
      setState(() {

        nameController.text = client.name;
        phoneController.text = client.phone;
        addressController.text = client.address;

        isLoading = false;

      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final clientProvider = Provider.of<ClientProvider>(context);

    final client = clientProvider.client;

    return Scaffold(

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Client Details',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(

              child: Padding(
                padding: const EdgeInsets.all(16.0),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    /// Client Details Title
                    Text(
                      'Client Details:',
                      style: AppTheme.subtitleStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// Name Field
                    _buildTextField(
                      'Name',
                      nameController,
                      IconlyLight.profile,
                    ),

                    const SizedBox(height: 8),

                    /// Phone Field
                    _buildTextField(
                      'Phone Number',
                      phoneController,
                      IconlyLight.call,
                    ),

                    const SizedBox(height: 8),

                    /// Address Field
                    _buildTextField(
                      'Address',
                      addressController,
                      IconlyLight.location,
                    ),

                    const SizedBox(height: 24),

                    /// Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: ElevatedButton(

                        onPressed: () {

                          if (client == null) return;

                          final updatedClient = client.copyWith(

                            name: nameController.text.trim(),
                            phone: phoneController.text.trim(),
                            address: addressController.text.trim(),

                          );

                          clientProvider.updateClient(updatedClient);

                          Navigator.pop(context);

                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                        ),

                        child: Text(
                          'Save',
                          style: AppTheme.subtitleStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData prefixIcon,
  ) {

    return TextField(

      controller: controller,

      decoration: InputDecoration(

        labelText: label,

        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.textColor),
        ),

        prefixIcon: Icon(
          prefixIcon,
          color: AppColors.primaryColor,
        ),
      ),

      style: AppTheme.subtitleStyle.copyWith(fontSize: 14),
    );
  }
}