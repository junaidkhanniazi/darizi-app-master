import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class NewSubscriptionScreen extends StatefulWidget {
  const NewSubscriptionScreen({super.key});

  @override
  State<NewSubscriptionScreen> createState() => _NewSubscriptionScreenState();
}

class _NewSubscriptionScreenState extends State<NewSubscriptionScreen> {
  final TextEditingController planNameController = TextEditingController();
  final TextEditingController planDurationController = TextEditingController();
  final TextEditingController planDetailController = TextEditingController();
  final TextEditingController planPriceController = TextEditingController();
  final bool _isLoading = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'New Subscription',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator()) // Loader when fetching data
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      label: 'Plan Name',
                      hint: 'Enter Plan Name',
                      controller: planNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the Plan name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Plan Duration',
                      hint: 'Enter Plan Duration',
                      controller: planDurationController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the plan duration';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Plan Detail',
                      hint: 'Enter Plan Detail',
                      maxLines: 7,
                      controller: planDetailController,
                      keyboardType: TextInputType.multiline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the plan detail';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Plan Price',
                      hint: 'Enter Plan Price',
                      controller: planPriceController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the plan price';
                        } else if (int.parse(value) > 0) {
                          return 'plan price should be greater then 0.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Save Subscription',
                      onPressed: () {
                        final adminProvider =
                            Provider.of<AdminProvider>(context, listen: false);
                        adminProvider.saveSubscriptionToFirestore(
                          planName: planNameController.text,
                          planDuration: planDurationController.text,
                          planDetail: planDetailController.text,
                          planPrice: planPriceController.text,
                          context: context,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}
