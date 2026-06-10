import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';

class EditMeasurementScreen extends StatefulWidget {

  final String clientId;
  final Map<String,dynamic> measurement;

  const EditMeasurementScreen({
    super.key,
    required this.clientId,
    required this.measurement,
  });

  @override
  State<EditMeasurementScreen> createState() => _EditMeasurementScreenState();
}

class _EditMeasurementScreenState extends State<EditMeasurementScreen> {

  Map<String,TextEditingController> controllers = {};

  @override
  void initState() {
    super.initState();

    Map m = widget.measurement["measurements"];

    m.forEach((key,value){

      controllers[key] = TextEditingController(
        text: value.toString(),
      );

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
          AppLocalizations.of(context).editMeasurement,
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            Expanded(
              child: ListView(
                children: controllers.keys.map((key){

                  return Padding(
                    padding: const EdgeInsets.only(bottom:12),

                    child: TextField(
                      controller: controllers[key],
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: key,
                        border: const UnderlineInputBorder(),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                minimumSize: const Size(double.infinity,50),
              ),

              onPressed: () async {

                Map<String,double> values = {};

                controllers.forEach((k,v){
                  values[k] = double.tryParse(v.text) ?? 0;
                });

                await Provider.of<ClientProvider>(context,listen:false)
                    .updateMeasurement(

                  clientId: widget.clientId,
                  measurementId: widget.measurement["id"],
                  clothingType: widget.measurement["clothingType"],
                  measurements: values,
                );

                Navigator.pop(context);
              },

              child: Text(AppLocalizations.of(context).commonUpdate),
            )

          ],
        ),
      ),
    );
  }
}