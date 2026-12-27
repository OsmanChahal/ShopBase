// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get menuOpen => 'Open menu';

  @override
  String get menuClose => 'Close menu';

  @override
  String get menuFreeTrial => 'Free Trial';

  @override
  String get menuSectionBusiness => 'Business';

  @override
  String get menuBusinessProfile => 'Business profile';

  @override
  String get menuExchangeRate => 'Exchange rate';

  @override
  String get menuChangeRounding => 'Change rounding';

  @override
  String get menuRoundingNone => 'None';

  @override
  String get menuSectionTeam => 'Team';

  @override
  String get menuManageStaff => 'Manage staff';

  @override
  String get menuManageTags => 'Manage tags';

  @override
  String get menuSectionPlan => 'Plan';

  @override
  String get menuSubscription => 'Subscription';

  @override
  String get menuSeePlans => 'See plans';

  @override
  String get menuPlansComingSoon =>
      'Subscription plans comparison is coming soon!';

  @override
  String get menuSectionApp => 'App';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuSignOut => 'Sign out';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageChange => 'Change language';

  @override
  String get languagePhone => 'Phone language';

  @override
  String get languagePhoneHint => 'Follows your phone\'s setting';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get startupSlogan => 'Sell. Stock. Grow.';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authJoinAsStaff => 'Join as Staff';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String authRequiredField(String label) {
    return '$label *';
  }

  @override
  String get welcomeTagline =>
      'Inventory & customer management\nfor your business';

  @override
  String get loginSubtitle => 'Sign in to manage your business';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String get registerHeading => 'Set up your business';

  @override
  String get registerIntro =>
      'Create your account to start managing inventory and sales.';

  @override
  String get registerBusinessName => 'Business Name';

  @override
  String get registerBusinessNameRequired => 'Please enter your business name';

  @override
  String get registerBusinessType => 'Business Type';

  @override
  String get registerBusinessTypeRequired => 'Please select a business type';

  @override
  String get registerBusinessTypeOther => 'Specify Business Type';

  @override
  String get registerBusinessTypeOtherHint => 'e.g. Pet Salon, Antique Shop';

  @override
  String get registerBusinessTypeOtherRequired =>
      'Please specify your business type';

  @override
  String get subscribeTitle => 'Subscribe to ShopBase';

  @override
  String get subscribeBody =>
      'Unlock the full experience with a subscription.\nOnline payment will be available soon.';

  @override
  String get subscribePayWithWhish => 'Pay with Whish';

  @override
  String get subscribeComingSoon => 'Coming soon';

  @override
  String get subscribeSkip => 'Skip for now';

  @override
  String get subscribeLater => 'You can subscribe later from the menu';

  @override
  String get staffJoinHeading => 'Join your team';

  @override
  String get staffJoinIntro => 'Enter your details to claim your invitation.';

  @override
  String get staffJoinFullName => 'Full Name';

  @override
  String get staffJoinFullNameRequired => 'Please enter your full name';

  @override
  String get staffJoinContinue => 'Continue';

  @override
  String get staffJoinNoInvitation =>
      'No pending invitation found for this email. Ask your business owner to invite you first.';

  @override
  String staffJoinAlreadyInState(String status) {
    return 'Your invitation is already in \"$status\" state.';
  }

  @override
  String get staffInvitationStatusInvited => 'invited';

  @override
  String get staffInvitationStatusAwaitingApproval => 'awaiting approval';

  @override
  String get staffInvitationStatusAccepted => 'accepted';

  @override
  String get staffInvitationStatusDeclined => 'declined';

  @override
  String get staffWaitingStatusTitle => 'Status';

  @override
  String get staffWaitingCheckFailed => 'Failed to check status';

  @override
  String get commonRetry => 'Retry';

  @override
  String get staffWaitingDeclinedTitle => 'Request Declined';

  @override
  String staffWaitingDeclinedBody(String business) {
    return 'Your request was declined by $business\'s owner.';
  }

  @override
  String get staffWaitingBackHome => 'Back to Home';

  @override
  String get staffWaitingPendingTitle => 'Pending Approval';

  @override
  String staffWaitingFor(String business) {
    return 'Waiting for $business to approve your request';
  }

  @override
  String get staffPasswordTitle => 'Set Password';

  @override
  String get staffPasswordHeading => 'Final Step';

  @override
  String get staffPasswordIntro =>
      'Create a password to access your new account.';

  @override
  String get staffPasswordComplete => 'Complete Setup';

  @override
  String get staffPasswordSetupFailed =>
      'Your account was created but we could not complete setup. Please contact support.';

  @override
  String get noBusinessTitle => 'No Business Found';

  @override
  String get noBusinessBody =>
      'No business is linked to this account. Please contact support or sign in with a different account.';

  @override
  String get signOutTitle => 'Sign Out';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get signOutBlockedTitle => 'Can\'t sign out yet';

  @override
  String signOutUnsyncedFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes could not be synced to the server. Signing out now will permanently discard them.',
      one:
          '1 change could not be synced to the server. Signing out now will permanently discard it.',
    );
    return '$_temp0';
  }

  @override
  String signOutUnsyncedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have not synced yet.',
      one: '1 change has not synced yet.',
    );
    return '$_temp0 Connect to the internet and try again, so nothing is lost.';
  }

  @override
  String get signOutDiscard => 'Discard & sign out';

  @override
  String get validationEmailRequired => 'Please enter your email';

  @override
  String get validationEmailInvalid => 'Please enter a valid email';

  @override
  String get validationPasswordRequired => 'Please enter a password';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 6 characters';

  @override
  String get validationConfirmPassword => 'Please confirm your password';

  @override
  String get validationPasswordsMismatch => 'Passwords do not match';

  @override
  String get businessTypeRestaurant => 'Restaurant';

  @override
  String get businessTypeCafe => 'Cafe';

  @override
  String get businessTypeBakery => 'Bakery';

  @override
  String get businessTypeGroceryMiniMarket => 'Grocery / Mini Market';

  @override
  String get businessTypeSupermarket => 'Supermarket';

  @override
  String get businessTypeButcherShop => 'Butcher Shop';

  @override
  String get businessTypeFishMarket => 'Fish Market';

  @override
  String get businessTypeClothingStore => 'Clothing Store';

  @override
  String get businessTypeShoeStore => 'Shoe Store';

  @override
  String get businessTypeAccessoriesStore => 'Accessories Store';

  @override
  String get businessTypeJewelryStore => 'Jewelry Store';

  @override
  String get businessTypePerfumeStore => 'Perfume Store';

  @override
  String get businessTypeCosmeticsBeautyStore => 'Cosmetics / Beauty Store';

  @override
  String get businessTypePharmacy => 'Pharmacy';

  @override
  String get businessTypeElectronicsStore => 'Electronics Store';

  @override
  String get businessTypeMobilePhoneStore => 'Mobile Phone Store';

  @override
  String get businessTypeFurnitureStore => 'Furniture Store';

  @override
  String get businessTypeHardwareStore => 'Hardware Store';

  @override
  String get businessTypeToyStore => 'Toy Store';

  @override
  String get businessTypeBookstoreStationery => 'Bookstore / Stationery';

  @override
  String get businessTypeHoneySpecialtyFoodStore =>
      'Honey / Specialty Food Store';

  @override
  String get businessTypeFlowerShop => 'Flower Shop';

  @override
  String get businessTypePetStore => 'Pet Store';

  @override
  String get businessTypeSportingGoodsStore => 'Sporting Goods Store';

  @override
  String get businessTypeAutoPartsStore => 'Auto Parts Store';

  @override
  String get businessTypeGiftShop => 'Gift Shop';

  @override
  String get businessTypeHomeDecorStore => 'Home Decor Store';

  @override
  String get businessTypeKitchenwareStore => 'Kitchenware Store';

  @override
  String get businessTypeCraftStore => 'Craft Store';

  @override
  String get businessTypePhotographyStudio => 'Photography Studio';

  @override
  String get businessTypeSalonBarbershop => 'Salon / Barbershop';

  @override
  String get businessTypeSpa => 'Spa';

  @override
  String get businessTypeGymFitnessStudio => 'Gym / Fitness Studio';

  @override
  String get businessTypeLaundryDryCleaning => 'Laundry / Dry Cleaning';

  @override
  String get businessTypeBikeShop => 'Bike Shop';

  @override
  String get businessTypeWineLiquorStore => 'Wine / Liquor Store';

  @override
  String get businessTypeTobaccoVapeShop => 'Tobacco / Vape Shop';

  @override
  String get businessTypeArtSupplyStore => 'Art Supply Store';

  @override
  String get businessTypeOther => 'Other';
}
