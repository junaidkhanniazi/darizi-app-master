// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class MeasurementScreen extends StatefulWidget {
  const MeasurementScreen({super.key});

  @override
  _MeasurementScreenState createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  bool isUrgent = false;
  bool measurementGiven = false;
  String armLengthType = 'Half';
  final Map<String, TextEditingController> measurementControllers = {};
  final Map<String, bool> _incSelection = {}; // Define _incSelection
  String? _focusedField;
  final Map<String, TextEditingController> paymentControllers = {
    'totalAmount': TextEditingController(),
    'advancedAmount': TextEditingController(),
    'dueAmount': TextEditingController(),
  };
  final TextEditingController deliveryDateController = TextEditingController();
  final TextEditingController remindDateController = TextEditingController();
  final TextEditingController specialInstructionsController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final client = Provider.of<ClientProvider>(context, listen: false).client;
    print("🖨️ [MeasurementScreen] provider.client = $client");
    print(
        "🖨️ [MeasurementScreen] client.measurements = ${client?.measurements}");
    _initializeMeasurementFields(client);
  }

  // Initialize measurement fields based on clothing type from Provider
  void _initializeMeasurementFields(ClientModel? client) {
    // get the list of measurement labels
    final labels = client == null
        ? <String>[]
        : _getMeasurementsBasedOnClothingType(client.clothingType);

    // clear out anything from a previous run
    measurementControllers.clear();

    // for each label, create a controller and prefill if there's a saved value
    for (var label in labels) {
      final controller = TextEditingController(
          text: client?.measurements[client.clothingType]?[label]?.toString() ??
              '');
      measurementControllers[label] = controller;
    }

    // now also prefill your payment fields:
    paymentControllers['totalAmount']?.text =
        client?.totalAmount.toString() ?? '';
    paymentControllers['advancedAmount']?.text =
        client?.advancedAmount.toString() ?? '';
    paymentControllers['dueAmount']?.text = client?.dueAmount.toString() ?? '';
  }

  // Get measurements based on clothing type
  List<String> _getMeasurementsBasedOnClothingType(String clothingType) {
    switch (clothingType) {
      case 'Kurta':
        return [
          'Length',
          'Shoulder',
          'Chest',
          'Waist',
          'Hip',
          'Gher',
          'Arm Length',
          'Around Arm',
          'Wrist',
          'Collar Front',
          'Collar Back'
        ];
      case 'Shalwar Kameez':
        return [
          'Kurta Length',
          'Shoulder',
          'Chest',
          'Waist',
          'Hip',
          'Gher',
          'Arm Length',
          'Around Arm',
          'Wrist',
          'Collar Front',
          'Collar Back',
          'Salwar Length',
          'Salwar Waist',
          'Salwar Hip',
          'Around Leg',
          'Mori'
        ];
      case 'Pant':
        return ['Length', 'Waist', 'Hip', 'Thigh', 'Knee', 'Bottom'];
      case 'Coat':
        return [
          'Length',
          'Shoulder',
          'Chest',
          'Waist',
          'Hip',
          'Arm Length',
          'Around Arm',
          'Wrist',
          'Collar Front',
          'Collar Back'
        ];
      case 'Shirt':
        return [
          'Length',
          'Shoulder',
          'Chest',
          'Waist',
          'Hip',
          'Arm Length',
          'Around Arm',
          'Wrist',
          'Collar Front',
          'Collar Back'
        ];
      case 'Paint':
        return ['Length', 'waist', 'Hip'];
      default:
        return []; // Empty if clothing type is not recognized
    }
  }

  //
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTheme.subtitleStyle
          .copyWith(fontWeight: FontWeight.bold, fontSize: 16),
    );
  }

  //
  Widget _buildSwitchTile(
      String title, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: AppTheme.subtitleStyle
                .copyWith(fontWeight: FontWeight.bold, fontSize: 12)),
        Transform.scale(
          scale: 0.8,
          child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primaryColor),
        ),
      ],
    );
  }

  // **Date Picker**
  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    FocusScope.of(context)
        .requestFocus(FocusNode()); // Removes focus before opening picker

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor:
                AppColors.primaryColor, // Theme color for the date picker
            hintColor: AppColors.subtitleColor, // Color of the hint text
            colorScheme:
                const ColorScheme.light(primary: AppColors.primaryColor),
            buttonTheme:
                const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        controller.text =
            "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
      });
    }
  }

  void _calculateDueAmount() {
    final totalAmount =
        double.tryParse(paymentControllers['totalAmount']?.text ?? '0') ?? 0.0;
    final advancedAmount =
        double.tryParse(paymentControllers['advancedAmount']?.text ?? '0') ??
            0.0;
    final dueAmount = totalAmount - advancedAmount;
    paymentControllers['dueAmount']?.text = dueAmount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final client = Provider.of<ClientProvider>(context).client;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          client?.name ?? 'Client Measurement',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Delivery Details'),
            const SizedBox(height: 8),
            CustomTextField(
              prefixIcon: const Icon(IconlyLight.calendar),
              label: 'Delivery Date',
              hint: 'Set Date',
              controller: deliveryDateController,
              readOnly: true,
              onTap: () {
                // Debugging log
                _selectDate(context, deliveryDateController);
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              prefixIcon: const Icon(IconlyLight.calendar),
              label: 'Remind Date',
              hint: 'Set Date',
              controller: remindDateController,
              readOnly: true,
              onTap: () {
                // Debugging log
                _selectDate(context, remindDateController);
              },
            ),
            _buildSwitchTile('Mark as Urgent', isUrgent, (value) {
              setState(() {
                isUrgent = value;
              });
            }),
            const SizedBox(height: 16),
            _buildSectionTitle('Add Measurement'),
            _buildSwitchTile('Measurement Dress Given?', measurementGiven,
                (value) {
              setState(() {
                measurementGiven = value;
              });
            }),
            const SizedBox(height: 16),
            ...measurementControllers.entries.map((entry) {
              // Inside the measurementControllers.entries.map loop
              return Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 3.0),
                child: Row(
                  children: [
                    // Measurement Label
                    Expanded(
                      flex: 1,
                      child: Text(
                        entry
                            .key, // Displays measurement name (Length, Chest, etc.)
                        style: AppTheme.subtitleStyle
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),

                    // Measurement Input Field (Default Line, Box on Click)
                    const SizedBox(
                      width: 50,
                    ),
                    Expanded(
                      flex: 2,
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          setState(() {
                            _focusedField = hasFocus ? entry.key : null;
                          });
                        },
                        child: TextField(
                          controller: entry.value,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: "00",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors
                                    .grey.shade400, // Default underline color
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: AppColors
                                    .primaryColor, // Border when clicked
                                width: 1.0, // Reduced width for smaller line
                              ),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 5.0),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    // "inc" Toggle
                    const Expanded(
                      flex: 1,
                      child: Row(
                        children: [
                          Text("inc"),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            _buildSectionTitle('Payment Status'),

// Total Amount Field
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: 'Total Amount',
                hint: 'Enter Total Amount',
                controller: paymentControllers['totalAmount'],
                keyboardType: TextInputType.number,
                onTap: () {}, // Ensures the tap is recognized
                onChanged: (value) {
                  _calculateDueAmount(); //  Auto-update due amount
                },
              ),
            ),

// Advanced Amount Field
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: 'Advanced Amount',
                hint: 'Enter Advanced Amount',
                controller: paymentControllers['advancedAmount'],
                keyboardType: TextInputType.number,
                onTap: () {},
                onChanged: (value) {
                  _calculateDueAmount(); //  Auto-update due amount
                },
              ),
            ),

// Due Amount (Auto-Calculated)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: 'Due Amount',
                hint: '0',
                controller: paymentControllers['dueAmount'],
                keyboardType: TextInputType.number,
                readOnly: true, //Makes sure user can't edit this field manually
              ),
            ),

            const SizedBox(height: 16),
            CustomTextField(
              label: 'Special Instructions',
              hint: 'Enter any special instructions...',
              controller: specialInstructionsController,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Save Measurements',
              onPressed: () {
                final clientProvider =
                    Provider.of<ClientProvider>(context, listen: false);

                // Ensure due amount is recalculated before saving
                _calculateDueAmount();
                // Collect all measurement values
                final measurements = <String, double>{};
                for (var entry in measurementControllers.entries) {
                  double? value = double.tryParse(entry.value.text);
                  if (value != null && value > 0) {
                    measurements[entry.key] = value;
                  }
                }

                // **🔹 Validation Checks**
                if (measurements.isEmpty) {
                  showToast("Please enter at least one measurement.",
                      isSuccess: false);
                  return;
                }

                if (deliveryDateController.text.isEmpty) {
                  showToast("Please select a delivery date.", isSuccess: false);
                  return;
                }

                if (remindDateController.text.isEmpty) {
                  showToast("Please select a remind date.", isSuccess: false);
                  return;
                }

                final totalAmount = double.tryParse(
                        paymentControllers['totalAmount']?.text ?? '0') ??
                    0.0;
                if (totalAmount <= 0) {
                  showToast("Please enter a valid total amount.",
                      isSuccess: false);
                  return;
                }

                // Collect all measurement values

                // Save measurements under the clothing type
                final Map<String, Map<String, double>> updatedMeasurements = {
                  client!.clothingType: measurements
                };

                // Call provider method to save client
                clientProvider.saveClientToFirestore(
                  measurements: updatedMeasurements,
                  isUrgent: isUrgent,
                  measurementGiven: measurementGiven,
                  totalAmount: double.tryParse(
                          paymentControllers['totalAmount']?.text ?? '0') ??
                      0.0,
                  advancedAmount: double.tryParse(
                          paymentControllers['advancedAmount']?.text ?? '0') ??
                      0.0,
                  dueAmount: double.tryParse(
                          paymentControllers['dueAmount']?.text ?? '0') ??
                      0.0,
                  deliveryDate: deliveryDateController.text,
                  remindDate: remindDateController.text,
                  specialInstructions: specialInstructionsController.text,
                  context: context,
                );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void showToast(String message, {bool isSuccess = true}) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: isSuccess ? Colors.green : Colors.red,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
