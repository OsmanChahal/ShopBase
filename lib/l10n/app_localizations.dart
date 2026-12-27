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

  /// Change rounding value when LBP change is not rounded
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get menuRoundingNone;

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
