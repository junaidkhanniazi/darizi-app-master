import 'package:flutter/material.dart';
import 'package:tailor_managment_system/view/screen/about/about.dart';
import 'package:tailor_managment_system/view/screen/orders/all_orders_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/dashboard/admin_dashboard_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/subscription_requests/subscripton_request_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/subscriptions/add_new_subscription.dart';
import 'package:tailor_managment_system/view/screen/admin/subscriptions/edit_subscription_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/subscriptions/subscription_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/users/client_profile_screen.dart';
import 'package:tailor_managment_system/view/screen/admin/users/user_details.dart';
import 'package:tailor_managment_system/view/screen/auth/forgetpassword/confirmation_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/forgetpassword/forget_password_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/forgetpassword/new_password_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/login_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/signup_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/subscription_plan_screen.dart';
import 'package:tailor_managment_system/view/screen/auth/upload_subscription_prove_screen.dart';
import 'package:tailor_managment_system/view/screen/changepassword/change_password_screen.dart';
import 'package:tailor_managment_system/view/screen/client/client_measurement_screen.dart';
import 'package:tailor_managment_system/view/screen/client/new_client_screen.dart';
import 'package:tailor_managment_system/view/screen/customer/customer_detail_screen.dart';
import 'package:tailor_managment_system/view/screen/customer/customer_screen.dart';
import 'package:tailor_managment_system/view/screen/customer/edit_customer_detail.dart';
import 'package:tailor_managment_system/view/screen/customer/historyorders_screen.dart';
import 'package:tailor_managment_system/view/screen/dashboard/analytics_screen.dart';
import 'package:tailor_managment_system/view/screen/dashboard/dashboard_screen.dart';
import 'package:tailor_managment_system/view/screen/invoice/invoice_list_screen.dart';
import 'package:tailor_managment_system/view/screen/invoice/invoice_screen.dart';
import 'package:tailor_managment_system/view/screen/language_selection/language_selection_screen.dart';
import 'package:tailor_managment_system/view/screen/measurement/all_measurements_screen.dart';
import 'package:tailor_managment_system/view/screen/notification/notification_screen.dart';
import 'package:tailor_managment_system/view/screen/onboarding/onboarding_screen.dart';
import 'package:tailor_managment_system/view/screen/profile/personal_profile_screen.dart';
import 'package:tailor_managment_system/view/screen/profile/profile_screen.dart';
import 'package:tailor_managment_system/view/screen/receipts/receipts_screen.dart';
import 'package:tailor_managment_system/view/screen/splashscreen/splash_screen.dart';
import 'package:tailor_managment_system/view/screen/subscriptions/customer_subscription_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String languageSelection = '/language-selection';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String subscriptionPlans = '/subscription-plans';
  static const String uploadSubscriptionProve = '/upload-subscription-prove';
  static const String forgotPassword = '/forgot-password';
  static const String setPassword = '/set-password';
  static const String passwordSuccess = '/password-success';
  static const String notifications = '/notifications';
  static const String dashboard = '/dashboard';
  static const String addclient = '/addclient';
  static const String profilescreen = '/profilescreen';
  static const String personalprofilescreen = '/personalprofilescreen';
  static const String aboutscreen = '/aboutscreen';
  static const String customerscreen = '/customerscreen';
  static const String customerdetailscreen = '/customerdetailscreen';
  static const String customerorderhistoryscreen =
      '/customerorderhistoryscreen';
  static const String editcustomerdetail = '/editcustomerdetail';
  static const String clientmeasurement = '/clientmeasurement';
  static const String receiptsscreen = '/receiptsscreen';
  static const String invoicescreen = '/invoicescreen';
  static const String invoicelistscreen = '/invoicelistscreen';
  static const String customerSubscriptionScreen =
      '/customer-subscription-screen';
  static const String changepasswordscreen = '/changepasswordscreen';
  static const String ownerAnalytics = '/owner-analytics';
  static const String allOrders = '/all-orders';

  //  **Admin Routes**
  static const String adminDashboard = '/admin-dashboard';
  static const String userDetails = '/user-details';
  static const String subscriptionScreen = '/supscription-screen';
  static const String addNewSubscription = '/add-new-subscription';
  static const String editSubscription = '/edit-Subscription';
  static const String subscriptonRequestScreen = '/subscripton-request-screen';
  static const String allMeasurements = '/allMeasurements';
  static const String adminClientProfile = '/admin-client-profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case languageSelection:
        return MaterialPageRoute(
            builder: (_) => const LanguageSelectionScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case subscriptionPlans:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => SubscriptionPlanScreen(userId: args?['userId']));
      case uploadSubscriptionProve:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => UploadSubscriptionProveScreen(
                usersSubscriptionId: args?['userSubscriptionId']));
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case setPassword:
        return MaterialPageRoute(builder: (_) => const SetPasswordScreen());
      case passwordSuccess:
        return MaterialPageRoute(builder: (_) => const PasswordSuccessScreen());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case AppRoutes.addclient:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => NewClientScreen(
            clientId: args?['clientId']?.toString(),
          ),
        );
      case profilescreen:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case personalprofilescreen:
        return MaterialPageRoute(builder: (_) => const PersonalProfileScreen());
      case aboutscreen:
        return MaterialPageRoute(builder: (_) => const AboutScreen());
      case customerscreen:
        return MaterialPageRoute(builder: (_) => const CustomerScreen());
      case receiptsscreen:
        return MaterialPageRoute(builder: (_) => const ReceiptScreen());
      case invoicescreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => InvoiceScreen(clientId: args['clientId']),
        );
      case customerSubscriptionScreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CustomerSubscriptionScreen(userId: args['userId']),
        );
      case invoicelistscreen:
        return MaterialPageRoute(builder: (_) => const InvoiceListScreen());
      case changepasswordscreen:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case ownerAnalytics:
        return MaterialPageRoute(builder: (_) => const OwnerAnalyticsScreen());
      case allOrders:
        return MaterialPageRoute(builder: (_) => const AllOrdersScreen());
      case clientmeasurement:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MeasurementScreen(
            clothingType: args?["clothingType"],
            gender: args?["gender"] ?? "Men",
          ),
        );
      case editcustomerdetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
            builder: (_) => EditDetailScreen(customerId: args['customerId']));
      case customerdetailscreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
            builder: (_) => CustomerDetailScreen(clientId: args['clientId']));
      case customerorderhistoryscreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
            builder: (_) => HistoryOrdersScreen(clientId: args['clientId']));

      // Admin Routes
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case userDetails:
        return MaterialPageRoute(builder: (_) => const UserDetails());
      case subscriptionScreen:
        return MaterialPageRoute(builder: (_) => const SubscriptionScreen());
      case addNewSubscription:
        return MaterialPageRoute(builder: (_) => const NewSubscriptionScreen());
      case subscriptonRequestScreen:
        return MaterialPageRoute(
            builder: (_) => const SubscriptonRequestScreen());
      case editSubscription:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
            builder: (_) =>
                EditSubscriptionScreen(subscription: args['subscription']));
      case allMeasurements:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => AllMeasurementsScreen(
            clientId: args['clientId'],
          ),
        );
      case adminClientProfile:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
            builder: (_) => ClientProfileScreen(client: args['client']));

      default:
        return MaterialPageRoute(
            builder: (_) => Scaffold(
                  body: Center(
                      child: Text(
                    "No Route Found: ${settings.name}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  )),
                ));
    }
  }
}
