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

  @override
  String lbpAmount(String amount) {
    return 'LBP $amount';
  }

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get homeTabDashboard => 'Dashboard';

  @override
  String get homeTabPos => 'POS';

  @override
  String get homeTabInventory => 'Inventory';

  @override
  String get homeTabCustomers => 'Customers';

  @override
  String get homeSetupFailed => 'Failed to set up local database';

  @override
  String get homeNoPermissionsTitle => 'No Permissions';

  @override
  String get homeNoPermissionsBody =>
      'Your staff account has no active permissions assigned. Please ask your administrator to grant you access.';

  @override
  String get dashboardToday => 'Today\'s Sales';

  @override
  String get dashboardTodayFailed => 'Failed to load today\'s data';

  @override
  String dashboardSalesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales completed today',
      one: '1 sale completed today',
    );
    return '$_temp0';
  }

  @override
  String dashboardRefundsToday(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refunds',
      one: '1 refund',
    );
    return '$_temp0 $amount';
  }

  @override
  String get dashboardFinancial => 'Financial Insights';

  @override
  String get dashboardNetProfit => 'Estimated Net Profit';

  @override
  String get dashboardProfit => '+Profit';

  @override
  String get dashboardLoss => '-Loss';

  @override
  String get dashboardMonthRevenue => 'This Month Revenue';

  @override
  String get dashboardRecurringExpenses => 'Recurring Expenses';

  @override
  String get dashboardOneOffExpenses => 'One-Off Expenses';

  @override
  String get dashboardAddSale => 'Add Sale';

  @override
  String get dashboardManageExpenses => 'Manage Expenses';

  @override
  String get dashboardInventory => 'Inventory Overview';

  @override
  String get dashboardInventoryFailed => 'Failed to load inventory';

  @override
  String get dashboardStockValue => 'Total Stock Value';

  @override
  String get dashboardLowStock => 'Low Stock Items';

  @override
  String get dashboardBestSeller => 'Best Seller (This Month)';

  @override
  String get dashboardBestSellerFailed => 'Failed to load best seller';

  @override
  String get dashboardBestSellerEmpty => 'No sales recorded yet this month';

  @override
  String dashboardUnitsSold(int count) {
    return '$count units sold this month';
  }

  @override
  String get dashboardDateRange => 'Date Range Insights';

  @override
  String get dashboardSelectRange => 'Select Range';

  @override
  String get dashboardClearRange => 'Clear filter';

  @override
  String get dashboardRangeFailed => 'Failed to load range data';

  @override
  String get dashboardSalesCount => 'Sales Count';

  @override
  String get dashboardRefunds => 'Refunds';

  @override
  String get dashboardRevenue => 'Revenue';

  @override
  String get dashboardExpenses => 'Expenses';

  @override
  String get dashboardNetCapital => 'Net Capital';

  @override
  String get profileTitle => 'Business profile';

  @override
  String get profileName => 'Business Name';

  @override
  String get profileNameEmpty => 'Business name cannot be empty';

  @override
  String get profileNameSaved => 'Business name updated successfully';

  @override
  String get profileSaveName => 'Save Business Name';

  @override
  String get profileType => 'Business Type';

  @override
  String get profileTypeSaved => 'Business type updated successfully';

  @override
  String get profileSaveType => 'Save Business Type';

  @override
  String get rateTitle => 'Exchange Rate (LBP per USD)';

  @override
  String rateLastUpdated(String when) {
    return 'Last updated: $when';
  }

  @override
  String get rateNeverUpdated => 'Never updated';

  @override
  String get rateJustNow => 'Just now';

  @override
  String rateMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String rateHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String rateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get rateRequired => 'Please enter a rate';

  @override
  String get rateInvalid => 'Enter a valid positive number';

  @override
  String rateSaved(String rate) {
    return 'Exchange rate updated to $rate LBP/USD';
  }

  @override
  String get ratePrefix => 'LBP ';

  @override
  String get rateSuffix => '= 1 USD';

  @override
  String get rateHint => 'e.g. 89500';

  @override
  String get rateSave => 'Save Exchange Rate';

  @override
  String get roundingTitle => 'Change rounding (LBP)';

  @override
  String get roundingHelp =>
      'LBP change is rounded down to this amount. The shop keeps the difference.';

  @override
  String get roundingNone => 'None';

  @override
  String get roundingOff => 'Change rounding turned off';

  @override
  String roundingSet(String step) {
    return 'Change rounding set to $step LBP';
  }

  @override
  String get tagsTitle => 'Manage tags';

  @override
  String get tagsLibrary => 'Tag Library';

  @override
  String get tagsNameEmpty => 'Tag name cannot be empty';

  @override
  String get tagsDeleteTitle => 'Delete Tag';

  @override
  String tagsDeleteBody(String tag) {
    return 'Delete \"$tag\"? It will be removed from all customers who have it.';
  }

  @override
  String tagsDeleted(String tag) {
    return '\"$tag\" tag deleted';
  }

  @override
  String tagsDeleteFailed(String error) {
    return 'Failed to delete: $error';
  }

  @override
  String tagsLoadFailed(String error) {
    return 'Failed to load tags: $error';
  }

  @override
  String get tagsEmpty => 'No tags yet — add your first one';

  @override
  String get tagsNewHint => 'New tag name…';

  @override
  String get currencyUsd => 'USD';

  @override
  String get currencyLbp => 'LBP';

  @override
  String get posTitle => 'Point of Sale';

  @override
  String get posSalesHistory => 'Sales history';

  @override
  String get posSyncing => 'Syncing…';

  @override
  String get posSyncNow => 'Sync now';

  @override
  String get posCantSellHere => 'You can\'t sell from this location';

  @override
  String posAddedToCart(String product) {
    return '$product added to cart';
  }

  @override
  String get posOffline => 'You are offline. Changes sync when you reconnect.';

  @override
  String get posSellFrom => 'Sell from';

  @override
  String get posLocationChanged => 'Location changed. Cart cleared.';

  @override
  String get posTerminalsSoon => 'Terminals — coming soon';

  @override
  String get posTerminalActive => 'Terminal #— Active';

  @override
  String get posNoLocation =>
      'You have no location assigned for sales. Ask the owner to give you POS access.';

  @override
  String posCantSellFrom(String location) {
    return 'You can\'t sell from $location. Switch to a location you can sell from.';
  }

  @override
  String get posThisLocation => 'this location';

  @override
  String get posSwitch => 'Switch';

  @override
  String get posSearchHint => 'Search products or SKU...';

  @override
  String get posBarcodeSoon => 'Barcode scan — coming soon';

  @override
  String get posAllItems => 'All Items';

  @override
  String get posLoadFailed => 'Failed to load products';

  @override
  String get posNoMatches => 'No products match your filters';

  @override
  String posNoProductsIn(String location) {
    return 'No products in $location';
  }

  @override
  String get posAddStockHint =>
      'Add or transfer stock in the Inventory tab first';

  @override
  String posCartBar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cart • $count items',
      one: 'Cart • 1 item',
    );
    return '$_temp0';
  }

  @override
  String get posCheckout => 'Checkout';

  @override
  String get posOutOfStock => 'Out of stock';

  @override
  String posStockLow(int count) {
    return '$count left (Low)';
  }

  @override
  String posInStock(int count) {
    return '$count in stock';
  }

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartClear => 'Clear';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptyHint => 'Tap products on the POS screen to add them';

  @override
  String get cartTotalUsd => 'Total (USD)';

  @override
  String get cartTotalLbp => 'Total (LBP)';

  @override
  String cartRate(String rate) {
    return 'Rate: $rate LBP/USD';
  }

  @override
  String get cartPayment => 'Payment:';

  @override
  String get cartProcessing => 'Processing...';

  @override
  String get cartCreditNeedsCustomer =>
      'Please select a customer for credit sales';

  @override
  String cartPriceBelowCost(String cost) {
    return 'Price below cost ($cost)';
  }

  @override
  String cartEditPrice(String product) {
    return 'Edit Price — $product';
  }

  @override
  String cartOriginalPrice(String price) {
    return 'Original price: $price';
  }

  @override
  String cartCostPrice(String price) {
    return 'Cost price: $price';
  }

  @override
  String get cartNewPrice => 'New price (USD)';

  @override
  String get cartReset => 'Reset';

  @override
  String get cartApply => 'Apply';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentCard => 'Card';

  @override
  String get paymentSplit => 'Split';

  @override
  String get paymentReceived => 'Received';

  @override
  String get paymentChange => 'Change';

  @override
  String get checkoutSplitTitle => 'Split payment';

  @override
  String get checkoutCashTitle => 'Cash payment';

  @override
  String get checkoutCardAmount => 'Card amount';

  @override
  String get checkoutCardAmountMissing => 'Enter the card amount';

  @override
  String get checkoutCardAmountTooHigh => 'Must be less than the total';

  @override
  String checkoutCashDue(String usd, String lbp) {
    return 'Cash due: $usd · $lbp';
  }

  @override
  String get checkoutCustomerPaid => 'Customer paid';

  @override
  String get checkoutLbpPrefix => 'LBP ';

  @override
  String get checkoutGiveChangeIn => 'Give change in';

  @override
  String get checkoutMixed => 'Mixed';

  @override
  String get checkoutDone => 'Done';

  @override
  String checkoutExact(String currency) {
    return 'Exact amount ($currency)';
  }

  @override
  String get checkoutNoChange => 'No change';

  @override
  String checkoutChangeIs(String amount) {
    return 'Change: $amount';
  }

  @override
  String checkoutChange(String amount) {
    return 'Change $amount';
  }

  @override
  String checkoutNoChangeKept(String amount) {
    return 'No change ($amount kept)';
  }

  @override
  String checkoutKeptFromRounding(String amount) {
    return '$amount kept from rounding';
  }

  @override
  String checkoutStillDue(String usd, String lbp) {
    return 'Still due $usd · $lbp';
  }

  @override
  String checkoutSplitSummary(String card, String cash) {
    return 'Card $card · Cash $cash';
  }

  @override
  String checkoutReceivedLine(String amount) {
    return 'Received $amount';
  }

  @override
  String get checkoutCashReceived => 'Cash received';

  @override
  String get checkoutEditPayment => 'Edit payment';

  @override
  String get customerPickerConnect => 'Connect with Customer (Optional)';

  @override
  String get customerPickerChange => 'Change';

  @override
  String get customerPickerConnectButton => 'Connect Customer';

  @override
  String get customerPickerTitle => 'Select Customer';

  @override
  String get customerPickerAddNew => 'Add New';

  @override
  String get customerPickerSearchHint => 'Search by name or phone...';

  @override
  String customerPickerLoadFailed(String error) {
    return 'Failed to load customers: $error';
  }

  @override
  String get customerPickerNoneFound => 'No customers found';

  @override
  String get customerPickerCreate => 'Create New Customer';

  @override
  String get customerPickerAddTitle => 'Add Customer';

  @override
  String get customerPickerName => 'Name *';

  @override
  String get customerPickerPhone => 'Phone (optional)';

  @override
  String get customerPickerInvalidPhone => 'Enter a valid phone number';

  @override
  String customerPickerMaxTags(int count) {
    return 'Max $count';
  }

  @override
  String get customerPickerAddTag => '+ Tag';

  @override
  String get month1 => 'Jan';

  @override
  String get month2 => 'Feb';

  @override
  String get month3 => 'Mar';

  @override
  String get month4 => 'Apr';

  @override
  String get month5 => 'May';

  @override
  String get month6 => 'Jun';

  @override
  String get month7 => 'Jul';

  @override
  String get month8 => 'Aug';

  @override
  String get month9 => 'Sep';

  @override
  String get month10 => 'Oct';

  @override
  String get month11 => 'Nov';

  @override
  String get month12 => 'Dec';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get paymentCredit => 'Credit';

  @override
  String get paymentUnknown => 'Unknown';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptTitleComplete => 'Sale Complete';

  @override
  String get receiptSaleCompleted => 'Sale Completed!';

  @override
  String get receiptBusinessFallback => 'Business';

  @override
  String get receiptOurStore => 'Our Store';

  @override
  String get receiptSaleHeader => 'SALE RECEIPT';

  @override
  String receiptDateAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get receiptItem => 'Item';

  @override
  String get receiptQty => 'Qty';

  @override
  String get receiptPrice => 'Price';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptRefundsHeader => 'REFUNDS';

  @override
  String receiptRefundLine(String date, String time) {
    return 'Refund · $date $time';
  }

  @override
  String get receiptNetUsd => 'Net total (USD)';

  @override
  String get receiptNetLbp => 'Net total (LBP)';

  @override
  String get receiptNewSale => 'New Sale';

  @override
  String get salesHistoryTitle => 'Sales History';

  @override
  String get salesHistoryLoadFailed => 'Failed to load sales history';

  @override
  String get salesHistoryEmpty => 'No sales yet';

  @override
  String get salesHistoryEmptyHint => 'Completed sales will appear here';

  @override
  String salesHistoryWas(String amount) {
    return 'was $amount';
  }

  @override
  String get salesHistoryRefunded => 'Refunded';

  @override
  String get salesHistoryPartRefunded => 'Part refunded';

  @override
  String get refundTitle => 'Refund / Return';

  @override
  String get refundOverrideTitle => 'Allow return after the period?';

  @override
  String get refundOverrideBody => 'This refund will be marked as an override.';

  @override
  String get refundAllow => 'Allow';

  @override
  String get refundSaleNotOnPhone =>
      'This sale isn\'t on this phone yet. Try again after it syncs.';

  @override
  String get refundAllRefunded => 'Everything on this sale has been refunded.';

  @override
  String get refundCreditWarning =>
      'This sale was on credit. Only give money back if the customer already paid.';

  @override
  String get refundOverrideOn =>
      'Override on: items past their return period can be returned.';

  @override
  String get refundPastPeriod => 'Some items are past their return period.';

  @override
  String get refundPastPeriodAskOwner =>
      'Some items are past their return period. Ask the owner to override.';

  @override
  String get refundOverride => 'Override';

  @override
  String get refundItems => 'Items';

  @override
  String get refundReasonOptional => 'Reason (optional)';

  @override
  String get refundMoneyBack => 'Money back';

  @override
  String get refundNotReturnable => 'Not returnable';

  @override
  String refundReturnBy(String date) {
    return 'Return by $date';
  }

  @override
  String refundPeriodEnded(String date) {
    return 'Return period ended $date';
  }

  @override
  String refundSold(String price, int count) {
    return '$price × $count sold';
  }

  @override
  String refundAlreadyReturned(int count) {
    return '$count already returned';
  }

  @override
  String get refundAllReturned => 'All returned';

  @override
  String get refundRemoveOne => 'Remove one';

  @override
  String get refundAddOne => 'Add one';

  @override
  String get refundProductDeleted => 'Product deleted';

  @override
  String get refundBackToStock => 'Back to stock';

  @override
  String get refundNotRestocked => 'Not restocked';

  @override
  String get refundReason => 'Reason';

  @override
  String refundRateAt(String rate) {
    return 'at $rate LBP/USD';
  }

  @override
  String refundWhishInfo(String amount) {
    return 'Send $amount by Whish. The app only records it.';
  }

  @override
  String refundGive(String amount) {
    return 'Give $amount';
  }

  @override
  String refundGiveAtRate(String amount, String rate) {
    return 'Give $amount ($rate)';
  }

  @override
  String refundPlusAtRate(String amount, String rate) {
    return '+ $amount ($rate)';
  }

  @override
  String get refundUsdPart => 'USD part';

  @override
  String get refundMixedMissing => 'Enter an amount';

  @override
  String get refundMixedTooHigh => 'More than the refund total';

  @override
  String get refundTotal => 'Refund total';

  @override
  String get refundReview => 'Review refund';

  @override
  String get refundConfirm => 'Confirm refund';

  @override
  String get refundPeriodOverridden => 'Return period overridden';

  @override
  String get refundRecordedTitle => 'Refund Recorded';

  @override
  String get refundReceiptTitle => 'Refund Receipt';

  @override
  String get refundClose => 'Close';

  @override
  String get refundNotOnPhone => 'This refund is not on this phone.';

  @override
  String get refundRecorded => 'Refund recorded';

  @override
  String get refundReceiptHeader => 'REFUND RECEIPT';

  @override
  String refundForSaleOf(String date) {
    return 'For sale of $date';
  }

  @override
  String get refundUsd => 'Refund (USD)';

  @override
  String get refundLbp => 'Refund (LBP)';

  @override
  String refundReasonIs(String reason) {
    return 'Reason: $reason';
  }

  @override
  String refundMoneyCash(String amount) {
    return 'Cash: $amount';
  }

  @override
  String refundMoneyWhish(String amount) {
    return 'Whish: $amount';
  }

  @override
  String get refundReasonChangedMind => 'Changed mind';

  @override
  String get refundReasonDamaged => 'Damaged / faulty';

  @override
  String get refundReasonWrongItem => 'Wrong item';

  @override
  String get refundReasonExpired => 'Expired';

  @override
  String get refundReasonOther => 'Other';

  @override
  String get whatsappShare => 'Share via WhatsApp';

  @override
  String get whatsappOpening => 'Opening WhatsApp…';

  @override
  String get whatsappOpenFailed => 'Could not open WhatsApp — is it installed?';

  @override
  String whatsappReceiptFrom(String business) {
    return '🧾 *Receipt from $business*';
  }

  @override
  String whatsappTotal(String usd, String lbp) {
    return '💵 *Total: $usd*  ($lbp)';
  }

  @override
  String whatsappPayment(String type) {
    return '💳 Payment: $type';
  }

  @override
  String get whatsappThanks => 'Thank you for your purchase! 🙏';

  @override
  String whatsappRefundFrom(String business) {
    return '↩️ *Refund from $business*';
  }

  @override
  String whatsappForPurchase(String date) {
    return 'For your purchase on $date';
  }

  @override
  String whatsappRefunded(String usd) {
    return '💵 *Refunded: $usd*';
  }

  @override
  String whatsappMoneyBack(String money) {
    return '💳 Money back: $money';
  }

  @override
  String whatsappReason(String reason) {
    return '📝 Reason: $reason';
  }

  @override
  String get whatsappSeeYou => 'We hope to see you again! 🙏';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String inventoryActiveCount(int count) {
    return '$count Active';
  }

  @override
  String get inventoryWarehouseLabel => 'Warehouse: ';

  @override
  String get inventoryAllLocations => 'All Locations';

  @override
  String get inventoryAddPill => '+ Add';

  @override
  String get inventoryComingSoon => 'Coming soon';

  @override
  String get inventoryTotalItems => 'Total Items:';

  @override
  String get inventoryLowStock => 'Low Stock:';

  @override
  String get inventoryLoadFailed => 'Failed to load products';

  @override
  String inventoryNoMatch(String query) {
    return 'No products match \"$query\"';
  }

  @override
  String inventoryNoProductsIn(String location) {
    return 'No products in $location';
  }

  @override
  String get inventoryEmptyHintEditor =>
      'Tap + to add a product, or transfer stock in from another location';

  @override
  String get inventoryEmptyHintViewer => 'Nothing to show here yet';

  @override
  String inventorySearchHint(String location) {
    return 'Search products in $location...';
  }

  @override
  String get inventoryCancelSelection => 'Cancel selection';

  @override
  String inventorySelected(int count) {
    return '$count selected';
  }

  @override
  String get inventoryTransfer => 'Transfer';

  @override
  String get inventoryRestock => 'Restock';

  @override
  String get inventoryOutOfStock => 'Out of stock';

  @override
  String get inventoryOutOfStockBadge => 'Out of Stock';

  @override
  String inventoryThresholdReached(int threshold) {
    return 'Threshold reached (≤ $threshold)';
  }

  @override
  String inventoryLowBadge(int count) {
    return 'Low ($count)';
  }

  @override
  String inventoryHighBadge(int count) {
    return 'High ($count)';
  }

  @override
  String get inventoryInStock => 'in stock';

  @override
  String get inventoryAdjustStock => 'Adjust stock';

  @override
  String get productAddTitle => 'Add Product';

  @override
  String get productTitle => 'Product';

  @override
  String get productMoveLocation => 'Move to another location';

  @override
  String get productDeleteTooltip => 'Delete product';

  @override
  String get productName => 'Product Name *';

  @override
  String get productSku => 'SKU';

  @override
  String get productCategory => 'Category';

  @override
  String get productCreateCategory => '+ Create new category';

  @override
  String get productNewCategory => 'New category name';

  @override
  String get productNewCategoryHint => 'e.g. Snacks, Beverages';

  @override
  String get productPricingHeader => 'PRICING (USD)';

  @override
  String get productCostPrice => 'Cost Price *';

  @override
  String get productSellPrice => 'Sell Price *';

  @override
  String get productStockHeader => 'STOCK';

  @override
  String get productQuantity => 'Quantity *';

  @override
  String get productQuantityHelper => 'Use Adjust stock (top bar) to change';

  @override
  String get productLowStockThreshold => 'Low Stock Threshold';

  @override
  String get productReturnsHeader => 'RETURNS';

  @override
  String get productReturnDays => 'Return period (days)';

  @override
  String get productReturnDaysHelper =>
      'Leave empty for 14 days. 0 = can\'t be returned.';

  @override
  String get productUpdate => 'Update Product';

  @override
  String get productRequired => 'This field is required';

  @override
  String get productInvalidNumber => 'Enter a valid non-negative number';

  @override
  String get productInvalidWholeNumber =>
      'Enter a valid non-negative whole number';

  @override
  String get productInvalidReturnDays => 'Enter 0 to 3650 days';

  @override
  String get productNoBusiness => 'No business found. Please re-login.';

  @override
  String get productUpdated => 'Product updated';

  @override
  String get productAdded => 'Product added';

  @override
  String get productDeleteTitle => 'Delete Product';

  @override
  String get productDeleteBody => 'Delete this product? This can\'t be undone.';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get stockAdjustTitle => 'Adjust Stock';

  @override
  String get stockAdjustCurrent => 'Current';

  @override
  String get stockAdjustNew => 'New';

  @override
  String get stockAdjustNoChange => 'No Change';

  @override
  String stockAdjustConfirm(String delta) {
    return 'Confirm ($delta)';
  }

  @override
  String get stockAdjustBelowZero => 'Stock cannot go below zero';

  @override
  String stockAdjustUpdated(int from, int to) {
    return 'Stock updated: $from → $to';
  }

  @override
  String get locationSwitchTitle => 'Switch location?';

  @override
  String get locationSwitchBody =>
      'Your cart has items from the current location. Switching will clear the cart.';

  @override
  String get locationSwitchConfirm => 'Switch & clear';

  @override
  String get locationSwitchSelect => 'Select Location';

  @override
  String get locationSwitchSubtitle => 'Switch stock view or allocate items';

  @override
  String get locationSwitchTransfer => 'Transfer Stock Between Locations';

  @override
  String get locationSwitchNone => 'No locations available yet';

  @override
  String get locationSwitchManage => 'Manage';

  @override
  String get locationSwitchAdd => 'Add New Warehouse / Branch';

  @override
  String get locationSwitchPrimary => 'PRIMARY';

  @override
  String locationSwitchLowStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Items Low Stock',
      one: '1 Item Low Stock',
    );
    return '$_temp0';
  }

  @override
  String get locationSwitchNoStock => 'No stock yet';

  @override
  String get locationSwitchHealthy => 'Healthy Stock Level';

  @override
  String locationSwitchProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Products',
      one: '1 Product',
    );
    return '$_temp0';
  }

  @override
  String locationSwitchUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Units',
      one: '1 Unit',
    );
    return '$_temp0';
  }

  @override
  String get locationFormFacilitySoon => 'Facility type — coming soon';

  @override
  String get locationFormMapSoon => 'Map pin — coming soon';

  @override
  String get locationFormAddressSoon => 'Address & contact — coming soon';

  @override
  String get locationFormStaffAccess => 'Staff Access';

  @override
  String locationFormUnitsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get locationAddTitle => 'Add Warehouse / Branch';

  @override
  String get locationAddSubtitle => 'LOCATION SETUP';

  @override
  String get locationAddAdminOnly =>
      'Only the owner or an admin can add locations.';

  @override
  String get locationAddGeneral => 'General Information';

  @override
  String get locationAddRequired => 'Required';

  @override
  String get locationAddName => 'Location / Branch Name';

  @override
  String get locationAddNameHint => 'e.g., North Apiary Hub, Mall Branch POS';

  @override
  String get locationAddSystemId => 'Auto-generated System ID';

  @override
  String get locationAddFacilityType => 'Facility Type';

  @override
  String get locationAddTypeHub => 'Central Hub';

  @override
  String get locationAddTypeHubSub => 'Main Warehouse';

  @override
  String get locationAddTypeKiosk => 'Retail Kiosk';

  @override
  String get locationAddTypeKioskSub => 'Storefront / Mall';

  @override
  String get locationAddTypeFarm => 'Apiary Farm';

  @override
  String get locationAddTypeFarmSub => 'Harvest & Bulk';

  @override
  String get locationAddTypeFulfillment => 'Fulfillment';

  @override
  String get locationAddTypeFulfillmentSub => 'E-Commerce hub';

  @override
  String get locationAddAddressSection => 'Address & Branch Lead';

  @override
  String get locationAddPinOnMap => 'Pin on Map';

  @override
  String get locationAddStreet => 'Street Address';

  @override
  String get locationAddStreetHint => 'Building No, Street name, District';

  @override
  String get locationAddCity => 'City / Municipality';

  @override
  String get locationAddCityHint => 'e.g. Beirut';

  @override
  String get locationAddPostal => 'Postal Code';

  @override
  String get locationAddPostalHint => 'e.g. 11564';

  @override
  String get locationAddManager => 'Responsible Manager / Contact';

  @override
  String get locationAddManagerHint => 'Manager\'s full name';

  @override
  String get locationAddPhone => 'Phone Number';

  @override
  String get locationAddSettings => 'Inventory & POS Settings';

  @override
  String get locationAddPos => 'Enable Point of Sale (POS)';

  @override
  String get locationAddPosSub =>
      'Allow direct sales and checkout from this branch';

  @override
  String get locationAddThreshold => 'Low Stock Alert Threshold';

  @override
  String get locationAddThresholdSub =>
      'Trigger warning tags when stock dips below';

  @override
  String get locationAddPrimary => 'Set as Primary Warehouse';

  @override
  String get locationAddPrimarySub =>
      'New purchases default to this hub unless chosen otherwise';

  @override
  String get locationAddNextStep => 'Next Step: Product Allocation';

  @override
  String locationAddNextStepBody(String location) {
    return 'Once saved, you can immediately transfer products from $location.';
  }

  @override
  String get locationAddAnotherLocation => 'another location';

  @override
  String get locationAddSave => 'Save & Add Location';

  @override
  String get locationAddDiscardBack => 'Discard & Go Back';

  @override
  String locationAddAccessFailed(int count) {
    return 'Location created, but $count staff access setting(s) could not be saved. Set them from Manage Locations.';
  }

  @override
  String locationAddCreated(String name) {
    return '\"$name\" created';
  }

  @override
  String get locationAddCreatedBody =>
      'It is empty for now. You can switch to it, or move stock in from another location.';

  @override
  String get locationAddDone => 'Done';

  @override
  String get locationAddTransferIn => 'Transfer stock in';

  @override
  String get locationAddSwitchTo => 'Switch to it';

  @override
  String get locationAddDiscardTitle => 'Discard this location?';

  @override
  String get locationAddDiscardBody => 'What you typed will be lost.';

  @override
  String get locationAddKeepEditing => 'Keep editing';

  @override
  String get locationAddDiscard => 'Discard';

  @override
  String get locationNameRequired => 'Name is required';

  @override
  String get locationNameTooLong => 'Keep the name under 40 characters';

  @override
  String get locationNameDuplicate =>
      'A location with this name already exists';

  @override
  String get locationArchivePrimary =>
      'The primary location can\'t be archived.';

  @override
  String get locationArchiveLast =>
      'You can\'t archive your last active location.';

  @override
  String locationArchiveAllocated(int count) {
    return 'Cannot archive while $count units are allocated. Transfer the remaining stock out first.';
  }

  @override
  String get locationEditTitle => 'Edit Location';

  @override
  String get locationEditSubtitle => 'WAREHOUSE SETTINGS';

  @override
  String get locationEditGone => 'This location is no longer available.';

  @override
  String get locationEditRenamed => 'Location renamed';

  @override
  String locationEditArchiveTitle(String name) {
    return 'Archive \"$name\"?';
  }

  @override
  String get locationEditArchiveBody =>
      'It disappears from the POS, the switcher and transfers. Past sales and history are kept, and you can restore it later from Manage.';

  @override
  String get locationEditArchive => 'Archive';

  @override
  String locationEditArchived(String name) {
    return '\"$name\" archived';
  }

  @override
  String locationEditTotalUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Total Units',
      one: '1 Total Unit',
    );
    return '$_temp0';
  }

  @override
  String get locationEditNeedsAttention => 'Needs attention';

  @override
  String locationEditAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Alerts',
      one: '1 Alert',
    );
    return '$_temp0';
  }

  @override
  String get locationEditProfile => 'Location Profile';

  @override
  String get locationEditQuickRename => 'Quick Rename';

  @override
  String get locationEditNameLabel => 'Warehouse / Location Name';

  @override
  String get locationEditNameHint => 'Location name';

  @override
  String get locationEditType => 'Type';

  @override
  String get locationEditCode => 'Identifier Code';

  @override
  String get locationEditAddress => 'Address & Operations';

  @override
  String get locationEditStorage => 'Physical Storage Details';

  @override
  String get locationEditStorageHint => 'Address, aisle, sector...';

  @override
  String get locationEditOpsManager => 'Operations Manager';

  @override
  String get locationEditOpsManagerHint => 'Manager name and phone';

  @override
  String get locationEditRules => 'Inventory Rules & Alerts';

  @override
  String get locationEditDefaultAlert => 'Default Low Stock Alert';

  @override
  String get locationEditDefaultAlertSub =>
      'Triggers reorder badge on products';

  @override
  String get locationEditPosTerminal => 'Active POS Cashier Terminal';

  @override
  String get locationEditPosTerminalSub =>
      'Enable direct checkouts at this facility';

  @override
  String get locationEditRestock => 'Restock Notifications';

  @override
  String get locationEditRestockSub =>
      'Send push alerts when items fall under threshold';

  @override
  String get locationEditGovernance => 'Location Governance';

  @override
  String get locationEditArchiveHeader => 'Deactivate or Archive Location';

  @override
  String get locationEditArchiveHint =>
      'Archiving hides this location from the POS and transfers. History is kept and you can restore it from Manage.';

  @override
  String get locationEditTransferFirst => 'Transfer Stock First';

  @override
  String get locationEditArchiveButton => 'Archive Location';

  @override
  String get locationEditSave => 'Save Changes';

  @override
  String locationEditTransferOut(String name) {
    return 'Transfer Stock Out of $name';
  }

  @override
  String get locationManageTitle => 'Manage Locations';

  @override
  String get locationManageSubtitle => 'WAREHOUSES & BRANCHES';

  @override
  String get locationManageAdminOnly =>
      'Only the owner or an admin can manage locations.';

  @override
  String get locationManageArchived => 'ARCHIVED';

  @override
  String get locationManageRestore => 'Restore';

  @override
  String locationManageRestored(String name) {
    return '\"$name\" restored';
  }

  @override
  String get inventoryAccessNeedsPos =>
      'Selling also needs the \'Use POS\' permission';

  @override
  String get inventoryAccessNeedsEdit =>
      'Editing also needs the \'Edit Inventory\' permission';

  @override
  String get inventoryAccessNeedsView =>
      'Viewing needs \'View Inventory\', \'Use POS\' or \'View Dashboard\'';

  @override
  String inventoryAccessNote(String extra) {
    return 'Owners and admins always have full access. Sell = use the POS, View = see stock and sales, Edit = change stock and prices and move stock. $extra';
  }

  @override
  String get inventoryAccessSell => 'Sell';

  @override
  String get inventoryAccessView => 'View';

  @override
  String get inventoryAccessEdit => 'Edit';

  @override
  String get inventoryAccessOffline =>
      'Connect to the internet to load your staff list.';

  @override
  String get inventoryAccessNoStaff =>
      'No active staff yet. Invite people from Manage Staff, then choose their access here.';

  @override
  String get inventoryAccessStaffMember => 'Staff member';

  @override
  String get inventoryAccessSavesInstantly => 'Changes save instantly.';

  @override
  String get inventoryAccessDraft =>
      'Applied when you save. Leave everyone off to keep the location private to owners and admins.';

  @override
  String get inventoryAccessNoLocations => 'No locations yet.';

  @override
  String get transferTitle => 'Transfer Stock';

  @override
  String get transferBatch => 'Batch #—';

  @override
  String get transferSubtitle => 'Move inventory between active locations';

  @override
  String get transferNotEnough =>
      'You need at least two locations you are allowed to edit before you can move stock.';

  @override
  String get transferNoMoreProducts =>
      'No more products with stock in this location';

  @override
  String transferUnitsAvailable(int count) {
    return '$count units available';
  }

  @override
  String transferDone(int count) {
    return 'Transferred $count units';
  }

  @override
  String get transferFrom => 'SOURCE LOCATION (FROM)';

  @override
  String get transferTo => 'DESTINATION (TO)';

  @override
  String transferLowBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Low Stock Alert ($count items)',
      one: 'Low Stock Alert (1 item)',
    );
    return '$_temp0';
  }

  @override
  String transferUnitsInStock(int count) {
    return '$count Units In Stock';
  }

  @override
  String get transferSelectLocation => 'Select location';

  @override
  String get transferPrimary => 'Primary';

  @override
  String transferProducts(int count) {
    return '$count products';
  }

  @override
  String transferUnits(int count) {
    return '$count units';
  }

  @override
  String transferUnitsLow(int count) {
    return '$count units (Low)';
  }

  @override
  String get transferSelectProduct => 'SELECT PRODUCT TO MOVE';

  @override
  String get transferAddMore => '+ Add Multiple Items';

  @override
  String get transferTapToChoose => 'Tap to choose a product';

  @override
  String transferPerUnit(String price) {
    return '$price / unit';
  }

  @override
  String transferAt(String location) {
    return 'At $location: ';
  }

  @override
  String get transferChange => 'Change';

  @override
  String get transferRemove => 'Remove';

  @override
  String get transferQuantity => 'Transfer Quantity';

  @override
  String get transferPresets => 'Presets:';

  @override
  String transferMax(int count) {
    return 'Max ($count)';
  }

  @override
  String get transferProjected => 'Projected Stock After Transfer';

  @override
  String get transferResolved => 'Low Stock Resolved';

  @override
  String get transferStillHealthy => 'Still Healthy';

  @override
  String get transferOptimal => 'Optimal (Healthy)';

  @override
  String transferItemsLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items low',
      one: '1 item low',
    );
    return '$_temp0';
  }

  @override
  String get transferReason => 'TRANSFER REASON & DISPATCH';

  @override
  String get transferInstant => 'Instant Transfer';

  @override
  String get transferInstantSub => 'Immediate stock update';

  @override
  String get transferInTransit => 'In-Transit Dispatch';

  @override
  String get transferInTransitSub => 'Requires arrival check';

  @override
  String get transferNoteHint =>
      'Add transfer note (e.g., Driver: Ahmad, Van #2)...';

  @override
  String get transferConfirm => 'Confirm Transfer';

  @override
  String transferConfirmUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirm Transfer ($count Units)',
      one: 'Confirm Transfer (1 Unit)',
    );
    return '$_temp0';
  }

  @override
  String get transferCancel => 'Cancel & Return to Inventory';

  @override
  String get commonSearch => 'Search...';

  @override
  String get periodAllTime => 'All Time';

  @override
  String get periodThisWeek => 'This Week';

  @override
  String get periodThisMonth => 'This Month';

  @override
  String get periodLastMonth => 'Last Month';

  @override
  String get periodCustom => 'Custom';

  @override
  String get customersTabOverview => 'Overview';

  @override
  String customersTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count total customers',
      one: '1 total customer',
    );
    return '$_temp0';
  }

  @override
  String get customersLoadFailed => 'Failed to load customers';

  @override
  String customersNoMatch(String query) {
    return 'No customers match \"$query\"';
  }

  @override
  String get customersEmpty => 'No customers yet';

  @override
  String get customersEmptyHint => 'Tap + to add your first customer';

  @override
  String customersOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0';
  }

  @override
  String get crmLoadFailed => 'Failed to load overview data';

  @override
  String get crmRevenue => 'Revenue Over Time';

  @override
  String get crmNoSales => 'No sales in this period';

  @override
  String get crmTopProducts => 'Top-Selling Products';

  @override
  String get crmNoProductsSold => 'No products sold in this period';

  @override
  String get crmAverageOrder => 'Average Order Value';

  @override
  String get crmOrdersPerPeriod => 'Orders Per Period';

  @override
  String get crmNoOrders => 'No orders in this period';

  @override
  String crmOrders(int count) {
    return '$count orders';
  }

  @override
  String get crmNewCustomers => 'New Customers';

  @override
  String get crmNoNewCustomers => 'No new customers in this period';

  @override
  String crmCustomers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String get customerDetailTitle => 'Customer';

  @override
  String get customerDetailEditProfile => 'Edit Profile';

  @override
  String get customerDetailAllTimeOrders => 'All-Time Orders';

  @override
  String customerDetailTotal(int count) {
    return '$count total';
  }

  @override
  String get customerDetailFavorite => 'Favorite Product';

  @override
  String get customerDetailFavoriteFailed => 'Could not load favorite product';

  @override
  String get customerDetailNoOrdersYet => 'No orders recorded yet';

  @override
  String customerDetailUnitsBought(int count) {
    return '$count units bought in total';
  }

  @override
  String get customerDetailHistory => 'ORDER HISTORY';

  @override
  String customerDetailHistoryFailed(String error) {
    return 'Failed to load order history: $error';
  }

  @override
  String get customerDetailNoPastOrders => 'No past orders found';

  @override
  String get customerDetailNoPhone => 'No valid phone number on file';

  @override
  String get customerDetailTags => 'TAGS';

  @override
  String customerDetailRemoveTagFailed(String error) {
    return 'Could not remove tag: $error';
  }

  @override
  String customerDetailMaxTags(int count) {
    return 'Max $count tags';
  }

  @override
  String get customerFormRequired => 'This field is required';

  @override
  String get customerFormUpdated => 'Customer updated';

  @override
  String get customerFormAdded => 'Customer added';

  @override
  String get customerFormDeleteTitle => 'Delete Customer';

  @override
  String customerFormDeleteBody(String name) {
    return 'Delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get customerFormDeleted => 'Customer deleted';

  @override
  String get customerFormEditTitle => 'Edit Customer';

  @override
  String get customerFormDeleteTooltip => 'Delete customer';

  @override
  String get customerFormName => 'Customer Name *';

  @override
  String get customerFormPhone => 'Phone (Optional)';

  @override
  String get customerFormUpdate => 'Update Customer';

  @override
  String get tagPickerTitle => 'Add Tag';

  @override
  String tagPickerAddFailed(String error) {
    return 'Could not add tag: $error';
  }

  @override
  String get tagPickerEmpty => 'No tags yet';

  @override
  String get tagPickerEmptyHint =>
      'Create your first tag below, or manage tags in Settings';

  @override
  String get tagPickerAllAttached =>
      'All tags are already attached to this customer';

  @override
  String get tagPickerOrCreate => 'Or create a new tag';

  @override
  String get tagPickerHint => 'e.g. VIP, Wholesale…';

  @override
  String get tagPickerCreate => 'Create & Add';

  @override
  String get permissionViewDashboard => 'View Dashboard';

  @override
  String get permissionViewCrmOverview => 'View CRM Overview';

  @override
  String get permissionManageCustomers => 'Manage Customers';

  @override
  String get permissionManageCustomersDetailed =>
      'Manage Customers (View/Edit profiles, tags, WhatsApp)';

  @override
  String get permissionViewInventory => 'View Inventory';

  @override
  String get permissionEditInventory => 'Edit Inventory';

  @override
  String get permissionEditInventoryDetailed =>
      'Edit Inventory (Add/Edit/Delete products, adjust stock)';

  @override
  String get permissionUsePos => 'Use POS';

  @override
  String get permissionUsePosDetailed => 'Use POS (Make sales/checkout)';

  @override
  String get permissionProcessRefunds => 'Process Refunds';

  @override
  String get permissionProcessRefundsDetailed =>
      'Process Refunds (Return items and give money back)';

  @override
  String get permissionManageExpenses => 'Manage Expenses';

  @override
  String get staffStatusInvited => 'invited';

  @override
  String get staffStatusAwaiting => 'awaiting approval';

  @override
  String get staffStatusAccepted => 'accepted';

  @override
  String get staffStatusActive => 'active';

  @override
  String get staffStatusDeclined => 'declined';

  @override
  String get staffStatusInactive => 'inactive';

  @override
  String get staffTabMembers => 'Staff Members';

  @override
  String get staffTabInvitations => 'Invitations';

  @override
  String get staffMembersLoadFailed => 'Failed to load staff members';

  @override
  String get staffMembersEmpty => 'No active staff members';

  @override
  String get staffAddButton => 'Add Staff';

  @override
  String get staffMemberFallback => 'Staff Member';

  @override
  String staffMemberSummary(int count, String status) {
    return '$count permissions • $status';
  }

  @override
  String get staffInvitationsLoadFailed => 'Failed to load invitations';

  @override
  String get staffInvitationsEmpty => 'No staff invitations';

  @override
  String get staffDecline => 'Decline';

  @override
  String get staffAccept => 'Accept';

  @override
  String staffAcceptFailed(String error) {
    return 'Failed to accept: $error';
  }

  @override
  String get staffDeclineTitle => 'Decline Request?';

  @override
  String get staffDeclineBody =>
      'Are you sure you want to decline this staff member?';

  @override
  String staffDeclineFailed(String error) {
    return 'Failed to decline: $error';
  }

  @override
  String get staffCancelTitle => 'Cancel Invitation?';

  @override
  String get staffCancelBody =>
      'Are you sure you want to cancel this invitation?';

  @override
  String get staffCancelKeep => 'Keep';

  @override
  String get staffCancelConfirm => 'Cancel Invite';

  @override
  String get staffCancelled => 'Invitation cancelled.';

  @override
  String staffCancelFailed(String error) {
    return 'Failed to cancel: $error';
  }

  @override
  String get staffAddEmailRequired => 'Please enter an email address';

  @override
  String get staffAddEmailInvalid => 'Please enter a valid email address';

  @override
  String get staffAddEmailTaken =>
      'This email already has a pending or accepted invitation.';

  @override
  String staffAddSent(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get staffAddWho => 'Who are you inviting?';

  @override
  String get staffAddWhoHint =>
      'Enter the email address they will use to sign in.';

  @override
  String get staffAddEmailLabel => 'Email Address';

  @override
  String get staffAddSetPermissions => 'Set Permissions';

  @override
  String get staffAddSetPermissionsHint =>
      'Choose what this staff member can access.';

  @override
  String get staffAddReview => 'Review Invitation';

  @override
  String get staffAddPermissions => 'Permissions';

  @override
  String staffAddGranted(int count) {
    return '$count permissions granted';
  }

  @override
  String get staffAddBack => 'Back';

  @override
  String get staffAddNext => 'Next';

  @override
  String get staffAddFinish => 'Finish';

  @override
  String get staffEditSaved => 'Permissions updated successfully.';

  @override
  String staffEditSaveFailed(String error) {
    return 'Failed to update: $error';
  }

  @override
  String get staffEditDeactivate => 'Deactivate';

  @override
  String get staffEditReactivate => 'Reactivate';

  @override
  String get staffEditDeactivateTitle => 'Deactivate Staff Member?';

  @override
  String get staffEditReactivateTitle => 'Reactivate Staff Member?';

  @override
  String get staffEditDeactivateBody =>
      'Are you sure you want to Deactivate this staff member?';

  @override
  String get staffEditReactivateBody =>
      'Are you sure you want to Reactivate this staff member?';

  @override
  String staffEditNowStatus(String status) {
    return 'Staff member is now $status.';
  }

  @override
  String staffEditStatusFailed(String error) {
    return 'Failed to update status: $error';
  }

  @override
  String get staffEditPermissions => 'Edit Permissions';

  @override
  String get staffEditLocationAccess => 'Location access';

  @override
  String get staffEditSave => 'Save Permissions';

  @override
  String get expenseLoadFailed => 'Failed to load expenses';

  @override
  String get expenseEmpty => 'No expenses yet';

  @override
  String get expenseEmptyHint => 'Tap + to add your first expense';

  @override
  String expenseRecurringSection(int count) {
    return 'Recurring Monthly ($count)';
  }

  @override
  String expenseOneOffSection(int count) {
    return 'One-Off ($count)';
  }

  @override
  String get expenseAddTooltip => 'Add expense';

  @override
  String get expenseMonthly => 'Monthly';

  @override
  String get expenseOneOff => 'One-off';

  @override
  String get expenseInvalidAmount => 'Enter a valid positive number';

  @override
  String get expenseUpdated => 'Expense updated';

  @override
  String get expenseAdded => 'Expense added';

  @override
  String get expenseDeleteTitle => 'Delete Expense';

  @override
  String get expenseDeleteBody => 'Delete this expense? This can\'t be undone.';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get expenseEditTitle => 'Edit Expense';

  @override
  String get expenseAddTitle => 'Add Expense';

  @override
  String get expenseDeleteTooltip => 'Delete expense';

  @override
  String get expenseLabel => 'Expense Label *';

  @override
  String get expenseLabelHint => 'e.g. Store rent, Staff salary - Ali';

  @override
  String get expenseAmount => 'Amount (USD) *';

  @override
  String get expenseRecurringQuestion => 'Recurring monthly expense?';

  @override
  String get expenseRecurringHint =>
      'This is a fixed monthly cost (e.g. rent, salary)';

  @override
  String get expenseOneOffHint => 'This is a one-time expense';

  @override
  String get expenseUpdate => 'Update Expense';

  @override
  String get offlineTitle => 'This needs an internet connection to load';

  @override
  String get offlineSubtitle => 'Connect to the internet to access this screen';

  @override
  String get syncAllSynced => 'All changes synced';

  @override
  String get syncPending =>
      'Some changes are pending and will sync automatically';

  @override
  String syncRejectedOne(String reason) {
    return 'A change was rejected: $reason';
  }

  @override
  String syncRejectedMany(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes were rejected. Last: $reason',
    );
    return '$_temp0';
  }

  @override
  String get errorNoPermission => 'You don\'t have permission for this change';

  @override
  String get errorAlreadyExists => 'That already exists';

  @override
  String errorServerInsufficientStock(String have, String need) {
    return 'Insufficient stock: have $have, need $need';
  }

  @override
  String get errorServerRefundNotAllowed => 'Not allowed to refund this sale';

  @override
  String get errorServerProductInventoryMismatch =>
      'Product and inventory do not belong to the same business';

  @override
  String get errorServerRefundSaleMismatch =>
      'Refund does not belong to the sale';

  @override
  String get errorServerRefundTooMuch => 'Refund is more than was sold';

  @override
  String get errorServerRefundItemNotInSale =>
      'Refunded item is not part of this sale';

  @override
  String get errorServerRefundSaleItemNotFound =>
      'Sale item not found for refund';

  @override
  String get errorServerRefundSaleNotFound => 'Sale not found for refund';

  @override
  String errorServerUnknownStockReason(String reason) {
    return 'Unknown stock reason: $reason';
  }

  @override
  String get errorInventoryNameRequired => 'Inventory name is required';

  @override
  String errorInventoryNameTooLong(int max) {
    return 'Keep the name under $max characters';
  }

  @override
  String get errorInventoryNameDuplicate =>
      'An inventory with this name already exists';

  @override
  String get errorInventoryNotFound => 'Inventory not found';

  @override
  String get errorInventoryNotFoundOrArchived =>
      'Inventory not found or archived';

  @override
  String get errorInventoryLastActive =>
      'Cannot archive the last active inventory';

  @override
  String errorInventoryHoldsUnits(int units) {
    return 'Inventory still holds $units units. Transfer them out first';
  }

  @override
  String get errorOwnerAdminOnly =>
      'Only the owner or an admin can manage inventories';

  @override
  String get errorNoMovePermission =>
      'You don\'t have permission to move stock';

  @override
  String get errorTransferSameInventory => 'Source and destination must differ';

  @override
  String get errorTransferNoItems => 'No items to transfer';

  @override
  String get errorTransferQuantityPositive => 'Quantities must be above 0';

  @override
  String errorTransferInsufficientStock(String name, int have, int need) {
    return 'Insufficient stock for \"$name\": have $have, need $need';
  }

  @override
  String get errorProductNotFound => 'Product not found';

  @override
  String get errorProductNotStockedHere =>
      'Product is not stocked in this inventory';

  @override
  String get errorStockBelowZero => 'Stock cannot go below zero.';

  @override
  String get errorRefundNegativeCash => 'Cash amounts cannot be negative';

  @override
  String get errorRefundWhishNoCash => 'A Whish refund has no cash amounts';

  @override
  String get errorRefundNothing => 'Nothing to refund';

  @override
  String errorRefundQuantityMin(String product) {
    return 'Quantity must be at least 1: $product';
  }

  @override
  String errorRefundOnlyLeft(int left, String product) {
    return 'Only $left of $product can be refunded';
  }

  @override
  String errorOnlyLeftInStock(int count) {
    return 'Only $count left in stock';
  }

  @override
  String errorOutOfStock(String name) {
    return '$name is out of stock';
  }

  @override
  String errorCashShort(String amount) {
    return 'Cash received is short by $amount';
  }

  @override
  String get errorCartEmpty => 'Cart is empty';

  @override
  String errorItemNotStockedHere(String name) {
    return '\"$name\" is not stocked in this inventory';
  }

  @override
  String errorProductGone(String name) {
    return 'Product \"$name\" no longer exists';
  }

  @override
  String errorNotEnoughStock(String name, int requested, int available) {
    return 'Not enough stock for \"$name\". Requested: $requested, Available: $available';
  }

  @override
  String get errorSignIn => 'Failed to sign in. Please check your connection.';

  @override
  String get errorSignOut => 'Failed to sign out.';

  @override
  String get errorCreateAccount =>
      'Failed to create account. Please check your connection.';

  @override
  String get errorAccountNoUserId =>
      'Account created but user ID not returned. Please try logging in.';

  @override
  String get errorCreateBusiness =>
      'Failed to create your business. Please try again.';

  @override
  String get errorSetupLoadBusiness =>
      'Setup completed, but failed to load your business. Please try logging in.';

  @override
  String get errorLoadBusiness =>
      'Failed to load business data. Please try again.';

  @override
  String get errorUpdateBusinessName =>
      'Failed to update business name. Please try again.';

  @override
  String get errorUpdateBusinessType =>
      'Failed to update business type. Please try again.';

  @override
  String get errorUpdateExchangeRate =>
      'Failed to update exchange rate. Please try again.';

  @override
  String get errorInvalidRoundingStep => 'Invalid rounding step.';

  @override
  String get errorUpdateRounding =>
      'Failed to update change rounding. Please try again.';

  @override
  String get errorLoadRevenue => 'Failed to load revenue data.';

  @override
  String get errorLoadTopProducts => 'Failed to load top-selling products.';

  @override
  String get errorLoadAverageOrder => 'Failed to load average order value.';

  @override
  String get errorLoadOrders => 'Failed to load orders data.';

  @override
  String get errorLoadNewCustomers => 'Failed to load new customers data.';

  @override
  String get errorLoadCustomers =>
      'Failed to load customers. Please try again.';

  @override
  String get errorLoadCustomer => 'Failed to load customer. Please try again.';

  @override
  String get errorAddCustomer => 'Failed to add customer. Please try again.';

  @override
  String get errorUpdateCustomer =>
      'Failed to update customer. Please try again.';

  @override
  String get errorDeleteCustomer =>
      'Failed to delete customer. Please try again.';

  @override
  String get errorLoadCustomerSales =>
      'Failed to load customer sales. Please try again.';

  @override
  String get errorLoadMonthlySalesCount =>
      'Failed to load monthly sales count.';

  @override
  String get errorLoadTotalSalesCount => 'Failed to load total sales count.';

  @override
  String get errorLoadFavoriteProduct => 'Failed to load favorite product.';

  @override
  String get errorLoadTodaySales => 'Failed to load today\'s sales.';

  @override
  String get errorLoadMonthRevenue => 'Failed to load month revenue.';

  @override
  String get errorLoadRecurringExpenses => 'Failed to load recurring expenses.';

  @override
  String get errorLoadOneOffExpenses => 'Failed to load one-off expenses.';

  @override
  String get errorLoadBestSeller => 'Failed to load best seller.';

  @override
  String get errorLoadRangeData => 'Failed to load data for selected range.';

  @override
  String get errorLoadExpenses => 'Failed to load expenses. Please try again.';

  @override
  String get errorAddExpense => 'Failed to add expense. Please try again.';

  @override
  String get errorUpdateExpense =>
      'Failed to update expense. Please try again.';

  @override
  String get errorDeleteExpense =>
      'Failed to delete expense. Please try again.';

  @override
  String get errorCreateSale => 'Failed to create sale. Please try again.';

  @override
  String get errorLoadSalesHistory =>
      'Failed to load sales history. Please try again.';

  @override
  String get errorLoadSaleDetails =>
      'Failed to load sale details. Please try again.';

  @override
  String get errorLoadInvitations =>
      'Failed to load staff invitations. Please try again.';

  @override
  String get errorCheckInvitations =>
      'Failed to check for existing invitations.';

  @override
  String get errorLoadStaff => 'Failed to load staff members.';

  @override
  String get errorUpdateStaffPermissions =>
      'Failed to update staff permissions.';

  @override
  String get errorUpdateStaffStatus => 'Failed to update staff status.';

  @override
  String get errorCancelInvitation => 'Failed to cancel invitation.';

  @override
  String get errorCreateInvitation =>
      'Failed to create invitation. Please try again.';

  @override
  String get errorLookUpInvitation =>
      'Failed to look up invitation. Please try again.';

  @override
  String get errorSubmitDetails =>
      'Failed to submit your details. Please try again.';

  @override
  String get errorCheckInvitationStatus => 'Failed to check invitation status.';

  @override
  String get errorActivateAccount =>
      'Failed to activate your account. Please try again.';

  @override
  String errorSetupIncomplete(String name) {
    return 'Your account and business were created, but we couldn\'t finish setup. Please contact support with this business name: $name';
  }

  @override
  String errorTagExists(String label) {
    return 'A tag named \"$label\" already exists';
  }

  @override
  String get errorAuthInvalidCredentials => 'Invalid login credentials';

  @override
  String get errorAuthEmailNotConfirmed => 'Email not confirmed';

  @override
  String get errorAuthUserExists => 'User already registered';

  @override
  String get errorAuthWeakPassword =>
      'Password should be at least 6 characters';

  @override
  String get errorAuthRateLimit => 'Email rate limit exceeded';

  @override
  String get staffAddEmailHint => 'e.g. employee@example.com';
}
