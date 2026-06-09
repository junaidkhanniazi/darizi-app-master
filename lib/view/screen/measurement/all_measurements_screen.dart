import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconly/iconly.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/screen/measurement/create_measurement_screen.dart';
import 'package:tailor_managment_system/view/screen/measurement/edit_measurement_screen.dart';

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
          "Measurements",
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,color: AppColors.textColor),
          onPressed: ()=>Navigator.pop(context),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(
          Icons.add,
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
          ? const Center(child: Text("No measurements found"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: measurements.length,
        itemBuilder: (context,index){

          final m = measurements[index];

          return Container(
            margin: const EdgeInsets.only(bottom:16),
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.8),
                  offset: const Offset(-4,-4),
                  blurRadius: 8,
                ),
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.2),
                  offset: const Offset(2,2),
                  blurRadius: 4,
                )
              ],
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
                      "${(m["measurements"] as Map).length} measurements",
                      style: AppTheme.subtitleStyle,
                    )
                  ],
                ),

                Row(
                  children: [

                    IconButton(
                      icon: const Icon(IconlyLight.edit,color: AppColors.primaryColor),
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
                      icon: const Icon(Icons.delete,color: Colors.red),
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