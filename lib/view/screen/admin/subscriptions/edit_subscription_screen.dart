import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class EditSubscriptionScreen extends StatelessWidget {
  final SubscriptionModel subscription;

  const EditSubscriptionScreen({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    TextEditingController planNameController =
        TextEditingController(text: subscription.planName);
    TextEditingController planDetailController =
        TextEditingController(text: subscription.planDetails.join('\n'));
    TextEditingController planDurationController =
        TextEditingController(text: subscription.planDuration);
    TextEditingController planPriceController =
        TextEditingController(text: subscription.planPrice);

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
          'Edit Subscription',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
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
                label: 'Plan Dueration',
                hint: 'Enter Plan Dueration',
                controller: planDurationController,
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
                keyboardType: TextInputType.number,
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
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Update Subscription',
                      onPressed: () {
                        final adminProvider =
                            Provider.of<AdminProvider>(context, listen: false);
                        adminProvider.updateSubscriptionToFirestore(
                          subscriptionId: subscription.id,
                          planName: planNameController.text,
                          planDuration: planDurationController.text,
                          planDetail: planDetailController.text,
                          planPrice: planPriceController.text,
                          context: context,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      text: 'Delete Subscription',
                      isOutlined: true,
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Confirm Deletion'),
                              content: const Text(
                                  'Are you sure you want to delete this subscription? This action cannot be undone.'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context), // Close dialog
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    final adminProvider =
                                        Provider.of<AdminProvider>(context,
                                            listen: false);
                                    adminProvider.deleteSubscription(
                                      subscriptionId: subscription.id,
                                    );
                                    Navigator.pushNamed(
                                        context, AppRoutes.subscriptionScreen);
                                  },
                                  child: const Text('Delete',
                                      style: TextStyle(color: AppColors.errorColor)),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
