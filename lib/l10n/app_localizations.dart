import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ca'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EcoMap'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithoutLogin.
  ///
  /// In en, this message translates to:
  /// **'Continue without login'**
  String get continueWithoutLogin;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields to continue.'**
  String get fillAllFields;

  /// No description provided for @fillMandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill the mandatory fields'**
  String get fillMandatoryFields;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @recoverPassword.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get recoverPassword;

  /// No description provided for @orSignInWith.
  ///
  /// In en, this message translates to:
  /// **'or sign in with'**
  String get orSignInWith;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms and conditions'**
  String get acceptTerms;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be between 5 and 20 characters.'**
  String get passwordLength;

  /// No description provided for @passwordsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsNoMatch;

  /// No description provided for @acceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the terms and conditions.'**
  String get acceptTermsRequired;

  /// No description provided for @userRegistered.
  ///
  /// In en, this message translates to:
  /// **'User registered successfully!'**
  String get userRegistered;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editSoon.
  ///
  /// In en, this message translates to:
  /// **'Edit function coming soon!'**
  String get editSoon;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get confirmLogout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirmLogoutYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, log out'**
  String get confirmLogoutYes;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutButton;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'EcoScanner'**
  String get scannerTitle;

  /// No description provided for @scannerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Scanner functionality will go here 📷'**
  String get scannerPlaceholder;

  /// No description provided for @ecotraderTitle.
  ///
  /// In en, this message translates to:
  /// **'EcoTrader'**
  String get ecotraderTitle;

  /// No description provided for @chatsTitle.
  ///
  /// In en, this message translates to:
  /// **'EcoChats'**
  String get chatsTitle;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguageTitle;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @catalan.
  ///
  /// In en, this message translates to:
  /// **'Català'**
  String get catalan;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @typeSite.
  ///
  /// In en, this message translates to:
  /// **'Site type'**
  String get typeSite;

  /// No description provided for @typeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product type'**
  String get typeProduct;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @openOn.
  ///
  /// In en, this message translates to:
  /// **'Open on:'**
  String get openOn;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @dayHint.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayHint;

  /// No description provided for @timeHint.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeHint;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @siteContenedor.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get siteContenedor;

  /// No description provided for @siteDeixalleria.
  ///
  /// In en, this message translates to:
  /// **'Recycling center'**
  String get siteDeixalleria;

  /// No description provided for @sitePuntoLimpio.
  ///
  /// In en, this message translates to:
  /// **'Clean point'**
  String get sitePuntoLimpio;

  /// No description provided for @productPlastico.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get productPlastico;

  /// No description provided for @productVidrio.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get productVidrio;

  /// No description provided for @productPapel.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get productPapel;

  /// No description provided for @uknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get uknownLabel;

  /// No description provided for @selectSiteButton.
  ///
  /// In en, this message translates to:
  /// **'Select site'**
  String get selectSiteButton;

  /// No description provided for @siteNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Site name'**
  String get siteNameLabel;

  /// No description provided for @recyclingPoint.
  ///
  /// In en, this message translates to:
  /// **'Recycling point'**
  String get recyclingPoint;

  /// No description provided for @howToGetThere.
  ///
  /// In en, this message translates to:
  /// **'How to get there'**
  String get howToGetThere;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location service is disabled.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Error obtaining location:'**
  String get locationError;

  /// No description provided for @cannotOpenGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Cannot open Google Maps'**
  String get cannotOpenGoogleMaps;

  /// No description provided for @openGoogleMapsError.
  ///
  /// In en, this message translates to:
  /// **'Error opening Google Maps:'**
  String get openGoogleMapsError;

  /// No description provided for @callLabel.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callLabel;

  /// No description provided for @sessionEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get sessionEndedTitle;

  /// No description provided for @sessionEndedContent.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionEndedContent;

  /// No description provided for @sessionClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session closed'**
  String get sessionClosedTitle;

  /// No description provided for @sessionClosedContent.
  ///
  /// In en, this message translates to:
  /// **'Your session has been logged out successfully.'**
  String get sessionClosedContent;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your profile? This action is permanent and irreversible.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted successfully.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfileButton;

  /// No description provided for @loadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading profile...'**
  String get loadingProfile;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get contactInfo;

  /// No description provided for @labelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get labelName;

  /// No description provided for @labelSurname.
  ///
  /// In en, this message translates to:
  /// **'Surname'**
  String get labelSurname;

  /// No description provided for @labelPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get labelPhone;

  /// No description provided for @labelBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get labelBirthdate;

  /// No description provided for @labelAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get labelAddress;

  /// No description provided for @labelDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get labelDescription;

  /// No description provided for @aboutMe.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutMe;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @cannotConnectServer.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server.'**
  String get cannotConnectServer;

  /// No description provided for @loginRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'To access all features of EcoMap you must log in.'**
  String get loginRequiredMessage;

  /// No description provided for @serverProblemTryAgain.
  ///
  /// In en, this message translates to:
  /// **'There was a problem with the server. Please try again later.'**
  String get serverProblemTryAgain;

  /// No description provided for @productNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available for reservation.'**
  String get productNoLongerAvailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @recharge.
  ///
  /// In en, this message translates to:
  /// **'Recharge'**
  String get recharge;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @supportComing.
  ///
  /// In en, this message translates to:
  /// **'Support function coming soon'**
  String get supportComing;

  /// No description provided for @yourPoints.
  ///
  /// In en, this message translates to:
  /// **'Your points'**
  String get yourPoints;

  /// No description provided for @registerErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error registering user:'**
  String get registerErrorPrefix;

  /// No description provided for @errorLogin.
  ///
  /// In en, this message translates to:
  /// **'Error in logging in:'**
  String get errorLogin;

  /// No description provided for @yesLabel.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesLabel;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get typeMessage;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products have been found'**
  String get noProductsFound;

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProductsAvailable;

  /// No description provided for @noRewardsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No rewards available'**
  String get noRewardsAvailable;

  /// No description provided for @createYourFirstRewardPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create your first reward so customers can redeem it with EcoPoints'**
  String get createYourFirstRewardPrompt;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'You need to log in'**
  String get loginRequired;

  /// No description provided for @loginToCreateProduct.
  ///
  /// In en, this message translates to:
  /// **'Only logged users can create products.'**
  String get loginToCreateProduct;

  /// No description provided for @loginToTradeProduct.
  ///
  /// In en, this message translates to:
  /// **'Only logged users can trade products.'**
  String get loginToTradeProduct;

  /// No description provided for @productCreated.
  ///
  /// In en, this message translates to:
  /// **'Created product'**
  String get productCreated;

  /// No description provided for @createProd.
  ///
  /// In en, this message translates to:
  /// **'Create product'**
  String get createProd;

  /// No description provided for @createReward.
  ///
  /// In en, this message translates to:
  /// **'Create Reward'**
  String get createReward;

  /// No description provided for @rewardInfoDescription.
  ///
  /// In en, this message translates to:
  /// **'The rewards will be published in the marketplace so customers can redeem it with EcoPoints.'**
  String get rewardInfoDescription;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get searchUsers;

  /// No description provided for @nameOrCity.
  ///
  /// In en, this message translates to:
  /// **'Name or city...'**
  String get nameOrCity;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recycle with us'**
  String get welcomeSubtitle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccount;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get loggingIn;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerSubtitle;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get haveAccount;

  /// No description provided for @registering.
  ///
  /// In en, this message translates to:
  /// **'Signing up...'**
  String get registering;

  /// No description provided for @recoverPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover Password'**
  String get recoverPasswordTitle;

  /// No description provided for @recoverPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to reset your password'**
  String get recoverPasswordSubtitle;

  /// No description provided for @sendRecoveryLink.
  ///
  /// In en, this message translates to:
  /// **'Send recovery link'**
  String get sendRecoveryLink;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToLogin;

  /// No description provided for @recoveryEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Recovery email sent!'**
  String get recoveryEmailSent;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get passwordMinLength;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameRequired;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum 2 characters'**
  String get nameMinLength;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a username'**
  String get usernameRequired;

  /// No description provided for @usernameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum 3 characters'**
  String get usernameMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordRequired;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required Field'**
  String get requiredField;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @contactTraderPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Contact trader placeholder'**
  String get contactTraderPlaceholder;

  /// No description provided for @contactTraderButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactTraderButton;

  /// No description provided for @errorCreatingProduct.
  ///
  /// In en, this message translates to:
  /// **'The product could not be created'**
  String get errorCreatingProduct;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// No description provided for @newReward.
  ///
  /// In en, this message translates to:
  /// **'New reward'**
  String get newReward;

  /// No description provided for @rewardDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get rewardDetails;

  /// No description provided for @redeemButton.
  ///
  /// In en, this message translates to:
  /// **'Redeen reward'**
  String get redeemButton;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter title'**
  String get enterTitle;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get enterDescription;

  /// No description provided for @additionalContent.
  ///
  /// In en, this message translates to:
  /// **'Additional content'**
  String get additionalContent;

  /// No description provided for @productCondition.
  ///
  /// In en, this message translates to:
  /// **'Product Condition'**
  String get productCondition;

  /// No description provided for @itemStateNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get itemStateNew;

  /// No description provided for @itemStateLittleUsed.
  ///
  /// In en, this message translates to:
  /// **'Little Used'**
  String get itemStateLittleUsed;

  /// No description provided for @itemStateWidelyUsed.
  ///
  /// In en, this message translates to:
  /// **'Widely Used'**
  String get itemStateWidelyUsed;

  /// No description provided for @itemStateBadCondition.
  ///
  /// In en, this message translates to:
  /// **'Bad Condition'**
  String get itemStateBadCondition;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @imageOptional.
  ///
  /// In en, this message translates to:
  /// **'Image (optional)'**
  String get imageOptional;

  /// No description provided for @nofileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get nofileSelected;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select image'**
  String get selectImage;

  /// No description provided for @selectImageSource.
  ///
  /// In en, this message translates to:
  /// **'Select source'**
  String get selectImageSource;

  /// No description provided for @deleteImage.
  ///
  /// In en, this message translates to:
  /// **'Delete image'**
  String get deleteImage;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @errorSelectingImage.
  ///
  /// In en, this message translates to:
  /// **'Error selecting image'**
  String get errorSelectingImage;

  /// No description provided for @priceInEcopoints.
  ///
  /// In en, this message translates to:
  /// **'Price in EcoPoints'**
  String get priceInEcopoints;

  /// No description provided for @selectPrice.
  ///
  /// In en, this message translates to:
  /// **'Select price'**
  String get selectPrice;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this product? This action is permanent and irreversible.'**
  String get deleteProductConfirm;

  /// No description provided for @deleteProductSuccess.
  ///
  /// In en, this message translates to:
  /// **'The product has been deleted successfully.'**
  String get deleteProductSuccess;

  /// No description provided for @deleteProductButton.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProductButton;

  /// No description provided for @deletePostError.
  ///
  /// In en, this message translates to:
  /// **'Error deleting post'**
  String get deletePostError;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get completeProfile;

  /// No description provided for @updatedProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get updatedProfile;

  /// No description provided for @postUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated'**
  String get postUpdated;

  /// No description provided for @rewardUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reward updated'**
  String get rewardUpdated;

  /// No description provided for @tooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short value'**
  String get tooShort;

  /// No description provided for @detectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Waste Detected!'**
  String get detectionTitle;

  /// No description provided for @noWasteDetected.
  ///
  /// In en, this message translates to:
  /// **'No waste detected'**
  String get noWasteDetected;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @itemsDetected.
  ///
  /// In en, this message translates to:
  /// **'Items Detected'**
  String get itemsDetected;

  /// No description provided for @containers.
  ///
  /// In en, this message translates to:
  /// **'Containers'**
  String get containers;

  /// No description provided for @errorCapturingImage.
  ///
  /// In en, this message translates to:
  /// **'Error capturing image'**
  String get errorCapturingImage;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @containerPlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get containerPlastic;

  /// No description provided for @containerGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get containerGlass;

  /// No description provided for @containerPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get containerPaper;

  /// No description provided for @containerOrganic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get containerOrganic;

  /// No description provided for @containerMetal.
  ///
  /// In en, this message translates to:
  /// **'Metal'**
  String get containerMetal;

  /// No description provided for @noProductsOwner.
  ///
  /// In en, this message translates to:
  /// **'This user doesnt have products published'**
  String get noProductsOwner;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews for this user yet'**
  String get noReviewsYet;

  /// No description provided for @userProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'User profile'**
  String get userProfileTitle;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @reportUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get reportUserTitle;

  /// No description provided for @reportUserConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to report this user?'**
  String get reportUserConfirmationMessage;

  /// No description provided for @reportUserButton.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportUserButton;

  /// No description provided for @userReportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your report. We will review it as soon as possible.'**
  String get userReportedMessage;

  /// No description provided for @blockUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get blockUserTitle;

  /// No description provided for @blockUserConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this user?'**
  String get blockUserConfirmationMessage;

  /// No description provided for @blockUserButton.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockUserButton;

  /// No description provided for @userBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get userBlockedMessage;

  /// No description provided for @reviewsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsSectionTitle;

  /// No description provided for @activeProductsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Active products'**
  String get activeProductsSectionTitle;

  /// No description provided for @tradeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Trade History'**
  String get tradeHistoryTitle;

  /// No description provided for @noCompletedTrades.
  ///
  /// In en, this message translates to:
  /// **'No completed trades'**
  String get noCompletedTrades;

  /// No description provided for @noPendingTrades.
  ///
  /// In en, this message translates to:
  /// **'No pending trades'**
  String get noPendingTrades;

  /// No description provided for @noCancelledTrades.
  ///
  /// In en, this message translates to:
  /// **'No cancelled trades'**
  String get noCancelledTrades;

  /// No description provided for @noTrades.
  ///
  /// In en, this message translates to:
  /// **'No trades'**
  String get noTrades;

  /// No description provided for @unknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownStatus;

  /// No description provided for @rateTransaction.
  ///
  /// In en, this message translates to:
  /// **'Rate trade'**
  String get rateTransaction;

  /// No description provided for @rateUser.
  ///
  /// In en, this message translates to:
  /// **'Rate user'**
  String get rateUser;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @writeYourComment.
  ///
  /// In en, this message translates to:
  /// **'Write your comment...'**
  String get writeYourComment;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @valorationCreated.
  ///
  /// In en, this message translates to:
  /// **'Rating submitted successfully'**
  String get valorationCreated;

  /// No description provided for @errorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorLabel;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for reporting'**
  String get reportReasonLabel;

  /// No description provided for @reportReasonInappropriateContent.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriateContent;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or offensive language'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonFakeProfile.
  ///
  /// In en, this message translates to:
  /// **'Fake profile or impersonation'**
  String get reportReasonFakeProfile;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get reportDescriptionLabel;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly explain what happened'**
  String get reportDescriptionHint;

  /// No description provided for @reportLegalNotice.
  ///
  /// In en, this message translates to:
  /// **'False or abusive reports may result in penalties.'**
  String get reportLegalNotice;

  /// No description provided for @sendReportButton.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get sendReportButton;

  /// No description provided for @reportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'You must select a reason to continue'**
  String get reportReasonRequired;

  /// No description provided for @reportDescriptionRequiredForOther.
  ///
  /// In en, this message translates to:
  /// **'Please provide a description for this reason'**
  String get reportDescriptionRequiredForOther;

  /// No description provided for @reportDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'The description is too long'**
  String get reportDescriptionTooLong;

  /// No description provided for @genericErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again later'**
  String get genericErrorMessage;

  /// No description provided for @confirmBlockButton.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get confirmBlockButton;

  /// No description provided for @blockReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for blocking'**
  String get blockReasonLabel;

  /// No description provided for @blockReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get blockReasonHarassment;

  /// No description provided for @blockReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get blockReasonSpam;

  /// No description provided for @blockReasonInappropriateContent.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get blockReasonInappropriateContent;

  /// No description provided for @blockReasonUnwantedContact.
  ///
  /// In en, this message translates to:
  /// **'Unwanted contact'**
  String get blockReasonUnwantedContact;

  /// No description provided for @blockReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get blockReasonOther;

  /// No description provided for @blockReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'You must select a reason to block this user.'**
  String get blockReasonRequired;

  /// No description provided for @blockLegalNotice.
  ///
  /// In en, this message translates to:
  /// **'By blocking this user, you will no longer be able to see their content or communicate with them. You can unblock them later from settings.'**
  String get blockLegalNotice;

  /// No description provided for @blockFinalConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this user?'**
  String get blockFinalConfirmationMessage;

  /// No description provided for @foundPoint.
  ///
  /// In en, this message translates to:
  /// **'site found'**
  String get foundPoint;

  /// No description provided for @foundPoints.
  ///
  /// In en, this message translates to:
  /// **'sites found'**
  String get foundPoints;

  /// No description provided for @areas.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get areas;

  /// No description provided for @siteRecyclingCenter.
  ///
  /// In en, this message translates to:
  /// **'Recycling center'**
  String get siteRecyclingCenter;

  /// No description provided for @siteBatteries.
  ///
  /// In en, this message translates to:
  /// **'Batteries'**
  String get siteBatteries;

  /// No description provided for @siteMedicinesAndPackaging.
  ///
  /// In en, this message translates to:
  /// **'Medicines and packaging'**
  String get siteMedicinesAndPackaging;

  /// No description provided for @siteGardenWaste.
  ///
  /// In en, this message translates to:
  /// **'Garden waste'**
  String get siteGardenWaste;

  /// No description provided for @siteClothingAndFootwear.
  ///
  /// In en, this message translates to:
  /// **'Clothing and footwear'**
  String get siteClothingAndFootwear;

  /// No description provided for @siteBulkyWaste.
  ///
  /// In en, this message translates to:
  /// **'Bulky waste'**
  String get siteBulkyWaste;

  /// No description provided for @siteGlassContainers.
  ///
  /// In en, this message translates to:
  /// **'Glass containers'**
  String get siteGlassContainers;

  /// No description provided for @siteCoffeeCapsules.
  ///
  /// In en, this message translates to:
  /// **'Coffee capsules'**
  String get siteCoffeeCapsules;

  /// No description provided for @siteUsedCookingOil.
  ///
  /// In en, this message translates to:
  /// **'Used cooking oil'**
  String get siteUsedCookingOil;

  /// No description provided for @siteHouseholdConstructionWaste.
  ///
  /// In en, this message translates to:
  /// **'Household construction waste'**
  String get siteHouseholdConstructionWaste;

  /// No description provided for @siteCommunityComposting.
  ///
  /// In en, this message translates to:
  /// **'Community composting'**
  String get siteCommunityComposting;

  /// No description provided for @productGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get productGlass;

  /// No description provided for @productPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get productPaper;

  /// No description provided for @productPlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get productPlastic;

  /// No description provided for @productOrganic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get productOrganic;

  /// No description provided for @productGeneralWaste.
  ///
  /// In en, this message translates to:
  /// **'General waste'**
  String get productGeneralWaste;

  /// No description provided for @productTextile.
  ///
  /// In en, this message translates to:
  /// **'Textile'**
  String get productTextile;

  /// No description provided for @productElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get productElectronics;

  /// No description provided for @productOil.
  ///
  /// In en, this message translates to:
  /// **'Oil'**
  String get productOil;

  /// No description provided for @productHazardous.
  ///
  /// In en, this message translates to:
  /// **'Hazardous'**
  String get productHazardous;

  /// No description provided for @seeMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'See more information'**
  String get seeMoreInfo;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @redeemedTab.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get redeemedTab;

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// No description provided for @noPointsFoundWithFilters.
  ///
  /// In en, this message translates to:
  /// **'No points found with the name \'{query}\' matching the filters'**
  String noPointsFoundWithFilters(String query);

  /// No description provided for @noPointsFoundWithName.
  ///
  /// In en, this message translates to:
  /// **'No recycling points found with the name \'{query}\''**
  String noPointsFoundWithName(String query);

  /// No description provided for @availablePoints.
  ///
  /// In en, this message translates to:
  /// **'Available points'**
  String get availablePoints;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @redeemComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Redeem feature coming soon!'**
  String get redeemComingSoon;

  /// No description provided for @howToEarnPoints.
  ///
  /// In en, this message translates to:
  /// **'How to earn points?'**
  String get howToEarnPoints;

  /// No description provided for @recycleAtCleanPoints.
  ///
  /// In en, this message translates to:
  /// **'Recycle at clean points'**
  String get recycleAtCleanPoints;

  /// No description provided for @useEcoScanner.
  ///
  /// In en, this message translates to:
  /// **'Use EcoScanner'**
  String get useEcoScanner;

  /// No description provided for @participateInEcoTrader.
  ///
  /// In en, this message translates to:
  /// **'Participate in EcoTrader'**
  String get participateInEcoTrader;

  /// No description provided for @attendEvents.
  ///
  /// In en, this message translates to:
  /// **'Attend events'**
  String get attendEvents;

  /// No description provided for @actionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get actionHistory;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get noTransactions;

  /// No description provided for @startRecyclingToEarnPoints.
  ///
  /// In en, this message translates to:
  /// **'Start recycling to earn points!'**
  String get startRecyclingToEarnPoints;

  /// No description provided for @tapToViewMore.
  ///
  /// In en, this message translates to:
  /// **'Tap to view more'**
  String get tapToViewMore;

  /// No description provided for @ecoPointsAbbrev.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get ecoPointsAbbrev;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes without saving?'**
  String get discardChanges;

  /// No description provided for @discardProduct.
  ///
  /// In en, this message translates to:
  /// **'Discard the product without creating?'**
  String get discardProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @editReward.
  ///
  /// In en, this message translates to:
  /// **'Edit reward'**
  String get editReward;

  /// No description provided for @updateReward.
  ///
  /// In en, this message translates to:
  /// **'Update reward'**
  String get updateReward;

  /// No description provided for @rewardDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reward deleted'**
  String get rewardDeleted;

  /// No description provided for @confirmDeleteRewardMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this reward?'**
  String get confirmDeleteRewardMessage;

  /// No description provided for @editRewardDescription.
  ///
  /// In en, this message translates to:
  /// **'Modify your reward details'**
  String get editRewardDescription;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get changeImage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get confirmDelete;

  /// No description provided for @discardBtn.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardBtn;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get getDirections;

  /// No description provided for @productCatalog.
  ///
  /// In en, this message translates to:
  /// **'Product catalog'**
  String get productCatalog;

  /// No description provided for @allUserReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'All reviews'**
  String get allUserReviewsTitle;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCount(Object count);

  /// No description provided for @viewAllReviews.
  ///
  /// In en, this message translates to:
  /// **'View all reviews'**
  String get viewAllReviews;

  /// No description provided for @reportInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Invalid report data.'**
  String get reportInvalidData;

  /// No description provided for @reportUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User to report not found.'**
  String get reportUserNotFound;

  /// No description provided for @genericReportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to send report.'**
  String get genericReportError;

  /// No description provided for @blockSelfError.
  ///
  /// In en, this message translates to:
  /// **'You cannot block yourself.'**
  String get blockSelfError;

  /// No description provided for @blockUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User to block does not exist.'**
  String get blockUserNotFound;

  /// No description provided for @blockAlreadyBlocked.
  ///
  /// In en, this message translates to:
  /// **'This user is already blocked.'**
  String get blockAlreadyBlocked;

  /// No description provided for @genericBlockError.
  ///
  /// In en, this message translates to:
  /// **'Failed to block user.'**
  String get genericBlockError;

  /// No description provided for @sessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid session.'**
  String get sessionInvalid;

  /// No description provided for @reportFinalConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to send this report?'**
  String get reportFinalConfirmationMessage;

  /// No description provided for @noProductsActive.
  ///
  /// In en, this message translates to:
  /// **'No active products'**
  String get noProductsActive;

  /// No description provided for @allProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'All active products'**
  String get allProductsTitle;

  /// No description provided for @showAllProducts.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAllProducts;

  /// No description provided for @seeFaq.
  ///
  /// In en, this message translates to:
  /// **'See FAQ'**
  String get seeFaq;

  /// No description provided for @faqHeader.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faqHeader;

  /// No description provided for @faqRegisterQ.
  ///
  /// In en, this message translates to:
  /// **'How can I register in the app?'**
  String get faqRegisterQ;

  /// No description provided for @faqRegisterA.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Register\', fill in your details, and confirm your account via email.'**
  String get faqRegisterA;

  /// No description provided for @faqLoginQ.
  ///
  /// In en, this message translates to:
  /// **'How do I log in?'**
  String get faqLoginQ;

  /// No description provided for @faqLoginA.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Log in\', enter your username and password, and confirm.'**
  String get faqLoginA;

  /// No description provided for @faqLogoutQ.
  ///
  /// In en, this message translates to:
  /// **'How do I log out?'**
  String get faqLogoutQ;

  /// No description provided for @faqLogoutA.
  ///
  /// In en, this message translates to:
  /// **'Tap the \'Log out\' button in your profile to exit the app.'**
  String get faqLogoutA;

  /// No description provided for @faqForgotPasswordQ.
  ///
  /// In en, this message translates to:
  /// **'What if I forget my password?'**
  String get faqForgotPasswordQ;

  /// No description provided for @faqForgotPasswordA.
  ///
  /// In en, this message translates to:
  /// **'On the login screen, tap \'Forgot password\' and follow the steps to reset it.'**
  String get faqForgotPasswordA;

  /// No description provided for @faqEditProfileQ.
  ///
  /// In en, this message translates to:
  /// **'Can I edit my profile?'**
  String get faqEditProfileQ;

  /// No description provided for @faqEditProfileA.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap the pencil icon in your profile to update your personal info.'**
  String get faqEditProfileA;

  /// No description provided for @faqEcopointsQ.
  ///
  /// In en, this message translates to:
  /// **'What are EcoPoints?'**
  String get faqEcopointsQ;

  /// No description provided for @faqEcopointsA.
  ///
  /// In en, this message translates to:
  /// **'Ecopoints are points you earn for sustainable actions within the app.'**
  String get faqEcopointsA;

  /// No description provided for @faqRedeemPointsQ.
  ///
  /// In en, this message translates to:
  /// **'How do I redeem my EcoPoints?'**
  String get faqRedeemPointsQ;

  /// No description provided for @faqRedeemPointsA.
  ///
  /// In en, this message translates to:
  /// **'Go to the EcoTrader, select an article, and confirm the operation.'**
  String get faqRedeemPointsA;

  /// No description provided for @faqTransferPointsQ.
  ///
  /// In en, this message translates to:
  /// **'Can I transfer points to another user?'**
  String get faqTransferPointsQ;

  /// No description provided for @faqTransferPointsA.
  ///
  /// In en, this message translates to:
  /// **'No, EcoPoints are personal and non-transferable.'**
  String get faqTransferPointsA;

  /// No description provided for @faqContactSupportQ.
  ///
  /// In en, this message translates to:
  /// **'How do I contact support?'**
  String get faqContactSupportQ;

  /// No description provided for @faqContactSupportA.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Support\' in the app or send an email to support@peskaos.com.'**
  String get faqContactSupportA;

  /// No description provided for @faqAppUpdatesQ.
  ///
  /// In en, this message translates to:
  /// **'How do I update the app?'**
  String get faqAppUpdatesQ;

  /// No description provided for @faqAppUpdatesA.
  ///
  /// In en, this message translates to:
  /// **'The app updates automatically if you have automatic updates enabled in your app store.'**
  String get faqAppUpdatesA;

  /// No description provided for @faqBlockUserQ.
  ///
  /// In en, this message translates to:
  /// **'Can I block someone?'**
  String get faqBlockUserQ;

  /// No description provided for @faqBlockUserA.
  ///
  /// In en, this message translates to:
  /// **'Yes, go to the user\'s profile from chats or EcoTrader and click \'Block\'.'**
  String get faqBlockUserA;

  /// No description provided for @faqReportUserQ.
  ///
  /// In en, this message translates to:
  /// **'Can I report someone?'**
  String get faqReportUserQ;

  /// No description provided for @faqReportUserA.
  ///
  /// In en, this message translates to:
  /// **'Yes, you can report a user for inappropriate content directly in the app.'**
  String get faqReportUserA;

  /// No description provided for @faqHowToEarnEcoPointsQ.
  ///
  /// In en, this message translates to:
  /// **'How can I earn EcoPoints?'**
  String get faqHowToEarnEcoPointsQ;

  /// No description provided for @faqHowToEarnEcoPointsA.
  ///
  /// In en, this message translates to:
  /// **'Earn EcoPoints by selling on EcoTrader, completing verified recycling actions, attending events, or redeeming rewards with EcoPoints.'**
  String get faqHowToEarnEcoPointsA;

  /// No description provided for @faqEcoPointsLimitQ.
  ///
  /// In en, this message translates to:
  /// **'What is a user\'s EcoPoints limit?'**
  String get faqEcoPointsLimitQ;

  /// No description provided for @faqEcoPointsLimitA.
  ///
  /// In en, this message translates to:
  /// **'Each user has a maximum limit of 20,000 EcoPoints.'**
  String get faqEcoPointsLimitA;

  /// No description provided for @faqWhereToThrowQ.
  ///
  /// In en, this message translates to:
  /// **'How can I know where to dispose of an item?'**
  String get faqWhereToThrowQ;

  /// No description provided for @faqWhereToThrowA.
  ///
  /// In en, this message translates to:
  /// **'Go to the \'Scan\' option, enable camera access, and take a photo. The app will tell you where to dispose of the item. If it does not detect it after several attempts, you can search for your item in the waste list in the same section.'**
  String get faqWhereToThrowA;

  /// No description provided for @faqRouteToRecyclingPointQ.
  ///
  /// In en, this message translates to:
  /// **'How can I get a route to a recycling point on the map?'**
  String get faqRouteToRecyclingPointQ;

  /// No description provided for @faqRouteToRecyclingPointA.
  ///
  /// In en, this message translates to:
  /// **'Click \'Get Directions\' on the point and it will open Google Maps with the route.'**
  String get faqRouteToRecyclingPointA;

  /// No description provided for @noRecyclingPoints.
  ///
  /// In en, this message translates to:
  /// **'No recycling points available'**
  String get noRecyclingPoints;

  /// No description provided for @tradeStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Product status'**
  String get tradeStatusTitle;

  /// No description provided for @changeTradeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeTradeStatus;

  /// No description provided for @tradeStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tradeStatusPending;

  /// No description provided for @tradeStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tradeStatusCompleted;

  /// No description provided for @tradeStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tradeStatusCancelled;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allProducts;

  /// No description provided for @selectTradeStatus.
  ///
  /// In en, this message translates to:
  /// **'Select the new status'**
  String get selectTradeStatus;

  /// No description provided for @tradeStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated successfully'**
  String get tradeStatusUpdated;

  /// No description provided for @errorUpdatingTradeStatus.
  ///
  /// In en, this message translates to:
  /// **'Error updating status'**
  String get errorUpdatingTradeStatus;

  /// No description provided for @tradeStatusPendingDescription.
  ///
  /// In en, this message translates to:
  /// **'The product is available for exchange'**
  String get tradeStatusPendingDescription;

  /// No description provided for @tradeStatusCompletedDescription.
  ///
  /// In en, this message translates to:
  /// **'The exchange has been completed'**
  String get tradeStatusCompletedDescription;

  /// No description provided for @tradeStatusCancelledDescription.
  ///
  /// In en, this message translates to:
  /// **'The product is no longer available'**
  String get tradeStatusCancelledDescription;

  /// No description provided for @confirmStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Change status?'**
  String get confirmStatusChange;

  /// No description provided for @confirmStatusChangeMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change the status to {status}?'**
  String confirmStatusChangeMessage(Object status);

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @searchEvents.
  ///
  /// In en, this message translates to:
  /// **'Search events...'**
  String get searchEvents;

  /// No description provided for @noEventsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No events available'**
  String get noEventsAvailable;

  /// No description provided for @eventManagement.
  ///
  /// In en, this message translates to:
  /// **'Event Management'**
  String get eventManagement;

  /// No description provided for @createEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get createEvent;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @deleteEvent.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteEvent;

  /// No description provided for @confirmDeletion.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get confirmDeletion;

  /// No description provided for @confirmDeleteEvent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the event \"{eventName}\"?'**
  String confirmDeleteEvent(Object eventName);

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @eventCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Event created successfully'**
  String get eventCreatedSuccess;

  /// No description provided for @eventUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Event updated successfully'**
  String get eventUpdatedSuccess;

  /// No description provided for @eventDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Event deleted successfully'**
  String get eventDeletedSuccess;

  /// No description provided for @errorCreatingEvent.
  ///
  /// In en, this message translates to:
  /// **'Error creating event'**
  String get errorCreatingEvent;

  /// No description provided for @errorUpdatingEvent.
  ///
  /// In en, this message translates to:
  /// **'Error updating event'**
  String get errorUpdatingEvent;

  /// No description provided for @errorDeletingEvent.
  ///
  /// In en, this message translates to:
  /// **'Error deleting event'**
  String get errorDeletingEvent;

  /// No description provided for @noPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to access this screen'**
  String get noPermission;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @rewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Reward title'**
  String get rewardTitle;

  /// No description provided for @rewardTitleHint.
  ///
  /// In en, this message translates to:
  /// **'E.g., Reusable bag'**
  String get rewardTitleHint;

  /// No description provided for @rewardDescription.
  ///
  /// In en, this message translates to:
  /// **'Reward description'**
  String get rewardDescription;

  /// No description provided for @rewardDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe the reward'**
  String get rewardDescriptionHint;

  /// No description provided for @rewardDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Additional details (how to use it, conditions, etc.)'**
  String get rewardDetailsHint;

  /// No description provided for @rewardEcoPoints.
  ///
  /// In en, this message translates to:
  /// **'EcoPoints required'**
  String get rewardEcoPoints;

  /// No description provided for @rewardEcoPointsHint.
  ///
  /// In en, this message translates to:
  /// **'Amount of EcoPoints'**
  String get rewardEcoPointsHint;

  /// No description provided for @rewardImage.
  ///
  /// In en, this message translates to:
  /// **'Reward image'**
  String get rewardImage;

  /// No description provided for @rewardInformation.
  ///
  /// In en, this message translates to:
  /// **'Reward information'**
  String get rewardInformation;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @selectImagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tap to select image'**
  String get selectImagePlaceholder;

  /// No description provided for @errorServiceNotInitialized.
  ///
  /// In en, this message translates to:
  /// **'Service not initialized, please wait a moment'**
  String get errorServiceNotInitialized;

  /// No description provided for @errorCompletFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all the fields'**
  String get errorCompletFields;

  /// No description provided for @errorInvalidEcoPoints.
  ///
  /// In en, this message translates to:
  /// **'EcoPoints must be: 500, 1000, 2000 or 5000'**
  String get errorInvalidEcoPoints;

  /// No description provided for @errorSelectImage.
  ///
  /// In en, this message translates to:
  /// **'You must select an image'**
  String get errorSelectImage;

  /// No description provided for @rewardUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Reward updated successfully'**
  String get rewardUpdatedSuccess;

  /// No description provided for @rewardCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Reward created successfully'**
  String get rewardCreatedSuccess;

  /// No description provided for @tradeButton.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get tradeButton;

  /// No description provided for @notEnoughEcoPoints.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough EcoPoints for this product.'**
  String get notEnoughEcoPoints;

  /// No description provided for @reservationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product reserved successfully.'**
  String get reservationSuccess;

  /// No description provided for @reservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// No description provided for @reservationsHeader.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsHeader;

  /// No description provided for @errorLoadingReservations.
  ///
  /// In en, this message translates to:
  /// **'Error loading reservations'**
  String get errorLoadingReservations;

  /// No description provided for @noReservations.
  ///
  /// In en, this message translates to:
  /// **'You have no reservations'**
  String get noReservations;

  /// No description provided for @unknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get unknownProduct;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get unknownUser;

  /// No description provided for @goToProduct.
  ///
  /// In en, this message translates to:
  /// **'Go to product'**
  String get goToProduct;

  /// No description provided for @confirmReservation.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmReservation;

  /// No description provided for @cancelReservation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelReservation;

  /// No description provided for @confirmRedeem.
  ///
  /// In en, this message translates to:
  /// **'Confirm Redeem'**
  String get confirmRedeem;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @yourPointsLabel.
  ///
  /// In en, this message translates to:
  /// **'Your points'**
  String get yourPointsLabel;

  /// No description provided for @notEnoughPoints.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get notEnoughPoints;

  /// No description provided for @redeemSuccess.
  ///
  /// In en, this message translates to:
  /// **'Redeem successful!'**
  String get redeemSuccess;

  /// No description provided for @redeemSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You have successfully redeemed the reward:\n\"{rewardName}\"'**
  String redeemSuccessMessage(Object rewardName);

  /// No description provided for @viewMyHistory.
  ///
  /// In en, this message translates to:
  /// **'View my history'**
  String get viewMyHistory;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeem;

  /// No description provided for @costInEcoPoints.
  ///
  /// In en, this message translates to:
  /// **'Cost in EcoPoints'**
  String get costInEcoPoints;

  /// No description provided for @redeemSuccessSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Reward redeemed successfully!'**
  String get redeemSuccessSnackBar;

  /// No description provided for @errorLoadingRewards.
  ///
  /// In en, this message translates to:
  /// **'Error loading rewards'**
  String get errorLoadingRewards;

  /// No description provided for @redeemIntro.
  ///
  /// In en, this message translates to:
  /// **'Redeem your EcoPoints for amazing rewards'**
  String get redeemIntro;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @redeemReward.
  ///
  /// In en, this message translates to:
  /// **'Redeem Reward'**
  String get redeemReward;

  /// No description provided for @alreadyRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Already redeemed'**
  String get alreadyRedeemed;

  /// No description provided for @transactionTypeEarn.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get transactionTypeEarn;

  /// No description provided for @transactionTypeSpend.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get transactionTypeSpend;

  /// No description provided for @transactionSourceSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get transactionSourceSale;

  /// No description provided for @transactionSourceRecycle.
  ///
  /// In en, this message translates to:
  /// **'Recycling'**
  String get transactionSourceRecycle;

  /// No description provided for @transactionSourceRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get transactionSourceRedeem;

  /// No description provided for @transactionSourceReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get transactionSourceReward;

  /// No description provided for @showToInstitution.
  ///
  /// In en, this message translates to:
  /// **'Show this code to the institution to receive your reward'**
  String get showToInstitution;

  /// No description provided for @rewardPrefix.
  ///
  /// In en, this message translates to:
  /// **'Reward: '**
  String get rewardPrefix;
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
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
