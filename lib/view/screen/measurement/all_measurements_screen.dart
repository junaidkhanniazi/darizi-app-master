import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/screen/measurement/create_measurement_screen.dart';
import 'package:tailor_managment_system/view/screen/measurement/edit_measurement_screen.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class AllMeasurementsScreen extends StatefulWidget {
  final String clientId;

  const AllMeasurementsScreen({super.key, required this.clientId});

  @override
  State<AllMeasurementsScreen> createState() => _AllMeasurementsScreenState();
}

class _AllMeasurementsScreenState extends State<AllMeasurementsScreen> {

  List<Map<String,dynamic>> measurements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMeasurements();
  }

  Future<void> fetchMeasurements() async {
    final provider = Provider.of<ClientProvider>(context, listen:false);

    measurements = await provider.fetchMeasurements(widget.clientId);

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context).measurementsTitle,
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        leading: IconButton(
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: ()=>Navigator.pop(context),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        ),
        child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01,
          color: Colors.white,
          size: 30,
        ),
        onPressed: () async {

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreateMeasurementScreen(
                clientId: widget.clientId,
              ),
            ),
          );

          fetchMeasurements();
        },
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : measurements.isEmpty
          ? EmptyState(
              icon: HugeIcons.strokeRoundedAnalytics01,
              message: AppLocalizations.of(context).noMeasurements,
            )
          : ListView.builder(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        itemCount: measurements.length,
        itemBuilder: (context,index){

          final m = measurements[index];

          return Container(
            margin: const EdgeInsets.only(bottom: AppDimens.gap12),
            padding: const EdgeInsets.all(AppDimens.gap16),

            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              boxShadow: AppDimens.cardShadow,
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m["clothingType"],
                      style: AppTheme.headingStyle.copyWith(fontSize:16),
                    ),
                    const SizedBox(height:6),
                    Text(
                      AppLocalizations.of(context)
                          .measurementCount((m["measurements"] as Map).length),
                      style: AppTheme.subtitleStyle,
                    )
                  ],
                ),

                Row(
                  children: [

                    IconButton(
                      icon: const HugeIcon(icon: HugeIcons.strokeRoundedEdit02,color: AppColors.primaryColor),
                      onPressed: () async {

                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditMeasurementScreen(
                              clientId: widget.clientId,
                              measurement: m,
                            ),
                          ),
                        );

                        fetchMeasurements();
                      },
                    ),

                    IconButton(
                      icon: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02,color: Colors.red),
                      onPressed: () async {

                        await Provider.of<ClientProvider>(context,listen:false)
                            .deleteMeasurement(
                          clientId: widget.clientId,
                          measurementId: m["id"],
                        );

                        fetchMeasurements();
                      },
                    )
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }
}