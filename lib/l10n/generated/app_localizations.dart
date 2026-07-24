import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TailorBook'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonNA.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get commonNA;

  /// No description provided for @clientNotFound.
  ///
  /// In en, this message translates to:
  /// **'Client not found'**
  String get clientNotFound;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Tailoring Business, Simplified'**
  String get splashTagline;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Manage Tailoring Orders Easily'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Create, track and manage customer orders from a single dashboard.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Store Customer Measurements'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Keep customer profiles, measurements and order history organized.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Track Payments & Deliveries'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Monitor pending payments and delivery schedules with ease.'**
  String get onboardingDesc3;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Language'**
  String get selectLanguageTitle;

  /// No description provided for @selectLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language. You can change this later in settings.'**
  String get selectLanguageSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to your Account'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, please enter your details.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingIn;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccount;

  /// No description provided for @signupLink.
  ///
  /// In en, this message translates to:
  /// **'Signup'**
  String get signupLink;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Account'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your details to get started.'**
  String get signupSubtitle;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Shop Name'**
  String get shopNameHint;

  /// No description provided for @shopAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Address'**
  String get shopAddressLabel;

  /// No description provided for @shopAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Shop Address'**
  String get shopAddressHint;

  /// No description provided for @shopTaglineLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Tagline'**
  String get shopTaglineLabel;

  /// No description provided for @shopTaglineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Professional Stitching Services'**
  String get shopTaglineHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service'**
  String get acceptTerms;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signupButton;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get haveAccount;

  /// No description provided for @loginLink.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLink;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address associated with your account to receive a password reset code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get resetPasswordButton;

  /// No description provided for @toastResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent successfully!'**
  String get toastResetSent;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About GOFTECH'**
  String get aboutTitle;

  /// No description provided for @aboutCompanyDesc.
  ///
  /// In en, this message translates to:
  /// **'GOFTECH is a leading software house specializing in development, marketing, and IT solutions. Our team is dedicated to delivering high-quality solutions that drive success and innovation for businesses worldwide.'**
  String get aboutCompanyDesc;

  /// No description provided for @ourServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get ourServices;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @visitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Our Website'**
  String get visitWebsite;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password and set a new password. The new password must be at least 8 characters long with a mix of letters and numbers.'**
  String get changePasswordSubtitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPasswordLabel;

  /// No description provided for @currentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get currentPasswordHint;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get newPasswordHint;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @confirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your new password'**
  String get confirmNewPasswordHint;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get changePasswordButton;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// No description provided for @editMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Edit Measurement'**
  String get editMeasurement;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get setNewPassword;

  /// No description provided for @setNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a new strong password. Password must be at least 8 characters long with a mix of letters and numbers.'**
  String get setNewPasswordSubtitle;

  /// No description provided for @toastPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully!'**
  String get toastPasswordUpdated;

  /// No description provided for @passwordRecovered.
  ///
  /// In en, this message translates to:
  /// **'Password Recovered\nSuccessfully'**
  String get passwordRecovered;

  /// No description provided for @passwordRecoveredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Return to the login screen to enter the application.'**
  String get passwordRecoveredSubtitle;

  /// No description provided for @returnToLogin.
  ///
  /// In en, this message translates to:
  /// **'Return to Login'**
  String get returnToLogin;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No clients available.'**
  String get noClients;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices found'**
  String get noInvoices;

  /// No description provided for @searchInvoices.
  ///
  /// In en, this message translates to:
  /// **'Search Invoices...'**
  String get searchInvoices;

  /// No description provided for @errEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errEnterValidEmail;

  /// No description provided for @errPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get errPasswordRequired;

  /// No description provided for @errPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long.'**
  String get errPasswordMinLength;

  /// No description provided for @errPasswordComplexity.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one letter and one number.'**
  String get errPasswordComplexity;

  /// No description provided for @errPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errPasswordsDontMatch;

  /// No description provided for @errShopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop Name is required.'**
  String get errShopNameRequired;

  /// No description provided for @errShopAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop Address is required.'**
  String get errShopAddressRequired;

  /// No description provided for @errAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service to continue.'**
  String get errAcceptTerms;

  /// No description provided for @errFillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields.'**
  String get errFillAllFields;

  /// No description provided for @toastAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Verify your email.'**
  String get toastAccountCreated;

  /// No description provided for @errEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. A new verification link has been sent to your inbox.'**
  String get errEmailNotVerified;

  /// No description provided for @toastSubscriptionPending.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is pending. Please wait.'**
  String get toastSubscriptionPending;

  /// No description provided for @toastSubscriptionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is expired. Please renew your plan.'**
  String get toastSubscriptionExpired;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get navInvoice;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get navChangePassword;

  /// No description provided for @navLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get navLogout;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabPastDue.
  ///
  /// In en, this message translates to:
  /// **'Past Due'**
  String get tabPastDue;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @searchOrders.
  ///
  /// In en, this message translates to:
  /// **'Search Orders...'**
  String get searchOrders;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrders;

  /// No description provided for @dueOnDate.
  ///
  /// In en, this message translates to:
  /// **'Due On {date}'**
  String dueOnDate(String date);

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get allCaughtUp;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @personalProfile.
  ///
  /// In en, this message translates to:
  /// **'Personal Profile'**
  String get personalProfile;

  /// No description provided for @profileInformation.
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get profileInformation;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account?'**
  String get deleteAccountConfirm;

  /// No description provided for @selectProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Select Profile Image'**
  String get selectProfileImage;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomers;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search Customers...'**
  String get searchCustomers;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @addNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New Customer'**
  String get addNewCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomer;

  /// No description provided for @addNewOrder.
  ///
  /// In en, this message translates to:
  /// **'Add New Order'**
  String get addNewOrder;

  /// No description provided for @invoiceNothingDue.
  ///
  /// In en, this message translates to:
  /// **'All orders are paid — nothing due to invoice.'**
  String get invoiceNothingDue;

  /// No description provided for @errEnterCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the customer name'**
  String get errEnterCustomerName;

  /// No description provided for @errEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter the phone number'**
  String get errEnterPhone;

  /// No description provided for @errPhoneTooShort.
  ///
  /// In en, this message translates to:
  /// **'Phone number should be at least 10 digits'**
  String get errPhoneTooShort;

  /// No description provided for @errEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter the address'**
  String get errEnterAddress;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerNameLabel;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter customer name'**
  String get customerNameHint;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get phoneNumberHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get addressHint;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGender;

  /// No description provided for @selectClothingType.
  ///
  /// In en, this message translates to:
  /// **'Select Clothing Type'**
  String get selectClothingType;

  /// No description provided for @genderMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get genderMen;

  /// No description provided for @genderWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get genderWomen;

  /// No description provided for @genderKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get genderKids;

  /// No description provided for @measurementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurementsTitle;

  /// No description provided for @noMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements found'**
  String get noMeasurements;

  /// No description provided for @measurementCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measurement} other{{count} measurements}}'**
  String measurementCount(int count);

  /// No description provided for @orderHistory.
  ///
  /// In en, this message translates to:
  /// **'Order History'**
  String get orderHistory;

  /// No description provided for @addMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Add Measurement'**
  String get addMeasurement;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get deliveryDetails;

  /// No description provided for @markUrgent.
  ///
  /// In en, this message translates to:
  /// **'Mark as Urgent'**
  String get markUrgent;

  /// No description provided for @measurementGivenQ.
  ///
  /// In en, this message translates to:
  /// **'Measurement Dress Given?'**
  String get measurementGivenQ;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInch;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @saveMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Save Measurements'**
  String get saveMeasurements;

  /// No description provided for @specialInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter any special instructions...'**
  String get specialInstructionsHint;

  /// No description provided for @enterTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter Total Amount'**
  String get enterTotalAmount;

  /// No description provided for @enterAdvanceAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter Advanced Amount'**
  String get enterAdvanceAmount;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// No description provided for @advanceAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Amount'**
  String get advanceAmountLabel;

  /// No description provided for @dueAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Amount'**
  String get dueAmountLabel;

  /// No description provided for @deliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get deliveryDateLabel;

  /// No description provided for @remindDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind Date'**
  String get remindDateLabel;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set Date'**
  String get setDate;

  /// No description provided for @specialInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Special Instructions'**
  String get specialInstructionsLabel;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @saveOrder.
  ///
  /// In en, this message translates to:
  /// **'Save Order'**
  String get saveOrder;

  /// No description provided for @errEnterMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least one measurement.'**
  String get errEnterMeasurement;

  /// No description provided for @errSelectDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery date.'**
  String get errSelectDeliveryDate;

  /// No description provided for @errSelectRemindDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a remind date.'**
  String get errSelectRemindDate;

  /// No description provided for @errEnterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid total amount.'**
  String get errEnterValidAmount;

  /// No description provided for @errAdvanceNegative.
  ///
  /// In en, this message translates to:
  /// **'Advance amount cannot be negative.'**
  String get errAdvanceNegative;

  /// No description provided for @errAdvanceExceedsTotal.
  ///
  /// In en, this message translates to:
  /// **'Advance amount cannot exceed the total amount.'**
  String get errAdvanceExceedsTotal;

  /// No description provided for @errSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select a gender.'**
  String get errSelectGender;

  /// No description provided for @errSelectClothingType.
  ///
  /// In en, this message translates to:
  /// **'Please select a clothing type.'**
  String get errSelectClothingType;

  /// No description provided for @toastOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order saved successfully!'**
  String get toastOrderSaved;

  /// No description provided for @customerLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer limit reached'**
  String get customerLimitTitle;

  /// No description provided for @customerLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan allows up to {limit} customers. Upgrade your plan to add more.'**
  String customerLimitBody(String plan, int limit);

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @invoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceTitle;

  /// No description provided for @shareInvoice.
  ///
  /// In en, this message translates to:
  /// **'Share Invoice'**
  String get shareInvoice;

  /// No description provided for @shareOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share on WhatsApp'**
  String get shareOnWhatsApp;

  /// No description provided for @billTo.
  ///
  /// In en, this message translates to:
  /// **'Bill To'**
  String get billTo;

  /// No description provided for @invoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String invoiceDate(String date);

  /// No description provided for @balanceAmount.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount}'**
  String balanceAmount(String amount);

  /// No description provided for @invDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get invDescription;

  /// No description provided for @invTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get invTotalPrice;

  /// No description provided for @invAdvPaid.
  ///
  /// In en, this message translates to:
  /// **'Adv. Paid'**
  String get invAdvPaid;

  /// No description provided for @invRemAmt.
  ///
  /// In en, this message translates to:
  /// **'Rem. Amt'**
  String get invRemAmt;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @taxZero.
  ///
  /// In en, this message translates to:
  /// **'Tax (0%)'**
  String get taxZero;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance Due'**
  String get balanceDue;

  /// No description provided for @orderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumberLabel;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDateLabel;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get markCompleted;

  /// No description provided for @updateStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Status'**
  String get updateStatusTitle;

  /// No description provided for @statusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get statusUpdated;

  /// No description provided for @statusUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update status. Please try again.'**
  String get statusUpdateFailed;

  /// No description provided for @printLabel.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printLabel;

  /// No description provided for @clothingTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Clothing Type'**
  String get clothingTypeLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @receiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsTitle;

  /// No description provided for @dueOnReceipt.
  ///
  /// In en, this message translates to:
  /// **'Due: On Receipt'**
  String get dueOnReceipt;

  /// No description provided for @subscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptionsTitle;

  /// No description provided for @tabCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get tabCurrent;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabAllPlans.
  ///
  /// In en, this message translates to:
  /// **'All Plans'**
  String get tabAllPlans;

  /// No description provided for @noSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions found'**
  String get noSubscriptions;

  /// No description provided for @noPlansAvailable.
  ///
  /// In en, this message translates to:
  /// **'No subscription plans available'**
  String get noPlansAvailable;

  /// No description provided for @unknownShop.
  ///
  /// In en, this message translates to:
  /// **'Unknown Shop'**
  String get unknownShop;

  /// No description provided for @noPlan.
  ///
  /// In en, this message translates to:
  /// **'No Plan'**
  String get noPlan;

  /// No description provided for @fromToDates.
  ///
  /// In en, this message translates to:
  /// **'From: {from}    To: {to}'**
  String fromToDates(String from, String to);

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a Plan'**
  String get choosePlan;

  /// No description provided for @selectPlanSignup.
  ///
  /// In en, this message translates to:
  /// **'Select a plan to signup'**
  String get selectPlanSignup;

  /// No description provided for @freeUpper.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get freeUpper;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get currentPlan;

  /// No description provided for @planDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan Duration'**
  String get planDurationLabel;

  /// No description provided for @planPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan Price'**
  String get planPriceLabel;

  /// No description provided for @uploadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload Receipt'**
  String get uploadReceipt;

  /// No description provided for @uploadProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo of your Subscription Proof 🧾'**
  String get uploadProofTitle;

  /// No description provided for @uploadProofSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please upload a valid proof of your subscription. Your data will remain private and secure.'**
  String get uploadProofSubtitle;

  /// No description provided for @selectFile.
  ///
  /// In en, this message translates to:
  /// **'Select file'**
  String get selectFile;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get commonOr;

  /// No description provided for @openCamera.
  ///
  /// In en, this message translates to:
  /// **'Open Camera & Take Photo'**
  String get openCamera;

  /// No description provided for @awaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Receipt uploaded! Awaiting admin approval.'**
  String get awaitingApproval;

  /// No description provided for @freePlanActivated.
  ///
  /// In en, this message translates to:
  /// **'Free plan activated!'**
  String get freePlanActivated;

  /// No description provided for @noReceiptAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Receipt Available'**
  String get noReceiptAvailable;

  /// No description provided for @tapToPreview.
  ///
  /// In en, this message translates to:
  /// **'Tap on the image to preview'**
  String get tapToPreview;

  /// No description provided for @receiptProof.
  ///
  /// In en, this message translates to:
  /// **'Receipt Proof'**
  String get receiptProof;

  /// No description provided for @statusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get statusReceived;

  /// No description provided for @statusStitching.
  ///
  /// In en, this message translates to:
  /// **'Stitching'**
  String get statusStitching;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusPastDue.
  ///
  /// In en, this message translates to:
  /// **'Past Due'**
  String get statusPastDue;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @totalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total Users'**
  String get totalUsers;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get totalOrders;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get totalEarnings;

  /// No description provided for @subscribedUsers.
  ///
  /// In en, this message translates to:
  /// **'Subscribed Users'**
  String get subscribedUsers;

  /// No description provided for @subscriptionRequests.
  ///
  /// In en, this message translates to:
  /// **'Subscription Requests'**
  String get subscriptionRequests;

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @searchNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search name or phone...'**
  String get searchNameOrPhone;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get filterByDate;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @nothingToExport.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export'**
  String get nothingToExport;

  /// No description provided for @exportLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportLabel;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @revenueTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get revenueTotal;

  /// No description provided for @amountCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get amountCollected;

  /// No description provided for @amountOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get amountOutstanding;

  /// No description provided for @avgOrderValue.
  ///
  /// In en, this message translates to:
  /// **'Avg. Order'**
  String get avgOrderValue;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingLabel;

  /// No description provided for @revenueByMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue by month'**
  String get revenueByMonth;

  /// No description provided for @ordersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Orders by status'**
  String get ordersByStatus;

  /// No description provided for @topItems.
  ///
  /// In en, this message translates to:
  /// **'Top items'**
  String get topItems;

  /// No description provided for @notEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get notEnoughData;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @dateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String dateRangeLabel(String from, String to);

  /// No description provided for @allOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get allOrdersTitle;

  /// No description provided for @tabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tabPending;

  /// No description provided for @tabInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get tabInProgress;

  /// No description provided for @tabReadyForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get tabReadyForDelivery;

  /// No description provided for @tabTodayDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Today\'s'**
  String get tabTodayDeliveries;

  /// No description provided for @kpiTotalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get kpiTotalOrders;

  /// No description provided for @kpiPendingOrders.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kpiPendingOrders;

  /// No description provided for @kpiInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get kpiInProgress;

  /// No description provided for @kpiCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kpiCompleted;

  /// No description provided for @kpiTodayDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Deliveries'**
  String get kpiTodayDeliveries;

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get sortOldestFirst;

  /// No description provided for @sortByDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get sortByDeliveryDate;

  /// No description provided for @sortByCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get sortByCustomerName;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterTitle;

  /// No description provided for @filterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get filterDateRange;

  /// No description provided for @filterCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get filterCustomerName;

  /// No description provided for @filterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get filterPhoneNumber;

  /// No description provided for @filterOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get filterOrderNumber;

  /// No description provided for @filterOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get filterOrderStatus;

  /// No description provided for @filterDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get filterDeliveryDate;

  /// No description provided for @filterPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get filterPaymentStatus;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get filterApply;

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get filterClear;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get paymentStatusPartial;

  /// No description provided for @paymentStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get paymentStatusDue;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusReadyForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready for Delivery'**
  String get statusReadyForDelivery;

  /// No description provided for @viewAllOrders.
  ///
  /// In en, this message translates to:
  /// **'View All Orders'**
  String get viewAllOrders;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone or order#'**
  String get searchHint;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders match your filters'**
  String get noOrdersFound;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get totalCustomers;

  /// No description provided for @activeCustomers.
  ///
  /// In en, this message translates to:
  /// **'Active Customers'**
  String get activeCustomers;

  /// No description provided for @inProgressOrders.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgressOrders;

  /// No description provided for @readyForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready for Delivery'**
  String get readyForDelivery;

  /// No description provided for @revenueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get revenueToday;

  /// No description provided for @revenueThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get revenueThisWeek;

  /// No description provided for @revenueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get revenueThisMonth;

  /// No description provided for @ordersToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ordersToday;

  /// No description provided for @ordersThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get ordersThisWeek;

  /// No description provided for @ordersThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get ordersThisMonth;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// No description provided for @customersWithPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Payments'**
  String get customersWithPending;

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Collection Progress'**
  String get collectionProgress;

  /// No description provided for @upcomingDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingDeliveries;

  /// No description provided for @completedDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Completed Deliveries'**
  String get completedDeliveries;

  /// No description provided for @delayedDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get delayedDeliveries;

  /// No description provided for @businessInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get businessInsights;

  /// No description provided for @revenueSection.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenueSection;

  /// No description provided for @orderSection.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orderSection;

  /// No description provided for @customerSection.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customerSection;

  /// No description provided for @deliverySection.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliverySection;

  /// No description provided for @paymentSection.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentSection;

  /// No description provided for @urgentOrders.
  ///
  /// In en, this message translates to:
  /// **'Urgent Orders'**
  String get urgentOrders;

  /// No description provided for @insightHighestMonth.
  ///
  /// In en, this message translates to:
  /// **'Best revenue month: {month} (Rs {amount})'**
  String insightHighestMonth(String month, String amount);

  /// No description provided for @insightTopCustomer.
  ///
  /// In en, this message translates to:
  /// **'Most active customer: {name} ({count} orders)'**
  String insightTopCustomer(String name, int count);

  /// No description provided for @insightPendingBalance.
  ///
  /// In en, this message translates to:
  /// **'{count} customers have pending payments'**
  String insightPendingBalance(int count);

  /// No description provided for @insightReadyDelivery.
  ///
  /// In en, this message translates to:
  /// **'{count} orders are ready for delivery'**
  String insightReadyDelivery(int count);

  /// No description provided for @insightCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Order completion rate: {rate}%'**
  String insightCompletionRate(String rate);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
