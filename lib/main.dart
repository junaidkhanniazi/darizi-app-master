import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/firebase_options.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/user_subscription_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthProvider()), // ✅ Auth Provider
        ChangeNotifierProvider(
            create: (_) => UserSubscriptionProvider()), // ✅ Auth Provider
        ChangeNotifierProvider(
            create: (_) => ClientProvider()), // ✅ Client Provider
        ChangeNotifierProvider(
            create: (_) => OrderProvider()), // ✅ Order Provider
        ChangeNotifierProvider(
            create: (_) => AdminProvider()), // ✅ Admin Provider
      ],
      child: MaterialApp(
        title: 'TailorBook',
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute, // ✅ Replaces `routes`
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
