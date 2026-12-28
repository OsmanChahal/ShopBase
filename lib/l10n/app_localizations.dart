import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// Tooltip of the ☰ app-bar button
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get menuOpen;

  /// Screen-reader label of the shrunken app behind the open menu
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get menuClose;

  /// No description provided for @menuFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free Trial'**
  String get menuFreeTrial;

  /// No description provided for @menuSectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get menuSectionBusiness;

  /// No description provided for @menuBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get menuBusinessProfile;

  /// No description provided for @menuExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get menuExchangeRate;

  /// No description provided for @menuChangeRounding.
  ///
  /// In en, this message translates to:
  /// **'Change rounding'**
  String get menuChangeRounding;

  /// No description provided for @menuSectionTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get menuSectionTeam;

  /// No description provided for @menuManageStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage staff'**
  String get menuManageStaff;

  /// No description provided for @menuManageTags.
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get menuManageTags;

  /// No description provided for @menuSectionPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get menuSectionPlan;

  /// No description provided for @menuSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get menuSubscription;

  /// No description provided for @menuSeePlans.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get menuSeePlans;

  /// No description provided for @menuPlansComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Subscription plans comparison is coming soon!'**
  String get menuPlansComingSoon;

  /// No description provided for @menuSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get menuSectionApp;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get menuSignOut;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Tooltip of the language button on the Welcome screen
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageChange;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhone;

  /// No description provided for @languagePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone\'s setting'**
  String get languagePhoneHint;

  /// Always written in English, so English speakers can find it
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Always written in Arabic, so Arabic speakers can find it
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Slogan under the logo while the app starts
  ///
  /// In en, this message translates to:
  /// **'Sell. Stock. Grow.'**
  String get startupSlogan;

  /// Screen-reader label of the animated logo
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// Button and screen title
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// Button and screen title
  ///
  /// In en, this message translates to:
  /// **'Join as Staff'**
  String get authJoinAsStaff;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// A required field's label with its asterisk
  ///
  /// In en, this message translates to:
  /// **'{label} *'**
  String authRequiredField(String label);

  /// Under the app name on the first screen
  ///
  /// In en, this message translates to:
  /// **'Inventory & customer management\nfor your business'**
  String get welcomeTagline;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your business'**
  String get loginSubtitle;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @registerHeading.
  ///
  /// In en, this message translates to:
  /// **'Set up your business'**
  String get registerHeading;

  /// No description provided for @registerIntro.
  ///
  /// In en, this message translates to:
  /// **'Create your account to start managing inventory and sales.'**
  String get registerIntro;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get registerBusinessName;

  /// No description provided for @registerBusinessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your business name'**
  String get registerBusinessNameRequired;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get registerBusinessType;

  /// No description provided for @registerBusinessTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a business type'**
  String get registerBusinessTypeRequired;

  /// Field label, shown when Other is chosen
  ///
  /// In en, this message translates to:
  /// **'Specify Business Type'**
  String get registerBusinessTypeOther;

  /// No description provided for @registerBusinessTypeOtherHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pet Salon, Antique Shop'**
  String get registerBusinessTypeOtherHint;

  /// No description provided for @registerBusinessTypeOtherRequired.
  ///
  /// In en, this message translates to:
  /// **'Please specify your business type'**
  String get registerBusinessTypeOtherRequired;

  /// No description provided for @subscribeTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to ShopBase'**
  String get subscribeTitle;

  /// No description provided for @subscribeBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full experience with a subscription.\nOnline payment will be available soon.'**
  String get subscribeBody;

  /// Whish is a payment brand; keep its name
  ///
  /// In en, this message translates to:
  /// **'Pay with Whish'**
  String get subscribePayWithWhish;

  /// No description provided for @subscribeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get subscribeComingSoon;

  /// No description provided for @subscribeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get subscribeSkip;

  /// No description provided for @subscribeLater.
  ///
  /// In en, this message translates to:
  /// **'You can subscribe later from the menu'**
  String get subscribeLater;

  /// No description provided for @staffJoinHeading.
  ///
  /// In en, this message translates to:
  /// **'Join your team'**
  String get staffJoinHeading;

  /// No description provided for @staffJoinIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to claim your invitation.'**
  String get staffJoinIntro;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get staffJoinFullName;

  /// No description provided for @staffJoinFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get staffJoinFullNameRequired;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get staffJoinContinue;

  /// No description provided for @staffJoinNoInvitation.
  ///
  /// In en, this message translates to:
  /// **'No pending invitation found for this email. Ask your business owner to invite you first.'**
  String get staffJoinNoInvitation;

  /// status is one of the staffInvitationStatus… words
  ///
  /// In en, this message translates to:
  /// **'Your invitation is already in \"{status}\" state.'**
  String staffJoinAlreadyInState(String status);

  /// No description provided for @staffInvitationStatusInvited.
  ///
  /// In en, this message translates to:
  /// **'invited'**
  String get staffInvitationStatusInvited;

  /// No description provided for @staffInvitationStatusAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'awaiting approval'**
  String get staffInvitationStatusAwaitingApproval;

  /// No description provided for @staffInvitationStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'accepted'**
  String get staffInvitationStatusAccepted;

  /// No description provided for @staffInvitationStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'declined'**
  String get staffInvitationStatusDeclined;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get staffWaitingStatusTitle;

  /// No description provided for @staffWaitingCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to check status'**
  String get staffWaitingCheckFailed;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Request Declined'**
  String get staffWaitingDeclinedTitle;

  /// No description provided for @staffWaitingDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request was declined by {business}\'s owner.'**
  String staffWaitingDeclinedBody(String business);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get staffWaitingBackHome;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get staffWaitingPendingTitle;

  /// No description provided for @staffWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {business} to approve your request'**
  String staffWaitingFor(String business);

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get staffPasswordTitle;

  /// No description provided for @staffPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Final Step'**
  String get staffPasswordHeading;

  /// No description provided for @staffPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Create a password to access your new account.'**
  String get staffPasswordIntro;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get staffPasswordComplete;

  /// No description provided for @staffPasswordSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account was created but we could not complete setup. Please contact support.'**
  String get staffPasswordSetupFailed;

  /// No description provided for @noBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'No Business Found'**
  String get noBusinessTitle;

  /// No description provided for @noBusinessBody.
  ///
  /// In en, this message translates to:
  /// **'No business is linked to this account. Please contact support or sign in with a different account.'**
  String get noBusinessBody;

  /// Dialog title and buttons
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutTitle;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @signOutBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t sign out yet'**
  String get signOutBlockedTitle;

  /// Changes that the server refused
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change could not be synced to the server. Signing out now will permanently discard it.} other{{count} changes could not be synced to the server. Signing out now will permanently discard them.}}'**
  String signOutUnsyncedFailed(int count);

  /// Changes still waiting to sync
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not synced yet.} other{{count} changes have not synced yet.}} Connect to the internet and try again, so nothing is lost.'**
  String signOutUnsyncedPending(int count);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Discard & sign out'**
  String get signOutDiscard;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get validationConfirmPassword;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsMismatch;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get businessTypeRestaurant;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get businessTypeCafe;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get businessTypeBakery;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Grocery / Mini Market'**
  String get businessTypeGroceryMiniMarket;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Supermarket'**
  String get businessTypeSupermarket;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Butcher Shop'**
  String get businessTypeButcherShop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Fish Market'**
  String get businessTypeFishMarket;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Clothing Store'**
  String get businessTypeClothingStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Shoe Store'**
  String get businessTypeShoeStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Accessories Store'**
  String get businessTypeAccessoriesStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Jewelry Store'**
  String get businessTypeJewelryStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Perfume Store'**
  String get businessTypePerfumeStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Cosmetics / Beauty Store'**
  String get businessTypeCosmeticsBeautyStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get businessTypePharmacy;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Electronics Store'**
  String get businessTypeElectronicsStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone Store'**
  String get businessTypeMobilePhoneStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Furniture Store'**
  String get businessTypeFurnitureStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Hardware Store'**
  String get businessTypeHardwareStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Toy Store'**
  String get businessTypeToyStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Bookstore / Stationery'**
  String get businessTypeBookstoreStationery;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Honey / Specialty Food Store'**
  String get businessTypeHoneySpecialtyFoodStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Flower Shop'**
  String get businessTypeFlowerShop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Pet Store'**
  String get businessTypePetStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Sporting Goods Store'**
  String get businessTypeSportingGoodsStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Auto Parts Store'**
  String get businessTypeAutoPartsStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Gift Shop'**
  String get businessTypeGiftShop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Home Decor Store'**
  String get businessTypeHomeDecorStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Kitchenware Store'**
  String get businessTypeKitchenwareStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Craft Store'**
  String get businessTypeCraftStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Photography Studio'**
  String get businessTypePhotographyStudio;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Salon / Barbershop'**
  String get businessTypeSalonBarbershop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get businessTypeSpa;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Gym / Fitness Studio'**
  String get businessTypeGymFitnessStudio;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Laundry / Dry Cleaning'**
  String get businessTypeLaundryDryCleaning;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Bike Shop'**
  String get businessTypeBikeShop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Wine / Liquor Store'**
  String get businessTypeWineLiquorStore;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Tobacco / Vape Shop'**
  String get businessTypeTobaccoVapeShop;

  /// Business type (stored in English)
  ///
  /// In en, this message translates to:
  /// **'Art Supply Store'**
  String get businessTypeArtSupplyStore;

  /// Business type: none of the listed ones
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get businessTypeOther;

  /// An LBP amount; amount is already formatted (89,500)
  ///
  /// In en, this message translates to:
  /// **'LBP {amount}'**
  String lbpAmount(String amount);

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// Bottom tab and screen title
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get homeTabDashboard;

  /// Bottom tab
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get homeTabPos;

  /// Bottom tab
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get homeTabInventory;

  /// Bottom tab
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get homeTabCustomers;

  /// No description provided for @homeSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to set up local database'**
  String get homeSetupFailed;

  /// No description provided for @homeNoPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Permissions'**
  String get homeNoPermissionsTitle;

  /// No description provided for @homeNoPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Your staff account has no active permissions assigned. Please ask your administrator to grant you access.'**
  String get homeNoPermissionsBody;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get dashboardToday;

  /// No description provided for @dashboardTodayFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load today\'s data'**
  String get dashboardTodayFailed;

  /// No description provided for @dashboardSalesToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale completed today} other{{count} sales completed today}}'**
  String dashboardSalesToday(int count);

  /// amount is the refunded total, e.g. −$9.00
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 refund} other{{count} refunds}} {amount}'**
  String dashboardRefundsToday(int count, String amount);

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Financial Insights'**
  String get dashboardFinancial;

  /// No description provided for @dashboardNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Estimated Net Profit'**
  String get dashboardNetProfit;

  /// Badge when the month is in profit
  ///
  /// In en, this message translates to:
  /// **'+Profit'**
  String get dashboardProfit;

  /// Badge when the month is at a loss
  ///
  /// In en, this message translates to:
  /// **'-Loss'**
  String get dashboardLoss;

  /// No description provided for @dashboardMonthRevenue.
  ///
  /// In en, this message translates to:
  /// **'This Month Revenue'**
  String get dashboardMonthRevenue;

  /// No description provided for @dashboardRecurringExpenses.
  ///
  /// In en, this message translates to:
  /// **'Recurring Expenses'**
  String get dashboardRecurringExpenses;

  /// No description provided for @dashboardOneOffExpenses.
  ///
  /// In en, this message translates to:
  /// **'One-Off Expenses'**
  String get dashboardOneOffExpenses;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add Sale'**
  String get dashboardAddSale;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Manage Expenses'**
  String get dashboardManageExpenses;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Inventory Overview'**
  String get dashboardInventory;

  /// No description provided for @dashboardInventoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load inventory'**
  String get dashboardInventoryFailed;

  /// No description provided for @dashboardStockValue.
  ///
  /// In en, this message translates to:
  /// **'Total Stock Value'**
  String get dashboardStockValue;

  /// No description provided for @dashboardLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Items'**
  String get dashboardLowStock;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Best Seller (This Month)'**
  String get dashboardBestSeller;

  /// No description provided for @dashboardBestSellerFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load best seller'**
  String get dashboardBestSellerFailed;

  /// No description provided for @dashboardBestSellerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded yet this month'**
  String get dashboardBestSellerEmpty;

  /// English keeps 'units' for every count, as before
  ///
  /// In en, this message translates to:
  /// **'{count} units sold this month'**
  String dashboardUnitsSold(int count);

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Date Range Insights'**
  String get dashboardDateRange;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Select Range'**
  String get dashboardSelectRange;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get dashboardClearRange;

  /// No description provided for @dashboardRangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load range data'**
  String get dashboardRangeFailed;

  /// No description provided for @dashboardSalesCount.
  ///
  /// In en, this message translates to:
  /// **'Sales Count'**
  String get dashboardSalesCount;

  /// No description provided for @dashboardRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get dashboardRefunds;

  /// No description provided for @dashboardRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get dashboardRevenue;

  /// No description provided for @dashboardExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get dashboardExpenses;

  /// No description provided for @dashboardNetCapital.
  ///
  /// In en, this message translates to:
  /// **'Net Capital'**
  String get dashboardNetCapital;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get profileTitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get profileName;

  /// No description provided for @profileNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Business name cannot be empty'**
  String get profileNameEmpty;

  /// No description provided for @profileNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Business name updated successfully'**
  String get profileNameSaved;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save Business Name'**
  String get profileSaveName;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get profileType;

  /// No description provided for @profileTypeSaved.
  ///
  /// In en, this message translates to:
  /// **'Business type updated successfully'**
  String get profileTypeSaved;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save Business Type'**
  String get profileSaveType;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate (LBP per USD)'**
  String get rateTitle;

  /// No description provided for @rateLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {when}'**
  String rateLastUpdated(String when);

  /// No description provided for @rateNeverUpdated.
  ///
  /// In en, this message translates to:
  /// **'Never updated'**
  String get rateNeverUpdated;

  /// No description provided for @rateJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get rateJustNow;

  /// No description provided for @rateMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String rateMinutesAgo(int count);

  /// No description provided for @rateHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String rateHoursAgo(int count);

  /// No description provided for @rateDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String rateDaysAgo(int count);

  /// No description provided for @rateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a rate'**
  String get rateRequired;

  /// No description provided for @rateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive number'**
  String get rateInvalid;

  /// No description provided for @rateSaved.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate updated to {rate} LBP/USD'**
  String rateSaved(String rate);

  /// Before the rate in the field; keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'LBP '**
  String get ratePrefix;

  /// After the rate in the field
  ///
  /// In en, this message translates to:
  /// **'= 1 USD'**
  String get rateSuffix;

  /// No description provided for @rateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 89500'**
  String get rateHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save Exchange Rate'**
  String get rateSave;

  /// No description provided for @roundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Change rounding (LBP)'**
  String get roundingTitle;

  /// No description provided for @roundingHelp.
  ///
  /// In en, this message translates to:
  /// **'LBP change is rounded down to this amount. The shop keeps the difference.'**
  String get roundingHelp;

  /// No rounding
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get roundingNone;

  /// No description provided for @roundingOff.
  ///
  /// In en, this message translates to:
  /// **'Change rounding turned off'**
  String get roundingOff;

  /// No description provided for @roundingSet.
  ///
  /// In en, this message translates to:
  /// **'Change rounding set to {step} LBP'**
  String roundingSet(String step);

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get tagsTitle;

  /// No description provided for @tagsLibrary.
  ///
  /// In en, this message translates to:
  /// **'Tag Library'**
  String get tagsLibrary;

  /// No description provided for @tagsNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tag name cannot be empty'**
  String get tagsNameEmpty;

  /// No description provided for @tagsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get tagsDeleteTitle;

  /// No description provided for @tagsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{tag}\"? It will be removed from all customers who have it.'**
  String tagsDeleteBody(String tag);

  /// No description provided for @tagsDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{tag}\" tag deleted'**
  String tagsDeleted(String tag);

  /// No description provided for @tagsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {error}'**
  String tagsDeleteFailed(String error);

  /// No description provided for @tagsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tags: {error}'**
  String tagsLoadFailed(String error);

  /// No description provided for @tagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet — add your first one'**
  String get tagsEmpty;

  /// No description provided for @tagsNewHint.
  ///
  /// In en, this message translates to:
  /// **'New tag name…'**
  String get tagsNewHint;

  /// Currency word on toggles and labels (not before an amount)
  ///
  /// In en, this message translates to:
  /// **'USD'**
  String get currencyUsd;

  /// Currency word on toggles and labels (not before an amount)
  ///
  /// In en, this message translates to:
  /// **'LBP'**
  String get currencyLbp;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get posTitle;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Sales history'**
  String get posSalesHistory;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get posSyncing;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get posSyncNow;

  /// No description provided for @posCantSellHere.
  ///
  /// In en, this message translates to:
  /// **'You can\'t sell from this location'**
  String get posCantSellHere;

  /// No description provided for @posAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{product} added to cart'**
  String posAddedToCart(String product);

  /// No description provided for @posOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Changes sync when you reconnect.'**
  String get posOffline;

  /// Location picker title
  ///
  /// In en, this message translates to:
  /// **'Sell from'**
  String get posSellFrom;

  /// No description provided for @posLocationChanged.
  ///
  /// In en, this message translates to:
  /// **'Location changed. Cart cleared.'**
  String get posLocationChanged;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Terminals — coming soon'**
  String get posTerminalsSoon;

  /// No description provided for @posTerminalActive.
  ///
  /// In en, this message translates to:
  /// **'Terminal #— Active'**
  String get posTerminalActive;

  /// No description provided for @posNoLocation.
  ///
  /// In en, this message translates to:
  /// **'You have no location assigned for sales. Ask the owner to give you POS access.'**
  String get posNoLocation;

  /// No description provided for @posCantSellFrom.
  ///
  /// In en, this message translates to:
  /// **'You can\'t sell from {location}. Switch to a location you can sell from.'**
  String posCantSellFrom(String location);

  /// Used when the location has no name
  ///
  /// In en, this message translates to:
  /// **'this location'**
  String get posThisLocation;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get posSwitch;

  /// No description provided for @posSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products or SKU...'**
  String get posSearchHint;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Barcode scan — coming soon'**
  String get posBarcodeSoon;

  /// Category chip
  ///
  /// In en, this message translates to:
  /// **'All Items'**
  String get posAllItems;

  /// No description provided for @posLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load products'**
  String get posLoadFailed;

  /// No description provided for @posNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No products match your filters'**
  String get posNoMatches;

  /// No description provided for @posNoProductsIn.
  ///
  /// In en, this message translates to:
  /// **'No products in {location}'**
  String posNoProductsIn(String location);

  /// No description provided for @posAddStockHint.
  ///
  /// In en, this message translates to:
  /// **'Add or transfer stock in the Inventory tab first'**
  String get posAddStockHint;

  /// No description provided for @posCartBar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cart • 1 item} other{Cart • {count} items}}'**
  String posCartBar(int count);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get posCheckout;

  /// No description provided for @posOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get posOutOfStock;

  /// No description provided for @posStockLow.
  ///
  /// In en, this message translates to:
  /// **'{count} left (Low)'**
  String posStockLow(int count);

  /// No description provided for @posInStock.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String posInStock(int count);

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get cartClear;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @cartEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap products on the POS screen to add them'**
  String get cartEmptyHint;

  /// No description provided for @cartTotalUsd.
  ///
  /// In en, this message translates to:
  /// **'Total (USD)'**
  String get cartTotalUsd;

  /// No description provided for @cartTotalLbp.
  ///
  /// In en, this message translates to:
  /// **'Total (LBP)'**
  String get cartTotalLbp;

  /// No description provided for @cartRate.
  ///
  /// In en, this message translates to:
  /// **'Rate: {rate} LBP/USD'**
  String cartRate(String rate);

  /// No description provided for @cartPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment:'**
  String get cartPayment;

  /// On the Checkout button
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get cartProcessing;

  /// No description provided for @cartCreditNeedsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please select a customer for credit sales'**
  String get cartCreditNeedsCustomer;

  /// No description provided for @cartPriceBelowCost.
  ///
  /// In en, this message translates to:
  /// **'Price below cost ({cost})'**
  String cartPriceBelowCost(String cost);

  /// No description provided for @cartEditPrice.
  ///
  /// In en, this message translates to:
  /// **'Edit Price — {product}'**
  String cartEditPrice(String product);

  /// No description provided for @cartOriginalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original price: {price}'**
  String cartOriginalPrice(String price);

  /// No description provided for @cartCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost price: {price}'**
  String cartCostPrice(String price);

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'New price (USD)'**
  String get cartNewPrice;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get cartReset;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cartApply;

  /// Payment type
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// Payment type
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentCard;

  /// Payment type: part card, part cash
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get paymentSplit;

  /// Receipt line: notes handed over
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get paymentReceived;

  /// Receipt line: change given back
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get paymentChange;

  /// No description provided for @checkoutSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split payment'**
  String get checkoutSplitTitle;

  /// No description provided for @checkoutCashTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash payment'**
  String get checkoutCashTitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Card amount'**
  String get checkoutCardAmount;

  /// No description provided for @checkoutCardAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the card amount'**
  String get checkoutCardAmountMissing;

  /// No description provided for @checkoutCardAmountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Must be less than the total'**
  String get checkoutCardAmountTooHigh;

  /// No description provided for @checkoutCashDue.
  ///
  /// In en, this message translates to:
  /// **'Cash due: {usd} · {lbp}'**
  String checkoutCashDue(String usd, String lbp);

  /// No description provided for @checkoutCustomerPaid.
  ///
  /// In en, this message translates to:
  /// **'Customer paid'**
  String get checkoutCustomerPaid;

  /// Before the amount in the LBP field; keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'LBP '**
  String get checkoutLbpPrefix;

  /// No description provided for @checkoutGiveChangeIn.
  ///
  /// In en, this message translates to:
  /// **'Give change in'**
  String get checkoutGiveChangeIn;

  /// Change in both currencies
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get checkoutMixed;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get checkoutDone;

  /// currency is currencyUsd or currencyLbp
  ///
  /// In en, this message translates to:
  /// **'Exact amount ({currency})'**
  String checkoutExact(String currency);

  /// No description provided for @checkoutNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get checkoutNoChange;

  /// No description provided for @checkoutChangeIs.
  ///
  /// In en, this message translates to:
  /// **'Change: {amount}'**
  String checkoutChangeIs(String amount);

  /// No description provided for @checkoutChange.
  ///
  /// In en, this message translates to:
  /// **'Change {amount}'**
  String checkoutChange(String amount);

  /// No description provided for @checkoutNoChangeKept.
  ///
  /// In en, this message translates to:
  /// **'No change ({amount} kept)'**
  String checkoutNoChangeKept(String amount);

  /// No description provided for @checkoutKeptFromRounding.
  ///
  /// In en, this message translates to:
  /// **'{amount} kept from rounding'**
  String checkoutKeptFromRounding(String amount);

  /// No description provided for @checkoutStillDue.
  ///
  /// In en, this message translates to:
  /// **'Still due {usd} · {lbp}'**
  String checkoutStillDue(String usd, String lbp);

  /// No description provided for @checkoutSplitSummary.
  ///
  /// In en, this message translates to:
  /// **'Card {card} · Cash {cash}'**
  String checkoutSplitSummary(String card, String cash);

  /// No description provided for @checkoutReceivedLine.
  ///
  /// In en, this message translates to:
  /// **'Received {amount}'**
  String checkoutReceivedLine(String amount);

  /// No description provided for @checkoutCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get checkoutCashReceived;

  /// Screen-reader hint on the payment row
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get checkoutEditPayment;

  /// No description provided for @customerPickerConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect with Customer (Optional)'**
  String get customerPickerConnect;

  /// Button: pick another customer
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get customerPickerChange;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Connect Customer'**
  String get customerPickerConnectButton;

  /// No description provided for @customerPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get customerPickerTitle;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get customerPickerAddNew;

  /// No description provided for @customerPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone...'**
  String get customerPickerSearchHint;

  /// No description provided for @customerPickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customers: {error}'**
  String customerPickerLoadFailed(String error);

  /// No description provided for @customerPickerNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get customerPickerNoneFound;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Create New Customer'**
  String get customerPickerCreate;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get customerPickerAddTitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get customerPickerName;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get customerPickerPhone;

  /// No description provided for @customerPickerInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get customerPickerInvalidPhone;

  /// Shown when a customer has the most tags allowed
  ///
  /// In en, this message translates to:
  /// **'Max {count}'**
  String customerPickerMaxTags(int count);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'+ Tag'**
  String get customerPickerAddTag;

  /// Short month name on dates
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get month1;

  /// No description provided for @month2.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get month2;

  /// No description provided for @month3.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get month3;

  /// No description provided for @month4.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get month4;

  /// No description provided for @month5.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month5;

  /// No description provided for @month6.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get month6;

  /// No description provided for @month7.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get month7;

  /// No description provided for @month8.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get month8;

  /// No description provided for @month9.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get month9;

  /// No description provided for @month10.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get month10;

  /// No description provided for @month11.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get month11;

  /// No description provided for @month12.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get month12;

  /// After a 12-hour time
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// After a 12-hour time
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// Payment type: paid later
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get paymentCredit;

  /// Payment type missing
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get paymentUnknown;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// Screen title after checkout
  ///
  /// In en, this message translates to:
  /// **'Sale Complete'**
  String get receiptTitleComplete;

  /// No description provided for @receiptSaleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale Completed!'**
  String get receiptSaleCompleted;

  /// When the business has no name
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get receiptBusinessFallback;

  /// Shop name in WhatsApp texts when it has none
  ///
  /// In en, this message translates to:
  /// **'Our Store'**
  String get receiptOurStore;

  /// No description provided for @receiptSaleHeader.
  ///
  /// In en, this message translates to:
  /// **'SALE RECEIPT'**
  String get receiptSaleHeader;

  /// No description provided for @receiptDateAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String receiptDateAt(String date, String time);

  /// Column header
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get receiptItem;

  /// Column header
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get receiptQty;

  /// Column header
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get receiptPrice;

  /// Column header
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receiptTotal;

  /// No description provided for @receiptRefundsHeader.
  ///
  /// In en, this message translates to:
  /// **'REFUNDS'**
  String get receiptRefundsHeader;

  /// No description provided for @receiptRefundLine.
  ///
  /// In en, this message translates to:
  /// **'Refund · {date} {time}'**
  String receiptRefundLine(String date, String time);

  /// No description provided for @receiptNetUsd.
  ///
  /// In en, this message translates to:
  /// **'Net total (USD)'**
  String get receiptNetUsd;

  /// No description provided for @receiptNetLbp.
  ///
  /// In en, this message translates to:
  /// **'Net total (LBP)'**
  String get receiptNetLbp;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get receiptNewSale;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get salesHistoryTitle;

  /// No description provided for @salesHistoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load sales history'**
  String get salesHistoryLoadFailed;

  /// No description provided for @salesHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get salesHistoryEmpty;

  /// No description provided for @salesHistoryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Completed sales will appear here'**
  String get salesHistoryEmptyHint;

  /// The sale amount before refunds, struck through
  ///
  /// In en, this message translates to:
  /// **'was {amount}'**
  String salesHistoryWas(String amount);

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get salesHistoryRefunded;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Part refunded'**
  String get salesHistoryPartRefunded;

  /// Screen title and button
  ///
  /// In en, this message translates to:
  /// **'Refund / Return'**
  String get refundTitle;

  /// No description provided for @refundOverrideTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow return after the period?'**
  String get refundOverrideTitle;

  /// No description provided for @refundOverrideBody.
  ///
  /// In en, this message translates to:
  /// **'This refund will be marked as an override.'**
  String get refundOverrideBody;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get refundAllow;

  /// No description provided for @refundSaleNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This sale isn\'t on this phone yet. Try again after it syncs.'**
  String get refundSaleNotOnPhone;

  /// No description provided for @refundAllRefunded.
  ///
  /// In en, this message translates to:
  /// **'Everything on this sale has been refunded.'**
  String get refundAllRefunded;

  /// No description provided for @refundCreditWarning.
  ///
  /// In en, this message translates to:
  /// **'This sale was on credit. Only give money back if the customer already paid.'**
  String get refundCreditWarning;

  /// No description provided for @refundOverrideOn.
  ///
  /// In en, this message translates to:
  /// **'Override on: items past their return period can be returned.'**
  String get refundOverrideOn;

  /// No description provided for @refundPastPeriod.
  ///
  /// In en, this message translates to:
  /// **'Some items are past their return period.'**
  String get refundPastPeriod;

  /// No description provided for @refundPastPeriodAskOwner.
  ///
  /// In en, this message translates to:
  /// **'Some items are past their return period. Ask the owner to override.'**
  String get refundPastPeriodAskOwner;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get refundOverride;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get refundItems;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get refundReasonOptional;

  /// No description provided for @refundMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get refundMoneyBack;

  /// No description provided for @refundNotReturnable.
  ///
  /// In en, this message translates to:
  /// **'Not returnable'**
  String get refundNotReturnable;

  /// No description provided for @refundReturnBy.
  ///
  /// In en, this message translates to:
  /// **'Return by {date}'**
  String refundReturnBy(String date);

  /// No description provided for @refundPeriodEnded.
  ///
  /// In en, this message translates to:
  /// **'Return period ended {date}'**
  String refundPeriodEnded(String date);

  /// No description provided for @refundSold.
  ///
  /// In en, this message translates to:
  /// **'{price} × {count} sold'**
  String refundSold(String price, int count);

  /// No description provided for @refundAlreadyReturned.
  ///
  /// In en, this message translates to:
  /// **'{count} already returned'**
  String refundAlreadyReturned(int count);

  /// No description provided for @refundAllReturned.
  ///
  /// In en, this message translates to:
  /// **'All returned'**
  String get refundAllReturned;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove one'**
  String get refundRemoveOne;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get refundAddOne;

  /// No description provided for @refundProductDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get refundProductDeleted;

  /// No description provided for @refundBackToStock.
  ///
  /// In en, this message translates to:
  /// **'Back to stock'**
  String get refundBackToStock;

  /// No description provided for @refundNotRestocked.
  ///
  /// In en, this message translates to:
  /// **'Not restocked'**
  String get refundNotRestocked;

  /// Field label and summary row
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get refundReason;

  /// No description provided for @refundRateAt.
  ///
  /// In en, this message translates to:
  /// **'at {rate} LBP/USD'**
  String refundRateAt(String rate);

  /// Whish is a payment app; keep its name
  ///
  /// In en, this message translates to:
  /// **'Send {amount} by Whish. The app only records it.'**
  String refundWhishInfo(String amount);

  /// No description provided for @refundGive.
  ///
  /// In en, this message translates to:
  /// **'Give {amount}'**
  String refundGive(String amount);

  /// No description provided for @refundGiveAtRate.
  ///
  /// In en, this message translates to:
  /// **'Give {amount} ({rate})'**
  String refundGiveAtRate(String amount, String rate);

  /// No description provided for @refundPlusAtRate.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} ({rate})'**
  String refundPlusAtRate(String amount, String rate);

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'USD part'**
  String get refundUsdPart;

  /// No description provided for @refundMixedMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get refundMixedMissing;

  /// No description provided for @refundMixedTooHigh.
  ///
  /// In en, this message translates to:
  /// **'More than the refund total'**
  String get refundMixedTooHigh;

  /// No description provided for @refundTotal.
  ///
  /// In en, this message translates to:
  /// **'Refund total'**
  String get refundTotal;

  /// Button and sheet title
  ///
  /// In en, this message translates to:
  /// **'Review refund'**
  String get refundReview;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Confirm refund'**
  String get refundConfirm;

  /// No description provided for @refundPeriodOverridden.
  ///
  /// In en, this message translates to:
  /// **'Return period overridden'**
  String get refundPeriodOverridden;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Refund Recorded'**
  String get refundRecordedTitle;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Refund Receipt'**
  String get refundReceiptTitle;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get refundClose;

  /// No description provided for @refundNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This refund is not on this phone.'**
  String get refundNotOnPhone;

  /// No description provided for @refundRecorded.
  ///
  /// In en, this message translates to:
  /// **'Refund recorded'**
  String get refundRecorded;

  /// No description provided for @refundReceiptHeader.
  ///
  /// In en, this message translates to:
  /// **'REFUND RECEIPT'**
  String get refundReceiptHeader;

  /// No description provided for @refundForSaleOf.
  ///
  /// In en, this message translates to:
  /// **'For sale of {date}'**
  String refundForSaleOf(String date);

  /// No description provided for @refundUsd.
  ///
  /// In en, this message translates to:
  /// **'Refund (USD)'**
  String get refundUsd;

  /// No description provided for @refundLbp.
  ///
  /// In en, this message translates to:
  /// **'Refund (LBP)'**
  String get refundLbp;

  /// No description provided for @refundReasonIs.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String refundReasonIs(String reason);

  /// No description provided for @refundMoneyCash.
  ///
  /// In en, this message translates to:
  /// **'Cash: {amount}'**
  String refundMoneyCash(String amount);

  /// Whish is a payment app; keep its name
  ///
  /// In en, this message translates to:
  /// **'Whish: {amount}'**
  String refundMoneyWhish(String amount);

  /// Refund reason chip
  ///
  /// In en, this message translates to:
  /// **'Changed mind'**
  String get refundReasonChangedMind;

  /// Refund reason chip
  ///
  /// In en, this message translates to:
  /// **'Damaged / faulty'**
  String get refundReasonDamaged;

  /// Refund reason chip
  ///
  /// In en, this message translates to:
  /// **'Wrong item'**
  String get refundReasonWrongItem;

  /// Refund reason chip
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get refundReasonExpired;

  /// Refund reason chip; asks for text
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get refundReasonOther;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get whatsappShare;

  /// No description provided for @whatsappOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening WhatsApp…'**
  String get whatsappOpening;

  /// No description provided for @whatsappOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp — is it installed?'**
  String get whatsappOpenFailed;

  /// WhatsApp message; *text* is bold
  ///
  /// In en, this message translates to:
  /// **'🧾 *Receipt from {business}*'**
  String whatsappReceiptFrom(String business);

  /// No description provided for @whatsappTotal.
  ///
  /// In en, this message translates to:
  /// **'💵 *Total: {usd}*  ({lbp})'**
  String whatsappTotal(String usd, String lbp);

  /// No description provided for @whatsappPayment.
  ///
  /// In en, this message translates to:
  /// **'💳 Payment: {type}'**
  String whatsappPayment(String type);

  /// No description provided for @whatsappThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your purchase! 🙏'**
  String get whatsappThanks;

  /// No description provided for @whatsappRefundFrom.
  ///
  /// In en, this message translates to:
  /// **'↩️ *Refund from {business}*'**
  String whatsappRefundFrom(String business);

  /// No description provided for @whatsappForPurchase.
  ///
  /// In en, this message translates to:
  /// **'For your purchase on {date}'**
  String whatsappForPurchase(String date);

  /// No description provided for @whatsappRefunded.
  ///
  /// In en, this message translates to:
  /// **'💵 *Refunded: {usd}*'**
  String whatsappRefunded(String usd);

  /// No description provided for @whatsappMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'💳 Money back: {money}'**
  String whatsappMoneyBack(String money);

  /// No description provided for @whatsappReason.
  ///
  /// In en, this message translates to:
  /// **'📝 Reason: {reason}'**
  String whatsappReason(String reason);

  /// No description provided for @whatsappSeeYou.
  ///
  /// In en, this message translates to:
  /// **'We hope to see you again! 🙏'**
  String get whatsappSeeYou;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTitle;

  /// Number of active locations
  ///
  /// In en, this message translates to:
  /// **'{count} Active'**
  String inventoryActiveCount(int count);

  /// Before the current location's name; keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'Warehouse: '**
  String get inventoryWarehouseLabel;

  /// Pill
  ///
  /// In en, this message translates to:
  /// **'All Locations'**
  String get inventoryAllLocations;

  /// Pill that adds a location
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get inventoryAddPill;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get inventoryComingSoon;

  /// No description provided for @inventoryTotalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items:'**
  String get inventoryTotalItems;

  /// No description provided for @inventoryLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock:'**
  String get inventoryLowStock;

  /// No description provided for @inventoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load products'**
  String get inventoryLoadFailed;

  /// No description provided for @inventoryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match \"{query}\"'**
  String inventoryNoMatch(String query);

  /// No description provided for @inventoryNoProductsIn.
  ///
  /// In en, this message translates to:
  /// **'No products in {location}'**
  String inventoryNoProductsIn(String location);

  /// No description provided for @inventoryEmptyHintEditor.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a product, or transfer stock in from another location'**
  String get inventoryEmptyHintEditor;

  /// No description provided for @inventoryEmptyHintViewer.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here yet'**
  String get inventoryEmptyHintViewer;

  /// No description provided for @inventorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products in {location}...'**
  String inventorySearchHint(String location);

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get inventoryCancelSelection;

  /// No description provided for @inventorySelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String inventorySelected(int count);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get inventoryTransfer;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Restock'**
  String get inventoryRestock;

  /// No description provided for @inventoryOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get inventoryOutOfStock;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get inventoryOutOfStockBadge;

  /// No description provided for @inventoryThresholdReached.
  ///
  /// In en, this message translates to:
  /// **'Threshold reached (≤ {threshold})'**
  String inventoryThresholdReached(int threshold);

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Low ({count})'**
  String inventoryLowBadge(int count);

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'High ({count})'**
  String inventoryHighBadge(int count);

  /// Under a quantity
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get inventoryInStock;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get inventoryAdjustStock;

  /// Screen title and button
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get productAddTitle;

  /// Screen title when editing
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productTitle;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Move to another location'**
  String get productMoveLocation;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get productDeleteTooltip;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Product Name *'**
  String get productName;

  /// Field label; a product code, keep as is
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get productSku;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productCategory;

  /// No description provided for @productCreateCategory.
  ///
  /// In en, this message translates to:
  /// **'+ Create new category'**
  String get productCreateCategory;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'New category name'**
  String get productNewCategory;

  /// No description provided for @productNewCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Snacks, Beverages'**
  String get productNewCategoryHint;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'PRICING (USD)'**
  String get productPricingHeader;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Cost Price *'**
  String get productCostPrice;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Sell Price *'**
  String get productSellPrice;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'STOCK'**
  String get productStockHeader;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Quantity *'**
  String get productQuantity;

  /// No description provided for @productQuantityHelper.
  ///
  /// In en, this message translates to:
  /// **'Use Adjust stock (top bar) to change'**
  String get productQuantityHelper;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Low Stock Threshold'**
  String get productLowStockThreshold;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'RETURNS'**
  String get productReturnsHeader;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Return period (days)'**
  String get productReturnDays;

  /// No description provided for @productReturnDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for 14 days. 0 = can\'t be returned.'**
  String get productReturnDaysHelper;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get productUpdate;

  /// No description provided for @productRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get productRequired;

  /// No description provided for @productInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative number'**
  String get productInvalidNumber;

  /// No description provided for @productInvalidWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative whole number'**
  String get productInvalidWholeNumber;

  /// No description provided for @productInvalidReturnDays.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 3650 days'**
  String get productInvalidReturnDays;

  /// No description provided for @productNoBusiness.
  ///
  /// In en, this message translates to:
  /// **'No business found. Please re-login.'**
  String get productNoBusiness;

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get productUpdated;

  /// No description provided for @productAdded.
  ///
  /// In en, this message translates to:
  /// **'Product added'**
  String get productAdded;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get productDeleteTitle;

  /// No description provided for @productDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete this product? This can\'t be undone.'**
  String get productDeleteBody;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @stockAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock'**
  String get stockAdjustTitle;

  /// No description provided for @stockAdjustCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get stockAdjustCurrent;

  /// No description provided for @stockAdjustNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get stockAdjustNew;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'No Change'**
  String get stockAdjustNoChange;

  /// delta is signed, e.g. +3
  ///
  /// In en, this message translates to:
  /// **'Confirm ({delta})'**
  String stockAdjustConfirm(String delta);

  /// No description provided for @stockAdjustBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Stock cannot go below zero'**
  String get stockAdjustBelowZero;

  /// No description provided for @stockAdjustUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stock updated: {from} → {to}'**
  String stockAdjustUpdated(int from, int to);

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Switch location?'**
  String get locationSwitchTitle;

  /// No description provided for @locationSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Your cart has items from the current location. Switching will clear the cart.'**
  String get locationSwitchBody;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Switch & clear'**
  String get locationSwitchConfirm;

  /// Sheet title
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get locationSwitchSelect;

  /// No description provided for @locationSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch stock view or allocate items'**
  String get locationSwitchSubtitle;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Transfer Stock Between Locations'**
  String get locationSwitchTransfer;

  /// No description provided for @locationSwitchNone.
  ///
  /// In en, this message translates to:
  /// **'No locations available yet'**
  String get locationSwitchNone;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get locationSwitchManage;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add New Warehouse / Branch'**
  String get locationSwitchAdd;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'PRIMARY'**
  String get locationSwitchPrimary;

  /// No description provided for @locationSwitchLowStock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Item Low Stock} other{{count} Items Low Stock}}'**
  String locationSwitchLowStock(int count);

  /// No description provided for @locationSwitchNoStock.
  ///
  /// In en, this message translates to:
  /// **'No stock yet'**
  String get locationSwitchNoStock;

  /// No description provided for @locationSwitchHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy Stock Level'**
  String get locationSwitchHealthy;

  /// No description provided for @locationSwitchProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Product} other{{count} Products}}'**
  String locationSwitchProducts(int count);

  /// No description provided for @locationSwitchUnits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Unit} other{{count} Units}}'**
  String locationSwitchUnits(int count);

  /// No description provided for @locationFormFacilitySoon.
  ///
  /// In en, this message translates to:
  /// **'Facility type — coming soon'**
  String get locationFormFacilitySoon;

  /// No description provided for @locationFormMapSoon.
  ///
  /// In en, this message translates to:
  /// **'Map pin — coming soon'**
  String get locationFormMapSoon;

  /// No description provided for @locationFormAddressSoon.
  ///
  /// In en, this message translates to:
  /// **'Address & contact — coming soon'**
  String get locationFormAddressSoon;

  /// No description provided for @locationFormStaffAccess.
  ///
  /// In en, this message translates to:
  /// **'Staff Access'**
  String get locationFormStaffAccess;

  /// Placeholder badge for a stock threshold
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}}'**
  String locationFormUnitsBadge(int count);

  /// No description provided for @locationAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Warehouse / Branch'**
  String get locationAddTitle;

  /// No description provided for @locationAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'LOCATION SETUP'**
  String get locationAddSubtitle;

  /// No description provided for @locationAddAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can add locations.'**
  String get locationAddAdminOnly;

  /// No description provided for @locationAddGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Information'**
  String get locationAddGeneral;

  /// No description provided for @locationAddRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get locationAddRequired;

  /// No description provided for @locationAddName.
  ///
  /// In en, this message translates to:
  /// **'Location / Branch Name'**
  String get locationAddName;

  /// No description provided for @locationAddNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., North Apiary Hub, Mall Branch POS'**
  String get locationAddNameHint;

  /// No description provided for @locationAddSystemId.
  ///
  /// In en, this message translates to:
  /// **'Auto-generated System ID'**
  String get locationAddSystemId;

  /// No description provided for @locationAddFacilityType.
  ///
  /// In en, this message translates to:
  /// **'Facility Type'**
  String get locationAddFacilityType;

  /// No description provided for @locationAddTypeHub.
  ///
  /// In en, this message translates to:
  /// **'Central Hub'**
  String get locationAddTypeHub;

  /// No description provided for @locationAddTypeHubSub.
  ///
  /// In en, this message translates to:
  /// **'Main Warehouse'**
  String get locationAddTypeHubSub;

  /// No description provided for @locationAddTypeKiosk.
  ///
  /// In en, this message translates to:
  /// **'Retail Kiosk'**
  String get locationAddTypeKiosk;

  /// No description provided for @locationAddTypeKioskSub.
  ///
  /// In en, this message translates to:
  /// **'Storefront / Mall'**
  String get locationAddTypeKioskSub;

  /// No description provided for @locationAddTypeFarm.
  ///
  /// In en, this message translates to:
  /// **'Apiary Farm'**
  String get locationAddTypeFarm;

  /// No description provided for @locationAddTypeFarmSub.
  ///
  /// In en, this message translates to:
  /// **'Harvest & Bulk'**
  String get locationAddTypeFarmSub;

  /// No description provided for @locationAddTypeFulfillment.
  ///
  /// In en, this message translates to:
  /// **'Fulfillment'**
  String get locationAddTypeFulfillment;

  /// No description provided for @locationAddTypeFulfillmentSub.
  ///
  /// In en, this message translates to:
  /// **'E-Commerce hub'**
  String get locationAddTypeFulfillmentSub;

  /// No description provided for @locationAddAddressSection.
  ///
  /// In en, this message translates to:
  /// **'Address & Branch Lead'**
  String get locationAddAddressSection;

  /// No description provided for @locationAddPinOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pin on Map'**
  String get locationAddPinOnMap;

  /// No description provided for @locationAddStreet.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get locationAddStreet;

  /// No description provided for @locationAddStreetHint.
  ///
  /// In en, this message translates to:
  /// **'Building No, Street name, District'**
  String get locationAddStreetHint;

  /// No description provided for @locationAddCity.
  ///
  /// In en, this message translates to:
  /// **'City / Municipality'**
  String get locationAddCity;

  /// No description provided for @locationAddCityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Beirut'**
  String get locationAddCityHint;

  /// No description provided for @locationAddPostal.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get locationAddPostal;

  /// No description provided for @locationAddPostalHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 11564'**
  String get locationAddPostalHint;

  /// No description provided for @locationAddManager.
  ///
  /// In en, this message translates to:
  /// **'Responsible Manager / Contact'**
  String get locationAddManager;

  /// No description provided for @locationAddManagerHint.
  ///
  /// In en, this message translates to:
  /// **'Manager\'s full name'**
  String get locationAddManagerHint;

  /// No description provided for @locationAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get locationAddPhone;

  /// No description provided for @locationAddSettings.
  ///
  /// In en, this message translates to:
  /// **'Inventory & POS Settings'**
  String get locationAddSettings;

  /// No description provided for @locationAddPos.
  ///
  /// In en, this message translates to:
  /// **'Enable Point of Sale (POS)'**
  String get locationAddPos;

  /// No description provided for @locationAddPosSub.
  ///
  /// In en, this message translates to:
  /// **'Allow direct sales and checkout from this branch'**
  String get locationAddPosSub;

  /// No description provided for @locationAddThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert Threshold'**
  String get locationAddThreshold;

  /// No description provided for @locationAddThresholdSub.
  ///
  /// In en, this message translates to:
  /// **'Trigger warning tags when stock dips below'**
  String get locationAddThresholdSub;

  /// No description provided for @locationAddPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set as Primary Warehouse'**
  String get locationAddPrimary;

  /// No description provided for @locationAddPrimarySub.
  ///
  /// In en, this message translates to:
  /// **'New purchases default to this hub unless chosen otherwise'**
  String get locationAddPrimarySub;

  /// No description provided for @locationAddNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step: Product Allocation'**
  String get locationAddNextStep;

  /// No description provided for @locationAddNextStepBody.
  ///
  /// In en, this message translates to:
  /// **'Once saved, you can immediately transfer products from {location}.'**
  String locationAddNextStepBody(String location);

  /// Used in locationAddNextStepBody when no location is selected
  ///
  /// In en, this message translates to:
  /// **'another location'**
  String get locationAddAnotherLocation;

  /// No description provided for @locationAddSave.
  ///
  /// In en, this message translates to:
  /// **'Save & Add Location'**
  String get locationAddSave;

  /// No description provided for @locationAddDiscardBack.
  ///
  /// In en, this message translates to:
  /// **'Discard & Go Back'**
  String get locationAddDiscardBack;

  /// No description provided for @locationAddAccessFailed.
  ///
  /// In en, this message translates to:
  /// **'Location created, but {count} staff access setting(s) could not be saved. Set them from Manage Locations.'**
  String locationAddAccessFailed(int count);

  /// No description provided for @locationAddCreated.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" created'**
  String locationAddCreated(String name);

  /// No description provided for @locationAddCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'It is empty for now. You can switch to it, or move stock in from another location.'**
  String get locationAddCreatedBody;

  /// No description provided for @locationAddDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get locationAddDone;

  /// No description provided for @locationAddTransferIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer stock in'**
  String get locationAddTransferIn;

  /// No description provided for @locationAddSwitchTo.
  ///
  /// In en, this message translates to:
  /// **'Switch to it'**
  String get locationAddSwitchTo;

  /// No description provided for @locationAddDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this location?'**
  String get locationAddDiscardTitle;

  /// No description provided for @locationAddDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get locationAddDiscardBody;

  /// No description provided for @locationAddKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get locationAddKeepEditing;

  /// No description provided for @locationAddDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get locationAddDiscard;

  /// No description provided for @locationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get locationNameRequired;

  /// No description provided for @locationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the name under 40 characters'**
  String get locationNameTooLong;

  /// No description provided for @locationNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A location with this name already exists'**
  String get locationNameDuplicate;

  /// No description provided for @locationArchivePrimary.
  ///
  /// In en, this message translates to:
  /// **'The primary location can\'t be archived.'**
  String get locationArchivePrimary;

  /// No description provided for @locationArchiveLast.
  ///
  /// In en, this message translates to:
  /// **'You can\'t archive your last active location.'**
  String get locationArchiveLast;

  /// No description provided for @locationArchiveAllocated.
  ///
  /// In en, this message translates to:
  /// **'Cannot archive while {count} units are allocated. Transfer the remaining stock out first.'**
  String locationArchiveAllocated(int count);

  /// No description provided for @locationEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Location'**
  String get locationEditTitle;

  /// No description provided for @locationEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WAREHOUSE SETTINGS'**
  String get locationEditSubtitle;

  /// No description provided for @locationEditGone.
  ///
  /// In en, this message translates to:
  /// **'This location is no longer available.'**
  String get locationEditGone;

  /// No description provided for @locationEditRenamed.
  ///
  /// In en, this message translates to:
  /// **'Location renamed'**
  String get locationEditRenamed;

  /// No description provided for @locationEditArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive \"{name}\"?'**
  String locationEditArchiveTitle(String name);

  /// No description provided for @locationEditArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the POS, the switcher and transfers. Past sales and history are kept, and you can restore it later from Manage.'**
  String get locationEditArchiveBody;

  /// No description provided for @locationEditArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get locationEditArchive;

  /// No description provided for @locationEditArchived.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" archived'**
  String locationEditArchived(String name);

  /// No description provided for @locationEditTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Total Unit} other{{count} Total Units}}'**
  String locationEditTotalUnits(int count);

  /// No description provided for @locationEditNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get locationEditNeedsAttention;

  /// No description provided for @locationEditAlerts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Alert} other{{count} Alerts}}'**
  String locationEditAlerts(int count);

  /// No description provided for @locationEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Location Profile'**
  String get locationEditProfile;

  /// No description provided for @locationEditQuickRename.
  ///
  /// In en, this message translates to:
  /// **'Quick Rename'**
  String get locationEditQuickRename;

  /// No description provided for @locationEditNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Warehouse / Location Name'**
  String get locationEditNameLabel;

  /// No description provided for @locationEditNameHint.
  ///
  /// In en, this message translates to:
  /// **'Location name'**
  String get locationEditNameHint;

  /// No description provided for @locationEditType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get locationEditType;

  /// No description provided for @locationEditCode.
  ///
  /// In en, this message translates to:
  /// **'Identifier Code'**
  String get locationEditCode;

  /// No description provided for @locationEditAddress.
  ///
  /// In en, this message translates to:
  /// **'Address & Operations'**
  String get locationEditAddress;

  /// No description provided for @locationEditStorage.
  ///
  /// In en, this message translates to:
  /// **'Physical Storage Details'**
  String get locationEditStorage;

  /// No description provided for @locationEditStorageHint.
  ///
  /// In en, this message translates to:
  /// **'Address, aisle, sector...'**
  String get locationEditStorageHint;

  /// No description provided for @locationEditOpsManager.
  ///
  /// In en, this message translates to:
  /// **'Operations Manager'**
  String get locationEditOpsManager;

  /// No description provided for @locationEditOpsManagerHint.
  ///
  /// In en, this message translates to:
  /// **'Manager name and phone'**
  String get locationEditOpsManagerHint;

  /// No description provided for @locationEditRules.
  ///
  /// In en, this message translates to:
  /// **'Inventory Rules & Alerts'**
  String get locationEditRules;

  /// No description provided for @locationEditDefaultAlert.
  ///
  /// In en, this message translates to:
  /// **'Default Low Stock Alert'**
  String get locationEditDefaultAlert;

  /// No description provided for @locationEditDefaultAlertSub.
  ///
  /// In en, this message translates to:
  /// **'Triggers reorder badge on products'**
  String get locationEditDefaultAlertSub;

  /// No description provided for @locationEditPosTerminal.
  ///
  /// In en, this message translates to:
  /// **'Active POS Cashier Terminal'**
  String get locationEditPosTerminal;

  /// No description provided for @locationEditPosTerminalSub.
  ///
  /// In en, this message translates to:
  /// **'Enable direct checkouts at this facility'**
  String get locationEditPosTerminalSub;

  /// No description provided for @locationEditRestock.
  ///
  /// In en, this message translates to:
  /// **'Restock Notifications'**
  String get locationEditRestock;

  /// No description provided for @locationEditRestockSub.
  ///
  /// In en, this message translates to:
  /// **'Send push alerts when items fall under threshold'**
  String get locationEditRestockSub;

  /// No description provided for @locationEditGovernance.
  ///
  /// In en, this message translates to:
  /// **'Location Governance'**
  String get locationEditGovernance;

  /// No description provided for @locationEditArchiveHeader.
  ///
  /// In en, this message translates to:
  /// **'Deactivate or Archive Location'**
  String get locationEditArchiveHeader;

  /// No description provided for @locationEditArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Archiving hides this location from the POS and transfers. History is kept and you can restore it from Manage.'**
  String get locationEditArchiveHint;

  /// No description provided for @locationEditTransferFirst.
  ///
  /// In en, this message translates to:
  /// **'Transfer Stock First'**
  String get locationEditTransferFirst;

  /// No description provided for @locationEditArchiveButton.
  ///
  /// In en, this message translates to:
  /// **'Archive Location'**
  String get locationEditArchiveButton;

  /// No description provided for @locationEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get locationEditSave;

  /// No description provided for @locationEditTransferOut.
  ///
  /// In en, this message translates to:
  /// **'Transfer Stock Out of {name}'**
  String locationEditTransferOut(String name);

  /// No description provided for @locationManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Locations'**
  String get locationManageTitle;

  /// No description provided for @locationManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WAREHOUSES & BRANCHES'**
  String get locationManageSubtitle;

  /// No description provided for @locationManageAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can manage locations.'**
  String get locationManageAdminOnly;

  /// No description provided for @locationManageArchived.
  ///
  /// In en, this message translates to:
  /// **'ARCHIVED'**
  String get locationManageArchived;

  /// No description provided for @locationManageRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get locationManageRestore;

  /// No description provided for @locationManageRestored.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" restored'**
  String locationManageRestored(String name);

  /// No description provided for @inventoryAccessNeedsPos.
  ///
  /// In en, this message translates to:
  /// **'Selling also needs the \'Use POS\' permission'**
  String get inventoryAccessNeedsPos;

  /// No description provided for @inventoryAccessNeedsEdit.
  ///
  /// In en, this message translates to:
  /// **'Editing also needs the \'Edit Inventory\' permission'**
  String get inventoryAccessNeedsEdit;

  /// No description provided for @inventoryAccessNeedsView.
  ///
  /// In en, this message translates to:
  /// **'Viewing needs \'View Inventory\', \'Use POS\' or \'View Dashboard\''**
  String get inventoryAccessNeedsView;

  /// No description provided for @inventoryAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Owners and admins always have full access. Sell = use the POS, View = see stock and sales, Edit = change stock and prices and move stock. {extra}'**
  String inventoryAccessNote(String extra);

  /// No description provided for @inventoryAccessSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get inventoryAccessSell;

  /// No description provided for @inventoryAccessView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get inventoryAccessView;

  /// No description provided for @inventoryAccessEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get inventoryAccessEdit;

  /// No description provided for @inventoryAccessOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to load your staff list.'**
  String get inventoryAccessOffline;

  /// No description provided for @inventoryAccessNoStaff.
  ///
  /// In en, this message translates to:
  /// **'No active staff yet. Invite people from Manage Staff, then choose their access here.'**
  String get inventoryAccessNoStaff;

  /// No description provided for @inventoryAccessStaffMember.
  ///
  /// In en, this message translates to:
  /// **'Staff member'**
  String get inventoryAccessStaffMember;

  /// No description provided for @inventoryAccessSavesInstantly.
  ///
  /// In en, this message translates to:
  /// **'Changes save instantly.'**
  String get inventoryAccessSavesInstantly;

  /// No description provided for @inventoryAccessDraft.
  ///
  /// In en, this message translates to:
  /// **'Applied when you save. Leave everyone off to keep the location private to owners and admins.'**
  String get inventoryAccessDraft;

  /// No description provided for @inventoryAccessNoLocations.
  ///
  /// In en, this message translates to:
  /// **'No locations yet.'**
  String get inventoryAccessNoLocations;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Stock'**
  String get transferTitle;

  /// Placeholder: batch numbers are not built yet
  ///
  /// In en, this message translates to:
  /// **'Batch #—'**
  String get transferBatch;

  /// No description provided for @transferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move inventory between active locations'**
  String get transferSubtitle;

  /// No description provided for @transferNotEnough.
  ///
  /// In en, this message translates to:
  /// **'You need at least two locations you are allowed to edit before you can move stock.'**
  String get transferNotEnough;

  /// No description provided for @transferNoMoreProducts.
  ///
  /// In en, this message translates to:
  /// **'No more products with stock in this location'**
  String get transferNoMoreProducts;

  /// No description provided for @transferUnitsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} units available'**
  String transferUnitsAvailable(int count);

  /// No description provided for @transferDone.
  ///
  /// In en, this message translates to:
  /// **'Transferred {count} units'**
  String transferDone(int count);

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'SOURCE LOCATION (FROM)'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'DESTINATION (TO)'**
  String get transferTo;

  /// No description provided for @transferLowBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Low Stock Alert (1 item)} other{Low Stock Alert ({count} items)}}'**
  String transferLowBadge(int count);

  /// No description provided for @transferUnitsInStock.
  ///
  /// In en, this message translates to:
  /// **'{count} Units In Stock'**
  String transferUnitsInStock(int count);

  /// No description provided for @transferSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get transferSelectLocation;

  /// No description provided for @transferPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get transferPrimary;

  /// No description provided for @transferProducts.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String transferProducts(int count);

  /// No description provided for @transferUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String transferUnits(int count);

  /// No description provided for @transferUnitsLow.
  ///
  /// In en, this message translates to:
  /// **'{count} units (Low)'**
  String transferUnitsLow(int count);

  /// No description provided for @transferSelectProduct.
  ///
  /// In en, this message translates to:
  /// **'SELECT PRODUCT TO MOVE'**
  String get transferSelectProduct;

  /// No description provided for @transferAddMore.
  ///
  /// In en, this message translates to:
  /// **'+ Add Multiple Items'**
  String get transferAddMore;

  /// No description provided for @transferTapToChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a product'**
  String get transferTapToChoose;

  /// No description provided for @transferPerUnit.
  ///
  /// In en, this message translates to:
  /// **'{price} / unit'**
  String transferPerUnit(String price);

  /// No description provided for @transferAt.
  ///
  /// In en, this message translates to:
  /// **'At {location}: '**
  String transferAt(String location);

  /// No description provided for @transferChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get transferChange;

  /// No description provided for @transferRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get transferRemove;

  /// No description provided for @transferQuantity.
  ///
  /// In en, this message translates to:
  /// **'Transfer Quantity'**
  String get transferQuantity;

  /// No description provided for @transferPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets:'**
  String get transferPresets;

  /// No description provided for @transferMax.
  ///
  /// In en, this message translates to:
  /// **'Max ({count})'**
  String transferMax(int count);

  /// No description provided for @transferProjected.
  ///
  /// In en, this message translates to:
  /// **'Projected Stock After Transfer'**
  String get transferProjected;

  /// No description provided for @transferResolved.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Resolved'**
  String get transferResolved;

  /// No description provided for @transferStillHealthy.
  ///
  /// In en, this message translates to:
  /// **'Still Healthy'**
  String get transferStillHealthy;

  /// No description provided for @transferOptimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal (Healthy)'**
  String get transferOptimal;

  /// No description provided for @transferItemsLow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item low} other{{count} items low}}'**
  String transferItemsLow(int count);

  /// No description provided for @transferReason.
  ///
  /// In en, this message translates to:
  /// **'TRANSFER REASON & DISPATCH'**
  String get transferReason;

  /// No description provided for @transferInstant.
  ///
  /// In en, this message translates to:
  /// **'Instant Transfer'**
  String get transferInstant;

  /// No description provided for @transferInstantSub.
  ///
  /// In en, this message translates to:
  /// **'Immediate stock update'**
  String get transferInstantSub;

  /// No description provided for @transferInTransit.
  ///
  /// In en, this message translates to:
  /// **'In-Transit Dispatch'**
  String get transferInTransit;

  /// No description provided for @transferInTransitSub.
  ///
  /// In en, this message translates to:
  /// **'Requires arrival check'**
  String get transferInTransitSub;

  /// No description provided for @transferNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add transfer note (e.g., Driver: Ahmad, Van #2)...'**
  String get transferNoteHint;

  /// No description provided for @transferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transfer'**
  String get transferConfirm;

  /// No description provided for @transferConfirmUnits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Confirm Transfer (1 Unit)} other{Confirm Transfer ({count} Units)}}'**
  String transferConfirmUnits(int count);

  /// No description provided for @transferCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel & Return to Inventory'**
  String get transferCancel;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get commonSearch;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get periodAllTime;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get periodThisWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get periodLastMonth;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get periodCustom;

  /// No description provided for @customersTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get customersTabOverview;

  /// No description provided for @customersTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 total customer} other{{count} total customers}}'**
  String customersTotal(int count);

  /// No description provided for @customersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customers'**
  String get customersLoadFailed;

  /// No description provided for @customersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No customers match \"{query}\"'**
  String customersNoMatch(String query);

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersEmpty;

  /// No description provided for @customersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first customer'**
  String get customersEmptyHint;

  /// Orders this month, on a customer row
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order} other{{count} orders}}'**
  String customersOrders(int count);

  /// No description provided for @crmLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load overview data'**
  String get crmLoadFailed;

  /// No description provided for @crmRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue Over Time'**
  String get crmRevenue;

  /// No description provided for @crmNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get crmNoSales;

  /// No description provided for @crmTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top-Selling Products'**
  String get crmTopProducts;

  /// No description provided for @crmNoProductsSold.
  ///
  /// In en, this message translates to:
  /// **'No products sold in this period'**
  String get crmNoProductsSold;

  /// No description provided for @crmAverageOrder.
  ///
  /// In en, this message translates to:
  /// **'Average Order Value'**
  String get crmAverageOrder;

  /// No description provided for @crmOrdersPerPeriod.
  ///
  /// In en, this message translates to:
  /// **'Orders Per Period'**
  String get crmOrdersPerPeriod;

  /// No description provided for @crmNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders in this period'**
  String get crmNoOrders;

  /// English has no singular form here on purpose (unchanged wording)
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String crmOrders(int count);

  /// No description provided for @crmNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New Customers'**
  String get crmNewCustomers;

  /// No description provided for @crmNoNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'No new customers in this period'**
  String get crmNoNewCustomers;

  /// No description provided for @crmCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer} other{{count} customers}}'**
  String crmCustomers(int count);

  /// No description provided for @customerDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerDetailTitle;

  /// No description provided for @customerDetailEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get customerDetailEditProfile;

  /// No description provided for @customerDetailAllTimeOrders.
  ///
  /// In en, this message translates to:
  /// **'All-Time Orders'**
  String get customerDetailAllTimeOrders;

  /// No description provided for @customerDetailTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String customerDetailTotal(int count);

  /// No description provided for @customerDetailFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite Product'**
  String get customerDetailFavorite;

  /// No description provided for @customerDetailFavoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load favorite product'**
  String get customerDetailFavoriteFailed;

  /// No description provided for @customerDetailNoOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders recorded yet'**
  String get customerDetailNoOrdersYet;

  /// No description provided for @customerDetailUnitsBought.
  ///
  /// In en, this message translates to:
  /// **'{count} units bought in total'**
  String customerDetailUnitsBought(int count);

  /// No description provided for @customerDetailHistory.
  ///
  /// In en, this message translates to:
  /// **'ORDER HISTORY'**
  String get customerDetailHistory;

  /// No description provided for @customerDetailHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load order history: {error}'**
  String customerDetailHistoryFailed(String error);

  /// No description provided for @customerDetailNoPastOrders.
  ///
  /// In en, this message translates to:
  /// **'No past orders found'**
  String get customerDetailNoPastOrders;

  /// No description provided for @customerDetailNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No valid phone number on file'**
  String get customerDetailNoPhone;

  /// No description provided for @customerDetailTags.
  ///
  /// In en, this message translates to:
  /// **'TAGS'**
  String get customerDetailTags;

  /// No description provided for @customerDetailRemoveTagFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove tag: {error}'**
  String customerDetailRemoveTagFailed(String error);

  /// No description provided for @customerDetailMaxTags.
  ///
  /// In en, this message translates to:
  /// **'Max {count} tags'**
  String customerDetailMaxTags(int count);

  /// No description provided for @customerFormRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get customerFormRequired;

  /// No description provided for @customerFormUpdated.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerFormUpdated;

  /// No description provided for @customerFormAdded.
  ///
  /// In en, this message translates to:
  /// **'Customer added'**
  String get customerFormAdded;

  /// No description provided for @customerFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Customer'**
  String get customerFormDeleteTitle;

  /// No description provided for @customerFormDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This action cannot be undone.'**
  String customerFormDeleteBody(String name);

  /// No description provided for @customerFormDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerFormDeleted;

  /// No description provided for @customerFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get customerFormEditTitle;

  /// No description provided for @customerFormDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get customerFormDeleteTooltip;

  /// No description provided for @customerFormName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name *'**
  String get customerFormName;

  /// No description provided for @customerFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone (Optional)'**
  String get customerFormPhone;

  /// No description provided for @customerFormUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Customer'**
  String get customerFormUpdate;

  /// No description provided for @tagPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get tagPickerTitle;

  /// No description provided for @tagPickerAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add tag: {error}'**
  String tagPickerAddFailed(String error);

  /// No description provided for @tagPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagPickerEmpty;

  /// No description provided for @tagPickerEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Create your first tag below, or manage tags in Settings'**
  String get tagPickerEmptyHint;

  /// No description provided for @tagPickerAllAttached.
  ///
  /// In en, this message translates to:
  /// **'All tags are already attached to this customer'**
  String get tagPickerAllAttached;

  /// No description provided for @tagPickerOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Or create a new tag'**
  String get tagPickerOrCreate;

  /// No description provided for @tagPickerHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. VIP, Wholesale…'**
  String get tagPickerHint;

  /// No description provided for @tagPickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create & Add'**
  String get tagPickerCreate;

  /// No description provided for @permissionViewDashboard.
  ///
  /// In en, this message translates to:
  /// **'View Dashboard'**
  String get permissionViewDashboard;

  /// No description provided for @permissionViewCrmOverview.
  ///
  /// In en, this message translates to:
  /// **'View CRM Overview'**
  String get permissionViewCrmOverview;

  /// No description provided for @permissionManageCustomers.
  ///
  /// In en, this message translates to:
  /// **'Manage Customers'**
  String get permissionManageCustomers;

  /// No description provided for @permissionManageCustomersDetailed.
  ///
  /// In en, this message translates to:
  /// **'Manage Customers (View/Edit profiles, tags, WhatsApp)'**
  String get permissionManageCustomersDetailed;

  /// No description provided for @permissionViewInventory.
  ///
  /// In en, this message translates to:
  /// **'View Inventory'**
  String get permissionViewInventory;

  /// No description provided for @permissionEditInventory.
  ///
  /// In en, this message translates to:
  /// **'Edit Inventory'**
  String get permissionEditInventory;

  /// No description provided for @permissionEditInventoryDetailed.
  ///
  /// In en, this message translates to:
  /// **'Edit Inventory (Add/Edit/Delete products, adjust stock)'**
  String get permissionEditInventoryDetailed;

  /// No description provided for @permissionUsePos.
  ///
  /// In en, this message translates to:
  /// **'Use POS'**
  String get permissionUsePos;

  /// No description provided for @permissionUsePosDetailed.
  ///
  /// In en, this message translates to:
  /// **'Use POS (Make sales/checkout)'**
  String get permissionUsePosDetailed;

  /// No description provided for @permissionProcessRefunds.
  ///
  /// In en, this message translates to:
  /// **'Process Refunds'**
  String get permissionProcessRefunds;

  /// No description provided for @permissionProcessRefundsDetailed.
  ///
  /// In en, this message translates to:
  /// **'Process Refunds (Return items and give money back)'**
  String get permissionProcessRefundsDetailed;

  /// No description provided for @permissionManageExpenses.
  ///
  /// In en, this message translates to:
  /// **'Manage Expenses'**
  String get permissionManageExpenses;

  /// Staff status; upper-cased on the English badge
  ///
  /// In en, this message translates to:
  /// **'invited'**
  String get staffStatusInvited;

  /// No description provided for @staffStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'awaiting approval'**
  String get staffStatusAwaiting;

  /// No description provided for @staffStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'accepted'**
  String get staffStatusAccepted;

  /// No description provided for @staffStatusActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get staffStatusActive;

  /// No description provided for @staffStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'declined'**
  String get staffStatusDeclined;

  /// No description provided for @staffStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get staffStatusInactive;

  /// No description provided for @staffTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Staff Members'**
  String get staffTabMembers;

  /// No description provided for @staffTabInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get staffTabInvitations;

  /// No description provided for @staffMembersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load staff members'**
  String get staffMembersLoadFailed;

  /// No description provided for @staffMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active staff members'**
  String get staffMembersEmpty;

  /// No description provided for @staffAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Staff'**
  String get staffAddButton;

  /// Shown when a staff member has no name
  ///
  /// In en, this message translates to:
  /// **'Staff Member'**
  String get staffMemberFallback;

  /// English has no singular form here on purpose (unchanged wording)
  ///
  /// In en, this message translates to:
  /// **'{count} permissions • {status}'**
  String staffMemberSummary(int count, String status);

  /// No description provided for @staffInvitationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load invitations'**
  String get staffInvitationsLoadFailed;

  /// No description provided for @staffInvitationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No staff invitations'**
  String get staffInvitationsEmpty;

  /// No description provided for @staffDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get staffDecline;

  /// No description provided for @staffAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get staffAccept;

  /// No description provided for @staffAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept: {error}'**
  String staffAcceptFailed(String error);

  /// No description provided for @staffDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline Request?'**
  String get staffDeclineTitle;

  /// No description provided for @staffDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to decline this staff member?'**
  String get staffDeclineBody;

  /// No description provided for @staffDeclineFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to decline: {error}'**
  String staffDeclineFailed(String error);

  /// No description provided for @staffCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Invitation?'**
  String get staffCancelTitle;

  /// No description provided for @staffCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this invitation?'**
  String get staffCancelBody;

  /// No description provided for @staffCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get staffCancelKeep;

  /// No description provided for @staffCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel Invite'**
  String get staffCancelConfirm;

  /// No description provided for @staffCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invitation cancelled.'**
  String get staffCancelled;

  /// No description provided for @staffCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel: {error}'**
  String staffCancelFailed(String error);

  /// No description provided for @staffAddEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email address'**
  String get staffAddEmailRequired;

  /// No description provided for @staffAddEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get staffAddEmailInvalid;

  /// No description provided for @staffAddEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has a pending or accepted invitation.'**
  String get staffAddEmailTaken;

  /// No description provided for @staffAddSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}'**
  String staffAddSent(String email);

  /// No description provided for @staffAddWho.
  ///
  /// In en, this message translates to:
  /// **'Who are you inviting?'**
  String get staffAddWho;

  /// No description provided for @staffAddWhoHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address they will use to sign in.'**
  String get staffAddWhoHint;

  /// No description provided for @staffAddEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get staffAddEmailLabel;

  /// No description provided for @staffAddSetPermissions.
  ///
  /// In en, this message translates to:
  /// **'Set Permissions'**
  String get staffAddSetPermissions;

  /// No description provided for @staffAddSetPermissionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what this staff member can access.'**
  String get staffAddSetPermissionsHint;

  /// No description provided for @staffAddReview.
  ///
  /// In en, this message translates to:
  /// **'Review Invitation'**
  String get staffAddReview;

  /// No description provided for @staffAddPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get staffAddPermissions;

  /// English has no singular form here on purpose (unchanged wording)
  ///
  /// In en, this message translates to:
  /// **'{count} permissions granted'**
  String staffAddGranted(int count);

  /// No description provided for @staffAddBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get staffAddBack;

  /// No description provided for @staffAddNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get staffAddNext;

  /// No description provided for @staffAddFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get staffAddFinish;

  /// No description provided for @staffEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Permissions updated successfully.'**
  String get staffEditSaved;

  /// No description provided for @staffEditSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update: {error}'**
  String staffEditSaveFailed(String error);

  /// No description provided for @staffEditDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get staffEditDeactivate;

  /// No description provided for @staffEditReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get staffEditReactivate;

  /// No description provided for @staffEditDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Staff Member?'**
  String get staffEditDeactivateTitle;

  /// No description provided for @staffEditReactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate Staff Member?'**
  String get staffEditReactivateTitle;

  /// No description provided for @staffEditDeactivateBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to Deactivate this staff member?'**
  String get staffEditDeactivateBody;

  /// No description provided for @staffEditReactivateBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to Reactivate this staff member?'**
  String get staffEditReactivateBody;

  /// No description provided for @staffEditNowStatus.
  ///
  /// In en, this message translates to:
  /// **'Staff member is now {status}.'**
  String staffEditNowStatus(String status);

  /// No description provided for @staffEditStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update status: {error}'**
  String staffEditStatusFailed(String error);

  /// No description provided for @staffEditPermissions.
  ///
  /// In en, this message translates to:
  /// **'Edit Permissions'**
  String get staffEditPermissions;

  /// No description provided for @staffEditLocationAccess.
  ///
  /// In en, this message translates to:
  /// **'Location access'**
  String get staffEditLocationAccess;

  /// No description provided for @staffEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save Permissions'**
  String get staffEditSave;

  /// No description provided for @expenseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load expenses'**
  String get expenseLoadFailed;

  /// No description provided for @expenseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get expenseEmpty;

  /// No description provided for @expenseEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first expense'**
  String get expenseEmptyHint;

  /// No description provided for @expenseRecurringSection.
  ///
  /// In en, this message translates to:
  /// **'Recurring Monthly ({count})'**
  String expenseRecurringSection(int count);

  /// No description provided for @expenseOneOffSection.
  ///
  /// In en, this message translates to:
  /// **'One-Off ({count})'**
  String expenseOneOffSection(int count);

  /// No description provided for @expenseAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAddTooltip;

  /// No description provided for @expenseMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get expenseMonthly;

  /// No description provided for @expenseOneOff.
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get expenseOneOff;

  /// No description provided for @expenseInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive number'**
  String get expenseInvalidAmount;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get expenseUpdated;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added'**
  String get expenseAdded;

  /// No description provided for @expenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Expense'**
  String get expenseDeleteTitle;

  /// No description provided for @expenseDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense? This can\'t be undone.'**
  String get expenseDeleteBody;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @expenseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get expenseEditTitle;

  /// No description provided for @expenseAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get expenseAddTitle;

  /// No description provided for @expenseDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get expenseDeleteTooltip;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Label *'**
  String get expenseLabel;

  /// No description provided for @expenseLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Store rent, Staff salary - Ali'**
  String get expenseLabelHint;

  /// No description provided for @expenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (USD) *'**
  String get expenseAmount;

  /// No description provided for @expenseRecurringQuestion.
  ///
  /// In en, this message translates to:
  /// **'Recurring monthly expense?'**
  String get expenseRecurringQuestion;

  /// No description provided for @expenseRecurringHint.
  ///
  /// In en, this message translates to:
  /// **'This is a fixed monthly cost (e.g. rent, salary)'**
  String get expenseRecurringHint;

  /// No description provided for @expenseOneOffHint.
  ///
  /// In en, this message translates to:
  /// **'This is a one-time expense'**
  String get expenseOneOffHint;

  /// No description provided for @expenseUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Expense'**
  String get expenseUpdate;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'This needs an internet connection to load'**
  String get offlineTitle;

  /// No description provided for @offlineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to access this screen'**
  String get offlineSubtitle;

  /// No description provided for @syncAllSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes synced'**
  String get syncAllSynced;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Some changes are pending and will sync automatically'**
  String get syncPending;

  /// No description provided for @syncRejectedOne.
  ///
  /// In en, this message translates to:
  /// **'A change was rejected: {reason}'**
  String syncRejectedOne(String reason);

  /// Shown when two or more queued changes were refused by the server; reason is the last refusal
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} changes were rejected. Last: {reason}}}'**
  String syncRejectedMany(int count, String reason);

  /// No description provided for @errorNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission for this change'**
  String get errorNoPermission;

  /// No description provided for @errorAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'That already exists'**
  String get errorAlreadyExists;

  /// No description provided for @errorServerInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock: have {have}, need {need}'**
  String errorServerInsufficientStock(String have, String need);

  /// No description provided for @errorServerRefundNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed to refund this sale'**
  String get errorServerRefundNotAllowed;

  /// No description provided for @errorServerProductInventoryMismatch.
  ///
  /// In en, this message translates to:
  /// **'Product and inventory do not belong to the same business'**
  String get errorServerProductInventoryMismatch;

  /// No description provided for @errorServerRefundSaleMismatch.
  ///
  /// In en, this message translates to:
  /// **'Refund does not belong to the sale'**
  String get errorServerRefundSaleMismatch;

  /// No description provided for @errorServerRefundTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Refund is more than was sold'**
  String get errorServerRefundTooMuch;

  /// No description provided for @errorServerRefundItemNotInSale.
  ///
  /// In en, this message translates to:
  /// **'Refunded item is not part of this sale'**
  String get errorServerRefundItemNotInSale;

  /// No description provided for @errorServerRefundSaleItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale item not found for refund'**
  String get errorServerRefundSaleItemNotFound;

  /// No description provided for @errorServerRefundSaleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale not found for refund'**
  String get errorServerRefundSaleNotFound;

  /// No description provided for @errorServerUnknownStockReason.
  ///
  /// In en, this message translates to:
  /// **'Unknown stock reason: {reason}'**
  String errorServerUnknownStockReason(String reason);

  /// No description provided for @errorInventoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Inventory name is required'**
  String get errorInventoryNameRequired;

  /// No description provided for @errorInventoryNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the name under {max} characters'**
  String errorInventoryNameTooLong(int max);

  /// No description provided for @errorInventoryNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'An inventory with this name already exists'**
  String get errorInventoryNameDuplicate;

  /// No description provided for @errorInventoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Inventory not found'**
  String get errorInventoryNotFound;

  /// No description provided for @errorInventoryNotFoundOrArchived.
  ///
  /// In en, this message translates to:
  /// **'Inventory not found or archived'**
  String get errorInventoryNotFoundOrArchived;

  /// No description provided for @errorInventoryLastActive.
  ///
  /// In en, this message translates to:
  /// **'Cannot archive the last active inventory'**
  String get errorInventoryLastActive;

  /// No description provided for @errorInventoryHoldsUnits.
  ///
  /// In en, this message translates to:
  /// **'Inventory still holds {units} units. Transfer them out first'**
  String errorInventoryHoldsUnits(int units);

  /// No description provided for @errorOwnerAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can manage inventories'**
  String get errorOwnerAdminOnly;

  /// No description provided for @errorNoMovePermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to move stock'**
  String get errorNoMovePermission;

  /// No description provided for @errorTransferSameInventory.
  ///
  /// In en, this message translates to:
  /// **'Source and destination must differ'**
  String get errorTransferSameInventory;

  /// No description provided for @errorTransferNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items to transfer'**
  String get errorTransferNoItems;

  /// No description provided for @errorTransferQuantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Quantities must be above 0'**
  String get errorTransferQuantityPositive;

  /// No description provided for @errorTransferInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock for \"{name}\": have {have}, need {need}'**
  String errorTransferInsufficientStock(String name, int have, int need);

  /// No description provided for @errorProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get errorProductNotFound;

  /// No description provided for @errorProductNotStockedHere.
  ///
  /// In en, this message translates to:
  /// **'Product is not stocked in this inventory'**
  String get errorProductNotStockedHere;

  /// No description provided for @errorStockBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Stock cannot go below zero.'**
  String get errorStockBelowZero;

  /// No description provided for @errorRefundNegativeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash amounts cannot be negative'**
  String get errorRefundNegativeCash;

  /// No description provided for @errorRefundWhishNoCash.
  ///
  /// In en, this message translates to:
  /// **'A Whish refund has no cash amounts'**
  String get errorRefundWhishNoCash;

  /// No description provided for @errorRefundNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to refund'**
  String get errorRefundNothing;

  /// No description provided for @errorRefundQuantityMin.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be at least 1: {product}'**
  String errorRefundQuantityMin(String product);

  /// No description provided for @errorRefundOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {left} of {product} can be refunded'**
  String errorRefundOnlyLeft(int left, String product);

  /// No description provided for @errorOnlyLeftInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left in stock'**
  String errorOnlyLeftInStock(int count);

  /// No description provided for @errorOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of stock'**
  String errorOutOfStock(String name);

  /// amount is a formatted USD amount such as $2.50
  ///
  /// In en, this message translates to:
  /// **'Cash received is short by {amount}'**
  String errorCashShort(String amount);

  /// No description provided for @errorCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get errorCartEmpty;

  /// No description provided for @errorItemNotStockedHere.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is not stocked in this inventory'**
  String errorItemNotStockedHere(String name);

  /// No description provided for @errorProductGone.
  ///
  /// In en, this message translates to:
  /// **'Product \"{name}\" no longer exists'**
  String errorProductGone(String name);

  /// No description provided for @errorNotEnoughStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock for \"{name}\". Requested: {requested}, Available: {available}'**
  String errorNotEnoughStock(String name, int requested, int available);

  /// No description provided for @errorSignIn.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign in. Please check your connection.'**
  String get errorSignIn;

  /// No description provided for @errorSignOut.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign out.'**
  String get errorSignOut;

  /// No description provided for @errorCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Failed to create account. Please check your connection.'**
  String get errorCreateAccount;

  /// No description provided for @errorAccountNoUserId.
  ///
  /// In en, this message translates to:
  /// **'Account created but user ID not returned. Please try logging in.'**
  String get errorAccountNoUserId;

  /// No description provided for @errorCreateBusiness.
  ///
  /// In en, this message translates to:
  /// **'Failed to create your business. Please try again.'**
  String get errorCreateBusiness;

  /// No description provided for @errorSetupLoadBusiness.
  ///
  /// In en, this message translates to:
  /// **'Setup completed, but failed to load your business. Please try logging in.'**
  String get errorSetupLoadBusiness;

  /// No description provided for @errorLoadBusiness.
  ///
  /// In en, this message translates to:
  /// **'Failed to load business data. Please try again.'**
  String get errorLoadBusiness;

  /// No description provided for @errorUpdateBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Failed to update business name. Please try again.'**
  String get errorUpdateBusinessName;

  /// No description provided for @errorUpdateBusinessType.
  ///
  /// In en, this message translates to:
  /// **'Failed to update business type. Please try again.'**
  String get errorUpdateBusinessType;

  /// No description provided for @errorUpdateExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update exchange rate. Please try again.'**
  String get errorUpdateExchangeRate;

  /// No description provided for @errorInvalidRoundingStep.
  ///
  /// In en, this message translates to:
  /// **'Invalid rounding step.'**
  String get errorInvalidRoundingStep;

  /// No description provided for @errorUpdateRounding.
  ///
  /// In en, this message translates to:
  /// **'Failed to update change rounding. Please try again.'**
  String get errorUpdateRounding;

  /// No description provided for @errorLoadRevenue.
  ///
  /// In en, this message translates to:
  /// **'Failed to load revenue data.'**
  String get errorLoadRevenue;

  /// No description provided for @errorLoadTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Failed to load top-selling products.'**
  String get errorLoadTopProducts;

  /// No description provided for @errorLoadAverageOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to load average order value.'**
  String get errorLoadAverageOrder;

  /// No description provided for @errorLoadOrders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load orders data.'**
  String get errorLoadOrders;

  /// No description provided for @errorLoadNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load new customers data.'**
  String get errorLoadNewCustomers;

  /// No description provided for @errorLoadCustomers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customers. Please try again.'**
  String get errorLoadCustomers;

  /// No description provided for @errorLoadCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customer. Please try again.'**
  String get errorLoadCustomer;

  /// No description provided for @errorAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to add customer. Please try again.'**
  String get errorAddCustomer;

  /// No description provided for @errorUpdateCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to update customer. Please try again.'**
  String get errorUpdateCustomer;

  /// No description provided for @errorDeleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete customer. Please try again.'**
  String get errorDeleteCustomer;

  /// No description provided for @errorLoadCustomerSales.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customer sales. Please try again.'**
  String get errorLoadCustomerSales;

  /// No description provided for @errorLoadMonthlySalesCount.
  ///
  /// In en, this message translates to:
  /// **'Failed to load monthly sales count.'**
  String get errorLoadMonthlySalesCount;

  /// No description provided for @errorLoadTotalSalesCount.
  ///
  /// In en, this message translates to:
  /// **'Failed to load total sales count.'**
  String get errorLoadTotalSalesCount;

  /// No description provided for @errorLoadFavoriteProduct.
  ///
  /// In en, this message translates to:
  /// **'Failed to load favorite product.'**
  String get errorLoadFavoriteProduct;

  /// No description provided for @errorLoadTodaySales.
  ///
  /// In en, this message translates to:
  /// **'Failed to load today\'s sales.'**
  String get errorLoadTodaySales;

  /// No description provided for @errorLoadMonthRevenue.
  ///
  /// In en, this message translates to:
  /// **'Failed to load month revenue.'**
  String get errorLoadMonthRevenue;

  /// No description provided for @errorLoadRecurringExpenses.
  ///
  /// In en, this message translates to:
  /// **'Failed to load recurring expenses.'**
  String get errorLoadRecurringExpenses;

  /// No description provided for @errorLoadOneOffExpenses.
  ///
  /// In en, this message translates to:
  /// **'Failed to load one-off expenses.'**
  String get errorLoadOneOffExpenses;

  /// No description provided for @errorLoadBestSeller.
  ///
  /// In en, this message translates to:
  /// **'Failed to load best seller.'**
  String get errorLoadBestSeller;

  /// No description provided for @errorLoadRangeData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data for selected range.'**
  String get errorLoadRangeData;

  /// No description provided for @errorLoadExpenses.
  ///
  /// In en, this message translates to:
  /// **'Failed to load expenses. Please try again.'**
  String get errorLoadExpenses;

  /// No description provided for @errorAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Failed to add expense. Please try again.'**
  String get errorAddExpense;

  /// No description provided for @errorUpdateExpense.
  ///
  /// In en, this message translates to:
  /// **'Failed to update expense. Please try again.'**
  String get errorUpdateExpense;

  /// No description provided for @errorDeleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete expense. Please try again.'**
  String get errorDeleteExpense;

  /// No description provided for @errorCreateSale.
  ///
  /// In en, this message translates to:
  /// **'Failed to create sale. Please try again.'**
  String get errorCreateSale;

  /// No description provided for @errorLoadSalesHistory.
  ///
  /// In en, this message translates to:
  /// **'Failed to load sales history. Please try again.'**
  String get errorLoadSalesHistory;

  /// No description provided for @errorLoadSaleDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load sale details. Please try again.'**
  String get errorLoadSaleDetails;

  /// No description provided for @errorLoadInvitations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load staff invitations. Please try again.'**
  String get errorLoadInvitations;

  /// No description provided for @errorCheckInvitations.
  ///
  /// In en, this message translates to:
  /// **'Failed to check for existing invitations.'**
  String get errorCheckInvitations;

  /// No description provided for @errorLoadStaff.
  ///
  /// In en, this message translates to:
  /// **'Failed to load staff members.'**
  String get errorLoadStaff;

  /// No description provided for @errorUpdateStaffPermissions.
  ///
  /// In en, this message translates to:
  /// **'Failed to update staff permissions.'**
  String get errorUpdateStaffPermissions;

  /// No description provided for @errorUpdateStaffStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update staff status.'**
  String get errorUpdateStaffStatus;

  /// No description provided for @errorCancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel invitation.'**
  String get errorCancelInvitation;

  /// No description provided for @errorCreateInvitation.
  ///
  /// In en, this message translates to:
  /// **'Failed to create invitation. Please try again.'**
  String get errorCreateInvitation;

  /// No description provided for @errorLookUpInvitation.
  ///
  /// In en, this message translates to:
  /// **'Failed to look up invitation. Please try again.'**
  String get errorLookUpInvitation;

  /// No description provided for @errorSubmitDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit your details. Please try again.'**
  String get errorSubmitDetails;

  /// No description provided for @errorCheckInvitationStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to check invitation status.'**
  String get errorCheckInvitationStatus;

  /// No description provided for @errorActivateAccount.
  ///
  /// In en, this message translates to:
  /// **'Failed to activate your account. Please try again.'**
  String get errorActivateAccount;

  /// No description provided for @errorSetupIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Your account and business were created, but we couldn\'t finish setup. Please contact support with this business name: {name}'**
  String errorSetupIncomplete(String name);

  /// No description provided for @errorTagExists.
  ///
  /// In en, this message translates to:
  /// **'A tag named \"{label}\" already exists'**
  String errorTagExists(String label);

  /// Supabase sign-in refusal
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials'**
  String get errorAuthInvalidCredentials;

  /// No description provided for @errorAuthEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed'**
  String get errorAuthEmailNotConfirmed;

  /// No description provided for @errorAuthUserExists.
  ///
  /// In en, this message translates to:
  /// **'User already registered'**
  String get errorAuthUserExists;

  /// No description provided for @errorAuthWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password should be at least 6 characters'**
  String get errorAuthWeakPassword;

  /// No description provided for @errorAuthRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Email rate limit exceeded'**
  String get errorAuthRateLimit;

  /// Example in a left-to-right email field; Arabic keeps only the address
  ///
  /// In en, this message translates to:
  /// **'e.g. employee@example.com'**
  String get staffAddEmailHint;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
