import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class NewClientScreen extends StatefulWidget {
  final String? clientId;

  const NewClientScreen({super.key, this.clientId});

  @override
  State<NewClientScreen> createState() => _NewClientScreenState();
}

class _NewClientScreenState extends State<NewClientScreen> {
  String? selectedGender;
  String? selectedItem;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  bool _isLoading = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.clientId != null) {
      _fetchClientData();
    }
    print(widget.clientId);
  }

  Future<void> _fetchClientData() async {
    setState(() {
      _isLoading = true;
    });

    final clientProvider = Provider.of<ClientProvider>(context, listen: false);
    ClientModel? client =
        await clientProvider.fetchClientForPrefill(widget.clientId!);

    if (client != null) {
      setState(() {
        nameController.text = client.name;
        phoneController.text = client.phone;
        addressController.text = client.address;
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          // When opened with an existing clientId, this screen is used to add
          // ANOTHER order for that customer (multiple orders per customer), so
          // their details are prefilled and locked and only the garment differs.
          widget.clientId != null ? l.addNewOrder : l.addNewCustomer,
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator()) // Loader when fetching data
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      label: l.customerNameLabel,
                      hint: l.customerNameHint,
                      controller: nameController,
                      readOnly: widget.clientId != null,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l.errEnterCustomerName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: l.phoneNumberLabel,
                      hint: l.phoneNumberHint,
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      readOnly: widget.clientId != null,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l.errEnterPhone;
                        } else if (value.length < 10) {
                          return l.errPhoneTooShort;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Address is optional — a customer can be saved without it.
                    CustomTextField(
                      label: l.addressLabel,
                      hint: l.addressHint,
                      controller: addressController,
                      readOnly: widget.clientId != null,
                    ),
                    const SizedBox(height: 16),
                    _buildGenderSelector(),
                    const SizedBox(height: 16),
                    _buildClothingTypeSelector(),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: l.commonNext,
                      onPressed: () => _navigateToMeasurementScreen(context),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  final Map<String, List<String>> clothingByGender = {
    "Men": ["Kurta", "Shalwar Kameez", "Pant", "Coat", "Waistcoat", "Sherwani"],
    "Women": [
      "Shirt / Kameez",
      "Trouser",
      "Lehenga",
      "Blouse",
      "Maxi",
      "Abaya"
    ],
    "Kids": ["Kurta", "Pant", "Frock", "Shirt"]
  };

  /// Localized display label for a gender. The stored value stays English
  /// ('Men'/'Women'/'Kids') because it keys the [clothingByGender] map.
  String _genderLabel(BuildContext context, String gender) {
    final l = AppLocalizations.of(context);
    switch (gender) {
      case 'Men':
        return l.genderMen;
      case 'Women':
        return l.genderWomen;
      case 'Kids':
        return l.genderKids;
      default:
        return gender;
    }
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).selectGender,
          style: AppTheme.subtitleStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: ['Men', 'Women', 'Kids'].map((gender) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedGender = gender;
                  selectedItem = null;
                });
              },
              child: Row(
                children: [
                  Icon(selectedGender == gender
                        ? SolarIconsOutline.checkSquare
                        : SolarIconsOutline.recordSquare,
                    color: selectedGender == gender
                        ? AppColors.primaryColor
                        : AppColors.subtitleColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _genderLabel(context, gender),
                    style: AppTheme.subtitleStyle.copyWith(
                      color: selectedGender == gender
                          ? AppColors.primaryColor
                          : AppColors.subtitleColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildClothingTypeSelector() {
    if (selectedGender == null) {
      return const SizedBox();
    }

    final clothingTypes = clothingByGender[selectedGender] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Clothing Type:',
          style: AppTheme.subtitleStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: clothingTypes.map((type) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedItem = type;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selectedItem == type
                          ? AppColors.primaryColor
                          : AppColors.subtitleColor.withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    type,
                    style: AppTheme.subtitleStyle.copyWith(
                      color: selectedItem == type
                          ? AppColors.primaryColor
                          : AppColors.subtitleColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _navigateToMeasurementScreen(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      if (selectedGender == null) {
        _showToast(AppLocalizations.of(context).errSelectGender);
        return;
      }
      if (selectedItem == null) {
        _showToast(AppLocalizations.of(context).errSelectClothingType);
        return;
      }

      Provider.of<ClientProvider>(context, listen: false).setTempClient(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        gender: selectedGender!,
      );

      // Navigator.pushNamed(context, AppRoutes.clientmeasurement);
      Navigator.pushNamed(
        context,
        AppRoutes.clientmeasurement,
        arguments: {
          "clothingType": selectedItem!,
          "gender": selectedGender!,
        },
      );
    } else {
      _showToast(AppLocalizations.of(context).errFillAllFields);
    }
  }

  void _showToast(String message) {
    Provider.of<ClientProvider>(context, listen: false)
        .showToast(message, isSuccess: false);
  }
}
