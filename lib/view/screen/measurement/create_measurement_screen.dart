import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/app_dropdown.dart';

class CreateMeasurementScreen extends StatefulWidget {
  final String clientId;

  const CreateMeasurementScreen({super.key, required this.clientId});

  @override
  State<CreateMeasurementScreen> createState() =>
      _CreateMeasurementScreenState();
}

class _CreateMeasurementScreenState extends State<CreateMeasurementScreen> {
  String selectedGender = "Men";
  String selectedClothing = "Kurta";

  final Map<String, TextEditingController> controllers = {};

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

  @override
  void initState() {
    super.initState();
    initControllers();
  }

  /// Initialize Measurement Controllers
  void initControllers() {
    controllers.clear();

    final measurements =
        clothingMeasurements[selectedGender]![selectedClothing]!;

    for (var m in measurements) {
      controllers[m] = TextEditingController();
    }
  }

  @override
  Widget build(BuildContext context) {
    final clothingTypes = clothingMeasurements[selectedGender]!.keys.toList();
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        title: Text(
          l.addMeasurement,
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// GENDER DROPDOWN
            AppDropdown<String>(
              value: selectedGender,
              label: l.selectGender,
              items: clothingMeasurements.keys.map((gender) {
                return DropdownMenuItem(
                  value: gender,
                  child: Text(gender),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedGender = value!;

                  selectedClothing =
                      clothingMeasurements[selectedGender]!.keys.first;

                  initControllers();
                });
              },
            ),

            const SizedBox(height: AppDimens.gap20),

            /// CLOTHING TYPE
            AppDropdown<String>(
              value: selectedClothing,
              label: l.selectClothingType,
              items: clothingTypes.map((cloth) {
                return DropdownMenuItem(
                  value: cloth,
                  child: Text(cloth),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedClothing = value!;
                  initControllers();
                });
              },
            ),

            const SizedBox(height: AppDimens.gap20),

            /// MEASUREMENTS
            Expanded(
              child: ListView(
                children: controllers.keys.map((key) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.gap12),
                    child: TextField(
                      controller: controllers[key],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: key,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            /// SAVE BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async {
                Map<String, double> values = {};

                controllers.forEach((k, v) {
                  values[k] = double.tryParse(v.text) ?? 0;
                });

                await Provider.of<ClientProvider>(
                  context,
                  listen: false,
                ).addMeasurement(
                  clientId: widget.clientId,
                  gender: selectedGender,
                  clothingType: "$selectedGender - $selectedClothing",
                  measurements: values,
                );

                Navigator.pop(context);
              },
              child: Text(l.commonSave),
            )
          ],
        ),
      ),
    );
  }
}
