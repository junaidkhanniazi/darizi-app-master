import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class MeasurementScreen extends StatefulWidget {
  final String clothingType;
  final String gender;

  const MeasurementScreen({
    super.key,
    required this.clothingType,
    required this.gender,
  });

  @override
  _MeasurementScreenState createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  bool isUrgent = false;
  bool measurementGiven = false;
  String armLengthType = 'Half';

  // Guards the save button against double-taps and drives its loading spinner.
  bool _isSaving = false;

  final Map<String, TextEditingController> measurementControllers = {};
  final Map<String, bool> _incSelection = {};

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

  String clothingType = "";

  @override
  void initState() {
    super.initState();

    clothingType = widget.clothingType;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMeasurementFields();
    });
  }

  void _initializeMeasurementFields() {
    final labels = clothingMeasurements[widget.gender]![clothingType]!;

    measurementControllers.clear();

    for (var label in labels) {
      measurementControllers[label] = TextEditingController();
    }

    setState(() {});
  }

  final Map<String, Map<String, List<String>>> clothingMeasurements = {
    "Men": {
      "Kurta": [
        "Length",
        "Shoulder",
        "Chest",
        "Waist",
        "Hip",
        "Sleeve Length",
        "Bicep",
        "Cuff",
        "Neck",
        "Armhole",
        "Front Neck Depth",
        "Back Neck Depth",
        "Side Slit",
        "Pocket Length"
      ],
      "Shalwar Kameez": [
        "Kameez Length",
        "Shoulder",
        "Chest",
        "Waist",
        "Hip",
        "Sleeve Length",
        "Bicep",
        "Cuff",
        "Neck",
        "Armhole",
        "Shalwar Length",
        "Thigh",
        "Knee",
        "Bottom",
        "Shalwar Waist"
      ],
      "Pant": [
        "Pant Length",
        "Waist",
        "Hip",
        "Thigh",
        "Knee",
        "Bottom",
        "Front Rise",
        "Back Rise",
        "Inseam"
      ],
      "Coat": [
        "Coat Length",
        "Shoulder",
        "Chest",
        "Waist",
        "Hip",
        "Sleeve Length",
        "Bicep",
        "Cuff",
        "Neck",
        "Armhole",
        "Front Length",
        "Back Length"
      ],
      "Waistcoat": ["Length", "Chest", "Waist", "Shoulder", "Armhole", "Neck"],
      "Sherwani": [
        "Length",
        "Shoulder",
        "Chest",
        "Waist",
        "Hip",
        "Sleeve Length",
        "Neck",
        "Armhole",
        "Bicep",
        "Cuff"
      ],
    },
    "Women": {
      "Shirt / Kameez": [
        "Length",
        "Shoulder",
        "Bust",
        "Waist",
        "Hip",
        "Sleeve Length",
        "Armhole",
        "Bicep",
        "Cuff",
        "Front Neck Depth",
        "Back Neck Depth",
        "Daman Width"
      ],
      "Trouser": [
        "Length",
        "Waist",
        "Hip",
        "Thigh",
        "Knee",
        "Bottom",
        "Front Rise",
        "Back Rise"
      ],
      "Lehenga": ["Length", "Waist", "Hip", "Flare"],
      "Blouse": [
        "Length",
        "Shoulder",
        "Bust",
        "Waist",
        "Sleeve Length",
        "Armhole",
        "Front Neck Depth",
        "Back Neck Depth"
      ],
      "Maxi": ["Length", "Bust", "Waist", "Hip", "Shoulder", "Sleeve Length"],
      "Abaya": ["Length", "Shoulder", "Bust", "Waist", "Hip", "Sleeve Length"]
    },
    "Kids": {
      "Kurta": [
        "Length",
        "Shoulder",
        "Chest",
        "Waist",
        "Sleeve Length",
        "Armhole",
        "Neck"
      ],
      "Pant": ["Length", "Waist", "Hip", "Thigh", "Knee", "Bottom"],
      "Frock": ["Length", "Chest", "Waist", "Shoulder", "Sleeve Length"],
      "Shirt": ["Length", "Shoulder", "Chest", "Sleeve Length", "Neck"]
    }
  };

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTheme.subtitleStyle
          .copyWith(fontWeight: FontWeight.bold, fontSize: 16),
    );
  }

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

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    FocusScope.of(context).requestFocus(FocusNode());

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryColor,
            hintColor: AppColors.subtitleColor,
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
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          client?.name ?? l.measurementsTitle,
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
            _buildSectionTitle(l.deliveryDetails),
            const SizedBox(height: 8),
            CustomTextField(
              prefixIcon: const Icon(SolarIconsOutline.calendar),
              label: l.deliveryDateLabel,
              hint: l.setDate,
              controller: deliveryDateController,
              readOnly: true,
              onTap: () {
                _selectDate(context, deliveryDateController);
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              prefixIcon: const Icon(SolarIconsOutline.calendar),
              label: l.remindDateLabel,
              hint: l.setDate,
              controller: remindDateController,
              readOnly: true,
              onTap: () {
                _selectDate(context, remindDateController);
              },
            ),
            _buildSwitchTile(l.markUrgent, isUrgent, (value) {
              setState(() {
                isUrgent = value;
              });
            }),
            const SizedBox(height: 16),
            _buildSectionTitle(l.addMeasurement),
            _buildSwitchTile(l.measurementGivenQ, measurementGiven,
                (value) {
              setState(() {
                measurementGiven = value;
              });
            }),
            const SizedBox(height: 16),
            ...measurementControllers.entries.map((entry) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 3.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        entry.key,
                        style: AppTheme.subtitleStyle
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 50),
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
                          // Turn the keyboard's Enter key into a "next" action
                          // and jump straight to the following measurement field
                          // so the user can fill them in without tapping each one.
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                          decoration: InputDecoration(
                            hintText: "00",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade400,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: AppColors.primaryColor,
                                width: 1.0,
                              ),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 5.0),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 1,
                      child: Row(
                        children: [
                          Text(l.unitInch),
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
            _buildSectionTitle(l.paymentStatus),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: l.totalAmountLabel,
                hint: l.enterTotalAmount,
                controller: paymentControllers['totalAmount'],
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _calculateDueAmount();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: l.advanceAmountLabel,
                hint: l.enterAdvanceAmount,
                controller: paymentControllers['advancedAmount'],
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _calculateDueAmount();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: CustomTextField(
                label: l.dueAmountLabel,
                hint: '0',
                controller: paymentControllers['dueAmount'],
                keyboardType: TextInputType.number,
                readOnly: true,
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: l.specialInstructionsLabel,
              hint: l.specialInstructionsHint,
              controller: specialInstructionsController,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            CustomButton(
                text: l.saveMeasurements,
                isLoading: _isSaving,
                onPressed: () async {
                  // Prevent double-taps: ignore if a save is already running.
                  if (_isSaving) return;

                  final clientProvider =
                      Provider.of<ClientProvider>(context, listen: false);

                  _calculateDueAmount();

                  final measurements = <String, double>{};

                  for (var entry in measurementControllers.entries) {
                    double? value = double.tryParse(entry.value.text);

                    if (value != null && value > 0) {
                      measurements[entry.key] = value;
                    }
                  }

                  if (measurements.isEmpty) {
                    showToast(l.errEnterMeasurement, isSuccess: false);
                    return;
                  }

                  if (deliveryDateController.text.isEmpty) {
                    showToast(l.errSelectDeliveryDate, isSuccess: false);
                    return;
                  }

                  if (remindDateController.text.isEmpty) {
                    showToast(l.errSelectRemindDate, isSuccess: false);
                    return;
                  }

                  final totalAmount = double.tryParse(
                          paymentControllers['totalAmount']?.text ?? '0') ??
                      0.0;

                  if (totalAmount <= 0) {
                    showToast(l.errEnterValidAmount, isSuccess: false);
                    return;
                  }

                  final advancedAmount = double.tryParse(
                          paymentControllers['advancedAmount']?.text ?? '0') ??
                      0.0;

                  if (advancedAmount < 0) {
                    showToast(l.errAdvanceNegative, isSuccess: false);
                    return;
                  }

                  if (advancedAmount > totalAmount) {
                    showToast(l.errAdvanceExceedsTotal, isSuccess: false);
                    return;
                  }

                  // Always derive due from total - advance so it can never
                  // drift or be edited into an inconsistent value.
                  final dueAmount = totalAmount - advancedAmount;

                  setState(() => _isSaving = true);
                  try {
                    await clientProvider.saveClientToFirestore(
                      clothingType: "${widget.gender} - $clothingType",
                      gender: widget.gender,
                      measurements: measurements,
                      isUrgent: isUrgent,
                      measurementGiven: measurementGiven,
                      armLengthType: armLengthType,
                      totalAmount: totalAmount,
                      advancedAmount: advancedAmount,
                      dueAmount: dueAmount,
                      deliveryDate: deliveryDateController.text,
                      remindDate: remindDateController.text,
                      specialInstructions: specialInstructionsController.text,
                      context: context,
                    );
                  } finally {
                    // The screen navigates away on success; guard with `mounted`.
                    if (mounted) setState(() => _isSaving = false);
                  }
                }),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void showToast(String message, {bool isSuccess = true}) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: isSuccess ? AppColors.successColor : AppColors.errorColor,
      textColor: Colors.white,
    );
  }
}
