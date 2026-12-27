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
