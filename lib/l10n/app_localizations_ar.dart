// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get menuOpen => 'فتح القائمة';

  @override
  String get menuClose => 'إغلاق القائمة';

  @override
  String get menuFreeTrial => 'تجربة مجانية';

  @override
  String get menuSectionBusiness => 'المتجر';

  @override
  String get menuBusinessProfile => 'ملف المتجر';

  @override
  String get menuExchangeRate => 'سعر الصرف';

  @override
  String get menuChangeRounding => 'تقريب الباقي';

  @override
  String get menuSectionTeam => 'الفريق';

  @override
  String get menuManageStaff => 'إدارة الموظفين';

  @override
  String get menuManageTags => 'إدارة الوسوم';

  @override
  String get menuSectionPlan => 'الخطة';

  @override
  String get menuSubscription => 'الاشتراك';

  @override
  String get menuSeePlans => 'عرض الخطط';

  @override
  String get menuPlansComingSoon => 'مقارنة خطط الاشتراك قريباً!';

  @override
  String get menuSectionApp => 'التطبيق';

  @override
  String get menuLanguage => 'اللغة';

  @override
  String get menuSignOut => 'تسجيل الخروج';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageChange => 'تغيير اللغة';

  @override
  String get languagePhone => 'لغة الهاتف';

  @override
  String get languagePhoneHint => 'حسب إعداد هاتفك';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get startupSlogan => 'بِع. خزِّن. اكبَر.';

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authJoinAsStaff => 'الانضمام كموظف';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String authRequiredField(String label) {
    return '$label *';
  }

  @override
  String get welcomeTagline => 'إدارة المخزون والزبائن\nلمتجرك';

  @override
  String get loginSubtitle => 'سجّل الدخول لإدارة متجرك';

  @override
  String get loginPasswordRequired => 'يرجى إدخال كلمة المرور';

  @override
  String get registerHeading => 'جهّز متجرك';

  @override
  String get registerIntro => 'أنشئ حسابك لتبدأ بإدارة المخزون والمبيعات.';

  @override
  String get registerBusinessName => 'اسم المتجر';

  @override
  String get registerBusinessNameRequired => 'يرجى إدخال اسم المتجر';

  @override
  String get registerBusinessType => 'نوع النشاط';

  @override
  String get registerBusinessTypeRequired => 'يرجى اختيار نوع النشاط';

  @override
  String get registerBusinessTypeOther => 'حدّد نوع النشاط';

  @override
  String get registerBusinessTypeOtherHint => 'مثلاً: صالون حيوانات، محل تحف';

  @override
  String get registerBusinessTypeOtherRequired => 'يرجى تحديد نوع النشاط';

  @override
  String get subscribeTitle => 'اشترك في ShopBase';

  @override
  String get subscribeBody =>
      'احصل على التجربة الكاملة مع الاشتراك.\nسيتوفر الدفع الإلكتروني قريباً.';

  @override
  String get subscribePayWithWhish => 'ادفع عبر Whish';

  @override
  String get subscribeComingSoon => 'قريباً';

  @override
  String get subscribeSkip => 'تخطَّ الآن';

  @override
  String get subscribeLater => 'يمكنك الاشتراك لاحقاً من القائمة';

  @override
  String get staffJoinHeading => 'انضم إلى فريقك';

  @override
  String get staffJoinIntro => 'أدخل بياناتك لقبول دعوتك.';

  @override
  String get staffJoinFullName => 'الاسم الكامل';

  @override
  String get staffJoinFullNameRequired => 'يرجى إدخال اسمك الكامل';

  @override
  String get staffJoinContinue => 'متابعة';

  @override
  String get staffJoinNoInvitation =>
      'لا توجد دعوة معلّقة لهذا البريد. اطلب من صاحب المتجر أن يدعوك أولاً.';

  @override
  String staffJoinAlreadyInState(String status) {
    return 'حالة دعوتك حالياً: \"$status\".';
  }

  @override
  String get staffInvitationStatusInvited => 'دعوة مُرسلة';

  @override
  String get staffInvitationStatusAwaitingApproval => 'بانتظار الموافقة';

  @override
  String get staffInvitationStatusAccepted => 'مقبولة';

  @override
  String get staffInvitationStatusDeclined => 'مرفوضة';

  @override
  String get staffWaitingStatusTitle => 'الحالة';

  @override
  String get staffWaitingCheckFailed => 'تعذّر التحقق من الحالة';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get staffWaitingDeclinedTitle => 'تم رفض الطلب';

  @override
  String staffWaitingDeclinedBody(String business) {
    return 'رفض صاحب $business طلبك.';
  }

  @override
  String get staffWaitingBackHome => 'العودة إلى البداية';

  @override
  String get staffWaitingPendingTitle => 'بانتظار الموافقة';

  @override
  String staffWaitingFor(String business) {
    return 'بانتظار موافقة $business على طلبك';
  }

  @override
  String get staffPasswordTitle => 'تعيين كلمة المرور';

  @override
  String get staffPasswordHeading => 'الخطوة الأخيرة';

  @override
  String get staffPasswordIntro => 'أنشئ كلمة مرور للدخول إلى حسابك الجديد.';

  @override
  String get staffPasswordComplete => 'إكمال الإعداد';

  @override
  String get staffPasswordSetupFailed =>
      'تم إنشاء حسابك لكن تعذّر إكمال الإعداد. يرجى التواصل مع الدعم.';

  @override
  String get noBusinessTitle => 'لا يوجد متجر';

  @override
  String get noBusinessBody =>
      'لا يوجد متجر مرتبط بهذا الحساب. يرجى التواصل مع الدعم أو تسجيل الدخول بحساب آخر.';

  @override
  String get signOutTitle => 'تسجيل الخروج';

  @override
  String get signOutConfirm => 'هل تريد تسجيل الخروج؟';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonOk => 'حسناً';

  @override
  String get signOutBlockedTitle => 'لا يمكن تسجيل الخروج الآن';

  @override
  String signOutUnsyncedFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تعذّرت مزامنة $count تغيير مع الخادم. تسجيل الخروج الآن سيحذفها نهائياً.',
      many:
          'تعذّرت مزامنة $count تغييرًا مع الخادم. تسجيل الخروج الآن سيحذفها نهائياً.',
      few:
          'تعذّرت مزامنة $count تغييرات مع الخادم. تسجيل الخروج الآن سيحذفها نهائياً.',
      two:
          'تعذّرت مزامنة تغييرين مع الخادم. تسجيل الخروج الآن سيحذفهما نهائياً.',
      one:
          'تعذّرت مزامنة تغيير واحد مع الخادم. تسجيل الخروج الآن سيحذفه نهائياً.',
    );
    return '$_temp0';
  }

  @override
  String signOutUnsyncedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير لم تتم مزامنتها بعد.',
      many: '$count تغييرًا لم تتم مزامنتها بعد.',
      few: '$count تغييرات لم تتم مزامنتها بعد.',
      two: 'تغييران لم تتم مزامنتهما بعد.',
      one: 'تغيير واحد لم تتم مزامنته بعد.',
    );
    return '$_temp0 اتصل بالإنترنت وحاول مجدداً حتى لا يضيع شيء.';
  }

  @override
  String get signOutDiscard => 'حذف وتسجيل الخروج';

  @override
  String get validationEmailRequired => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get validationEmailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get validationPasswordRequired => 'يرجى إدخال كلمة مرور';

  @override
  String get validationPasswordTooShort => 'يجب ألا تقل كلمة المرور عن 6 أحرف';

  @override
  String get validationConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get validationPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get businessTypeRestaurant => 'مطعم';

  @override
  String get businessTypeCafe => 'مقهى';

  @override
  String get businessTypeBakery => 'مخبز';

  @override
  String get businessTypeGroceryMiniMarket => 'بقالة / ميني ماركت';

  @override
  String get businessTypeSupermarket => 'سوبرماركت';

  @override
  String get businessTypeButcherShop => 'ملحمة';

  @override
  String get businessTypeFishMarket => 'محل أسماك';

  @override
  String get businessTypeClothingStore => 'متجر ملابس';

  @override
  String get businessTypeShoeStore => 'متجر أحذية';

  @override
  String get businessTypeAccessoriesStore => 'متجر إكسسوارات';

  @override
  String get businessTypeJewelryStore => 'محل مجوهرات';

  @override
  String get businessTypePerfumeStore => 'محل عطور';

  @override
  String get businessTypeCosmeticsBeautyStore => 'مستحضرات تجميل';

  @override
  String get businessTypePharmacy => 'صيدلية';

  @override
  String get businessTypeElectronicsStore => 'متجر إلكترونيات';

  @override
  String get businessTypeMobilePhoneStore => 'محل هواتف';

  @override
  String get businessTypeFurnitureStore => 'معرض مفروشات';

  @override
  String get businessTypeHardwareStore => 'محل عدد وأدوات';

  @override
  String get businessTypeToyStore => 'متجر ألعاب';

  @override
  String get businessTypeBookstoreStationery => 'مكتبة / قرطاسية';

  @override
  String get businessTypeHoneySpecialtyFoodStore => 'عسل / أطعمة مميزة';

  @override
  String get businessTypeFlowerShop => 'محل زهور';

  @override
  String get businessTypePetStore => 'متجر حيوانات أليفة';

  @override
  String get businessTypeSportingGoodsStore => 'مستلزمات رياضية';

  @override
  String get businessTypeAutoPartsStore => 'قطع غيار سيارات';

  @override
  String get businessTypeGiftShop => 'متجر هدايا';

  @override
  String get businessTypeHomeDecorStore => 'ديكور منزلي';

  @override
  String get businessTypeKitchenwareStore => 'أدوات مطبخ';

  @override
  String get businessTypeCraftStore => 'حِرَف يدوية';

  @override
  String get businessTypePhotographyStudio => 'استوديو تصوير';

  @override
  String get businessTypeSalonBarbershop => 'صالون / حلاقة';

  @override
  String get businessTypeSpa => 'سبا';

  @override
  String get businessTypeGymFitnessStudio => 'نادٍ رياضي';

  @override
  String get businessTypeLaundryDryCleaning => 'مصبغة / تنظيف جاف';

  @override
  String get businessTypeBikeShop => 'محل دراجات';

  @override
  String get businessTypeWineLiquorStore => 'متجر مشروبات روحية';

  @override
  String get businessTypeTobaccoVapeShop => 'محل تبغ / فيب';

  @override
  String get businessTypeArtSupplyStore => 'مستلزمات فنية';

  @override
  String get businessTypeOther => 'أخرى';

  @override
  String lbpAmount(String amount) {
    return '$amount ل.ل.';
  }

  @override
  String get commonRefresh => 'تحديث';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get homeTabDashboard => 'لوحة التحكم';

  @override
  String get homeTabPos => 'نقطة البيع';

  @override
  String get homeTabInventory => 'المخزون';

  @override
  String get homeTabCustomers => 'الزبائن';

  @override
  String get homeSetupFailed => 'تعذّر تجهيز البيانات على الهاتف';

  @override
  String get homeNoPermissionsTitle => 'لا توجد صلاحيات';

  @override
  String get homeNoPermissionsBody =>
      'لا توجد صلاحيات مفعّلة لحساب الموظف الخاص بك. اطلب من المسؤول منحك الوصول.';

  @override
  String get dashboardToday => 'مبيعات اليوم';

  @override
  String get dashboardTodayFailed => 'تعذّر تحميل بيانات اليوم';

  @override
  String dashboardSalesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية بيع اليوم',
      many: '$count عملية بيع اليوم',
      few: '$count عمليات بيع اليوم',
      two: 'عمليتا بيع اليوم',
      one: 'عملية بيع واحدة اليوم',
      zero: 'لا مبيعات اليوم',
    );
    return '$_temp0';
  }

  @override
  String dashboardRefundsToday(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count استرجاع',
      many: '$count استرجاعًا',
      few: '$count استرجاعات',
      two: 'استرجاعان',
      one: 'استرجاع واحد',
    );
    return '$_temp0 $amount';
  }

  @override
  String get dashboardFinancial => 'المؤشرات المالية';

  @override
  String get dashboardNetProfit => 'صافي الربح التقديري';

  @override
  String get dashboardProfit => 'ربح';

  @override
  String get dashboardLoss => 'خسارة';

  @override
  String get dashboardMonthRevenue => 'إيرادات هذا الشهر';

  @override
  String get dashboardRecurringExpenses => 'المصاريف الدورية';

  @override
  String get dashboardOneOffExpenses => 'المصاريف لمرة واحدة';

  @override
  String get dashboardAddSale => 'بيع جديد';

  @override
  String get dashboardManageExpenses => 'إدارة المصاريف';

  @override
  String get dashboardInventory => 'نظرة على المخزون';

  @override
  String get dashboardInventoryFailed => 'تعذّر تحميل المخزون';

  @override
  String get dashboardStockValue => 'قيمة المخزون';

  @override
  String get dashboardLowStock => 'أصناف قليلة المخزون';

  @override
  String get dashboardBestSeller => 'الأكثر مبيعاً (هذا الشهر)';

  @override
  String get dashboardBestSellerFailed => 'تعذّر تحميل الأكثر مبيعاً';

  @override
  String get dashboardBestSellerEmpty => 'لا مبيعات مسجّلة هذا الشهر بعد';

  @override
  String dashboardUnitsSold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة بيعت هذا الشهر',
      many: '$count قطعة بيعت هذا الشهر',
      few: '$count قطع بيعت هذا الشهر',
      two: 'قطعتان بيعتا هذا الشهر',
      one: 'قطعة واحدة بيعت هذا الشهر',
    );
    return '$_temp0';
  }

  @override
  String get dashboardDateRange => 'مؤشرات فترة زمنية';

  @override
  String get dashboardSelectRange => 'اختر الفترة';

  @override
  String get dashboardClearRange => 'مسح الفلتر';

  @override
  String get dashboardRangeFailed => 'تعذّر تحميل بيانات الفترة';

  @override
  String get dashboardSalesCount => 'عدد المبيعات';

  @override
  String get dashboardRefunds => 'المرتجعات';

  @override
  String get dashboardRevenue => 'الإيرادات';

  @override
  String get dashboardExpenses => 'المصاريف';

  @override
  String get dashboardNetCapital => 'صافي رأس المال';

  @override
  String get profileTitle => 'ملف المتجر';

  @override
  String get profileName => 'اسم المتجر';

  @override
  String get profileNameEmpty => 'لا يمكن ترك اسم المتجر فارغاً';

  @override
  String get profileNameSaved => 'تم تحديث اسم المتجر';

  @override
  String get profileSaveName => 'حفظ اسم المتجر';

  @override
  String get profileType => 'نوع النشاط';

  @override
  String get profileTypeSaved => 'تم تحديث نوع النشاط';

  @override
  String get profileSaveType => 'حفظ نوع النشاط';

  @override
  String get rateTitle => 'سعر الصرف (ليرة لكل دولار)';

  @override
  String rateLastUpdated(String when) {
    return 'آخر تحديث: $when';
  }

  @override
  String get rateNeverUpdated => 'لم يُحدَّث بعد';

  @override
  String get rateJustNow => 'الآن';

  @override
  String rateMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      many: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String rateHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      many: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String rateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يوم',
      many: 'قبل $count يومًا',
      few: 'قبل $count أيام',
      two: 'قبل يومين',
      one: 'قبل يوم',
    );
    return '$_temp0';
  }

  @override
  String get rateRequired => 'يرجى إدخال السعر';

  @override
  String get rateInvalid => 'أدخل رقماً موجباً صحيحاً';

  @override
  String rateSaved(String rate) {
    return 'تم تحديث سعر الصرف إلى $rate ليرة للدولار';
  }

  @override
  String get ratePrefix => 'ل.ل. ';

  @override
  String get rateSuffix => '= 1 دولار';

  @override
  String get rateHint => 'مثلاً 89500';

  @override
  String get rateSave => 'حفظ سعر الصرف';

  @override
  String get roundingTitle => 'تقريب الباقي (بالليرة)';

  @override
  String get roundingHelp =>
      'يُقرَّب الباقي بالليرة نزولاً إلى هذا المبلغ، ويحتفظ المتجر بالفرق.';

  @override
  String get roundingNone => 'بدون';

  @override
  String get roundingOff => 'تم إيقاف تقريب الباقي';

  @override
  String roundingSet(String step) {
    return 'تم ضبط تقريب الباقي على $step ليرة';
  }

  @override
  String get tagsTitle => 'إدارة الوسوم';

  @override
  String get tagsLibrary => 'مكتبة الوسوم';

  @override
  String get tagsNameEmpty => 'لا يمكن ترك اسم الوسم فارغاً';

  @override
  String get tagsDeleteTitle => 'حذف الوسم';

  @override
  String tagsDeleteBody(String tag) {
    return 'حذف \"$tag\"؟ ستتم إزالته من كل الزبائن الذين يحملونه.';
  }

  @override
  String tagsDeleted(String tag) {
    return 'تم حذف الوسم \"$tag\"';
  }

  @override
  String tagsDeleteFailed(String error) {
    return 'تعذّر الحذف: $error';
  }

  @override
  String tagsLoadFailed(String error) {
    return 'تعذّر تحميل الوسوم: $error';
  }

  @override
  String get tagsEmpty => 'لا وسوم بعد — أضف أول وسم';

  @override
  String get tagsNewHint => 'اسم وسم جديد…';

  @override
  String get currencyUsd => 'دولار';

  @override
  String get currencyLbp => 'ليرة';

  @override
  String get posTitle => 'نقطة البيع';

  @override
  String get posSalesHistory => 'سجل المبيعات';

  @override
  String get posSyncing => 'جارٍ المزامنة…';

  @override
  String get posSyncNow => 'مزامنة الآن';

  @override
  String get posCantSellHere => 'لا يمكنك البيع من هذا الفرع';

  @override
  String posAddedToCart(String product) {
    return 'تمت إضافة $product إلى السلة';
  }

  @override
  String get posOffline =>
      'أنت غير متصل. ستتم مزامنة التغييرات عند عودة الاتصال.';

  @override
  String get posSellFrom => 'البيع من';

  @override
  String get posLocationChanged => 'تغيّر الفرع. تم إفراغ السلة.';

  @override
  String get posTerminalsSoon => 'الأجهزة — قريباً';

  @override
  String get posTerminalActive => 'الجهاز #— نشط';

  @override
  String get posNoLocation =>
      'لا يوجد فرع مخصّص لك للبيع. اطلب من صاحب المتجر منحك صلاحية نقطة البيع.';

  @override
  String posCantSellFrom(String location) {
    return 'لا يمكنك البيع من $location. انتقل إلى فرع يمكنك البيع منه.';
  }

  @override
  String get posThisLocation => 'هذا الفرع';

  @override
  String get posSwitch => 'تبديل';

  @override
  String get posSearchHint => 'ابحث عن منتج أو رمز SKU...';

  @override
  String get posBarcodeSoon => 'مسح الباركود — قريباً';

  @override
  String get posAllItems => 'كل الأصناف';

  @override
  String get posLoadFailed => 'تعذّر تحميل المنتجات';

  @override
  String get posNoMatches => 'لا منتجات تطابق البحث';

  @override
  String posNoProductsIn(String location) {
    return 'لا منتجات في $location';
  }

  @override
  String get posAddStockHint => 'أضف بضاعة أو انقلها من تبويب المخزون أولاً';

  @override
  String posCartBar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'السلة • $count صنف',
      many: 'السلة • $count صنفًا',
      few: 'السلة • $count أصناف',
      two: 'السلة • صنفان',
      one: 'السلة • صنف واحد',
    );
    return '$_temp0';
  }

  @override
  String get posCheckout => 'إتمام البيع';

  @override
  String get posOutOfStock => 'نفد المخزون';

  @override
  String posStockLow(int count) {
    return 'بقي $count (قليل)';
  }

  @override
  String posInStock(int count) {
    return '$count في المخزون';
  }

  @override
  String get cartTitle => 'السلة';

  @override
  String get cartClear => 'إفراغ';

  @override
  String get cartEmpty => 'سلتك فارغة';

  @override
  String get cartEmptyHint => 'اضغط على المنتجات في شاشة البيع لإضافتها';

  @override
  String get cartTotalUsd => 'المجموع (دولار)';

  @override
  String get cartTotalLbp => 'المجموع (ليرة)';

  @override
  String cartRate(String rate) {
    return 'السعر: $rate ليرة للدولار';
  }

  @override
  String get cartPayment => 'الدفع:';

  @override
  String get cartProcessing => 'جارٍ التنفيذ...';

  @override
  String get cartCreditNeedsCustomer => 'يرجى اختيار زبون لبيع الدين';

  @override
  String cartPriceBelowCost(String cost) {
    return 'السعر أقل من الكلفة ($cost)';
  }

  @override
  String cartEditPrice(String product) {
    return 'تعديل السعر — $product';
  }

  @override
  String cartOriginalPrice(String price) {
    return 'السعر الأصلي: $price';
  }

  @override
  String cartCostPrice(String price) {
    return 'سعر الكلفة: $price';
  }

  @override
  String get cartNewPrice => 'السعر الجديد (دولار)';

  @override
  String get cartReset => 'إعادة ضبط';

  @override
  String get cartApply => 'تطبيق';

  @override
  String get paymentCash => 'نقداً';

  @override
  String get paymentCard => 'بطاقة';

  @override
  String get paymentSplit => 'مقسّم';

  @override
  String get paymentReceived => 'المستلم';

  @override
  String get paymentChange => 'الباقي';

  @override
  String get checkoutSplitTitle => 'دفع مقسّم';

  @override
  String get checkoutCashTitle => 'دفع نقدي';

  @override
  String get checkoutCardAmount => 'مبلغ البطاقة';

  @override
  String get checkoutCardAmountMissing => 'أدخل مبلغ البطاقة';

  @override
  String get checkoutCardAmountTooHigh => 'يجب أن يكون أقل من المجموع';

  @override
  String checkoutCashDue(String usd, String lbp) {
    return 'المطلوب نقداً: $usd · $lbp';
  }

  @override
  String get checkoutCustomerPaid => 'دفع الزبون';

  @override
  String get checkoutLbpPrefix => 'ل.ل. ';

  @override
  String get checkoutGiveChangeIn => 'إعطاء الباقي بـ';

  @override
  String get checkoutMixed => 'مختلط';

  @override
  String get checkoutDone => 'تم';

  @override
  String checkoutExact(String currency) {
    return 'المبلغ تماماً ($currency)';
  }

  @override
  String get checkoutNoChange => 'لا باقي';

  @override
  String checkoutChangeIs(String amount) {
    return 'الباقي: $amount';
  }

  @override
  String checkoutChange(String amount) {
    return 'الباقي $amount';
  }

  @override
  String checkoutNoChangeKept(String amount) {
    return 'لا باقي (احتُفظ بـ $amount)';
  }

  @override
  String checkoutKeptFromRounding(String amount) {
    return 'احتُفظ بـ $amount من التقريب';
  }

  @override
  String checkoutStillDue(String usd, String lbp) {
    return 'المتبقي $usd · $lbp';
  }

  @override
  String checkoutSplitSummary(String card, String cash) {
    return 'بطاقة $card · نقداً $cash';
  }

  @override
  String checkoutReceivedLine(String amount) {
    return 'المستلم $amount';
  }

  @override
  String get checkoutCashReceived => 'المبلغ المستلم نقداً';

  @override
  String get checkoutEditPayment => 'تعديل الدفع';

  @override
  String get customerPickerConnect => 'ربط بزبون (اختياري)';

  @override
  String get customerPickerChange => 'تغيير';

  @override
  String get customerPickerConnectButton => 'ربط زبون';

  @override
  String get customerPickerTitle => 'اختر زبوناً';

  @override
  String get customerPickerAddNew => 'إضافة جديد';

  @override
  String get customerPickerSearchHint => 'ابحث بالاسم أو الهاتف...';

  @override
  String customerPickerLoadFailed(String error) {
    return 'تعذّر تحميل الزبائن: $error';
  }

  @override
  String get customerPickerNoneFound => 'لا يوجد زبائن';

  @override
  String get customerPickerCreate => 'إنشاء زبون جديد';

  @override
  String get customerPickerAddTitle => 'إضافة زبون';

  @override
  String get customerPickerName => 'الاسم *';

  @override
  String get customerPickerPhone => 'الهاتف (اختياري)';

  @override
  String get customerPickerInvalidPhone => 'أدخل رقم هاتف صحيح';

  @override
  String customerPickerMaxTags(int count) {
    return 'الحد $count';
  }

  @override
  String get customerPickerAddTag => '+ وسم';

  @override
  String get month1 => 'يناير';

  @override
  String get month2 => 'فبراير';

  @override
  String get month3 => 'مارس';

  @override
  String get month4 => 'أبريل';

  @override
  String get month5 => 'مايو';

  @override
  String get month6 => 'يونيو';

  @override
  String get month7 => 'يوليو';

  @override
  String get month8 => 'أغسطس';

  @override
  String get month9 => 'سبتمبر';

  @override
  String get month10 => 'أكتوبر';

  @override
  String get month11 => 'نوفمبر';

  @override
  String get month12 => 'ديسمبر';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get paymentCredit => 'دين';

  @override
  String get paymentUnknown => 'غير معروف';

  @override
  String get receiptTitle => 'الإيصال';

  @override
  String get receiptTitleComplete => 'تمّ البيع';

  @override
  String get receiptSaleCompleted => 'تمّت عملية البيع!';

  @override
  String get receiptBusinessFallback => 'المتجر';

  @override
  String get receiptOurStore => 'متجرنا';

  @override
  String get receiptSaleHeader => 'إيصال بيع';

  @override
  String receiptDateAt(String date, String time) {
    return '$date الساعة $time';
  }

  @override
  String get receiptItem => 'الصنف';

  @override
  String get receiptQty => 'الكمية';

  @override
  String get receiptPrice => 'السعر';

  @override
  String get receiptTotal => 'المجموع';

  @override
  String get receiptRefundsHeader => 'المرتجعات';

  @override
  String receiptRefundLine(String date, String time) {
    return 'مرتجع · $date $time';
  }

  @override
  String get receiptNetUsd => 'الصافي (دولار)';

  @override
  String get receiptNetLbp => 'الصافي (ليرة)';

  @override
  String get receiptNewSale => 'بيع جديد';

  @override
  String get salesHistoryTitle => 'سجل المبيعات';

  @override
  String get salesHistoryLoadFailed => 'تعذّر تحميل سجل المبيعات';

  @override
  String get salesHistoryEmpty => 'لا مبيعات بعد';

  @override
  String get salesHistoryEmptyHint => 'ستظهر المبيعات المكتملة هنا';

  @override
  String salesHistoryWas(String amount) {
    return 'كان $amount';
  }

  @override
  String get salesHistoryRefunded => 'مسترد';

  @override
  String get salesHistoryPartRefunded => 'مسترد جزئياً';

  @override
  String get refundTitle => 'إرجاع / استرداد';

  @override
  String get refundOverrideTitle => 'السماح بالإرجاع بعد انتهاء المدة؟';

  @override
  String get refundOverrideBody => 'سيُسجَّل هذا الاسترداد كاستثناء.';

  @override
  String get refundAllow => 'سماح';

  @override
  String get refundSaleNotOnPhone =>
      'هذا البيع غير موجود على هذا الهاتف بعد. حاول مجدداً بعد المزامنة.';

  @override
  String get refundAllRefunded => 'تم استرداد كل ما في هذا البيع.';

  @override
  String get refundCreditWarning =>
      'هذا البيع بالدين. لا تُرجع المال إلا إذا كان الزبون قد دفع.';

  @override
  String get refundOverrideOn =>
      'الاستثناء مفعّل: يمكن إرجاع الأصناف التي انتهت مدة إرجاعها.';

  @override
  String get refundPastPeriod => 'بعض الأصناف تجاوزت مدة الإرجاع.';

  @override
  String get refundPastPeriodAskOwner =>
      'بعض الأصناف تجاوزت مدة الإرجاع. اطلب من صاحب المتجر السماح باستثناء.';

  @override
  String get refundOverride => 'استثناء';

  @override
  String get refundItems => 'الأصناف';

  @override
  String get refundReasonOptional => 'السبب (اختياري)';

  @override
  String get refundMoneyBack => 'المبلغ المُعاد';

  @override
  String get refundNotReturnable => 'غير قابل للإرجاع';

  @override
  String refundReturnBy(String date) {
    return 'الإرجاع حتى $date';
  }

  @override
  String refundPeriodEnded(String date) {
    return 'انتهت مدة الإرجاع في $date';
  }

  @override
  String refundSold(String price, int count) {
    return '$price × $count مُباع';
  }

  @override
  String refundAlreadyReturned(int count) {
    return 'أُرجع $count سابقاً';
  }

  @override
  String get refundAllReturned => 'أُرجع الكل';

  @override
  String get refundRemoveOne => 'إزالة واحد';

  @override
  String get refundAddOne => 'إضافة واحد';

  @override
  String get refundProductDeleted => 'المنتج محذوف';

  @override
  String get refundBackToStock => 'إعادة إلى المخزون';

  @override
  String get refundNotRestocked => 'لم يُعَد إلى المخزون';

  @override
  String get refundReason => 'السبب';

  @override
  String refundRateAt(String rate) {
    return 'بسعر $rate ليرة للدولار';
  }

  @override
  String refundWhishInfo(String amount) {
    return 'أرسل $amount عبر Whish. التطبيق يسجّله فقط.';
  }

  @override
  String refundGive(String amount) {
    return 'أعطِ $amount';
  }

  @override
  String refundGiveAtRate(String amount, String rate) {
    return 'أعطِ $amount ($rate)';
  }

  @override
  String refundPlusAtRate(String amount, String rate) {
    return '+ $amount ($rate)';
  }

  @override
  String get refundUsdPart => 'الجزء بالدولار';

  @override
  String get refundMixedMissing => 'أدخل مبلغاً';

  @override
  String get refundMixedTooHigh => 'أكثر من مجموع الاسترداد';

  @override
  String get refundTotal => 'مجموع الاسترداد';

  @override
  String get refundReview => 'مراجعة الاسترداد';

  @override
  String get refundConfirm => 'تأكيد الاسترداد';

  @override
  String get refundPeriodOverridden => 'تم تجاوز مدة الإرجاع باستثناء';

  @override
  String get refundRecordedTitle => 'تم تسجيل الاسترداد';

  @override
  String get refundReceiptTitle => 'إيصال الاسترداد';

  @override
  String get refundClose => 'إغلاق';

  @override
  String get refundNotOnPhone => 'هذا الاسترداد غير موجود على هذا الهاتف.';

  @override
  String get refundRecorded => 'تم تسجيل الاسترداد';

  @override
  String get refundReceiptHeader => 'إيصال استرداد';

  @override
  String refundForSaleOf(String date) {
    return 'عن بيع $date';
  }

  @override
  String get refundUsd => 'الاسترداد (دولار)';

  @override
  String get refundLbp => 'الاسترداد (ليرة)';

  @override
  String refundReasonIs(String reason) {
    return 'السبب: $reason';
  }

  @override
  String refundMoneyCash(String amount) {
    return 'نقداً: $amount';
  }

  @override
  String refundMoneyWhish(String amount) {
    return 'Whish: $amount';
  }

  @override
  String get refundReasonChangedMind => 'غيّر رأيه';

  @override
  String get refundReasonDamaged => 'تالف / معطّل';

  @override
  String get refundReasonWrongItem => 'صنف خاطئ';

  @override
  String get refundReasonExpired => 'منتهي الصلاحية';

  @override
  String get refundReasonOther => 'أخرى';

  @override
  String get whatsappShare => 'مشاركة عبر واتساب';

  @override
  String get whatsappOpening => 'جارٍ فتح واتساب…';

  @override
  String get whatsappOpenFailed => 'تعذّر فتح واتساب — هل هو مثبّت؟';

  @override
  String whatsappReceiptFrom(String business) {
    return '🧾 *إيصال من $business*';
  }

  @override
  String whatsappTotal(String usd, String lbp) {
    return '💵 *المجموع: $usd*  ($lbp)';
  }

  @override
  String whatsappPayment(String type) {
    return '💳 الدفع: $type';
  }

  @override
  String get whatsappThanks => 'شكراً لشرائك! 🙏';

  @override
  String whatsappRefundFrom(String business) {
    return '↩️ *استرداد من $business*';
  }

  @override
  String whatsappForPurchase(String date) {
    return 'عن مشترياتك بتاريخ $date';
  }

  @override
  String whatsappRefunded(String usd) {
    return '💵 *المبلغ المسترد: $usd*';
  }

  @override
  String whatsappMoneyBack(String money) {
    return '💳 المبلغ المُعاد: $money';
  }

  @override
  String whatsappReason(String reason) {
    return '📝 السبب: $reason';
  }

  @override
  String get whatsappSeeYou => 'نأمل أن نراك مجدداً! 🙏';

  @override
  String get inventoryTitle => 'المخزون';

  @override
  String inventoryActiveCount(int count) {
    return '$count نشط';
  }

  @override
  String get inventoryWarehouseLabel => 'المستودع: ';

  @override
  String get inventoryAllLocations => 'كل الفروع';

  @override
  String get inventoryAddPill => '+ إضافة';

  @override
  String get inventoryComingSoon => 'قريباً';

  @override
  String get inventoryTotalItems => 'إجمالي الأصناف:';

  @override
  String get inventoryLowStock => 'مخزون منخفض:';

  @override
  String get inventoryLoadFailed => 'تعذّر تحميل المنتجات';

  @override
  String inventoryNoMatch(String query) {
    return 'لا منتجات تطابق \"$query\"';
  }

  @override
  String inventoryNoProductsIn(String location) {
    return 'لا منتجات في $location';
  }

  @override
  String get inventoryEmptyHintEditor =>
      'اضغط + لإضافة منتج، أو انقل بضاعة من فرع آخر';

  @override
  String get inventoryEmptyHintViewer => 'لا شيء لعرضه هنا بعد';

  @override
  String inventorySearchHint(String location) {
    return 'ابحث عن منتجات في $location...';
  }

  @override
  String get inventoryCancelSelection => 'إلغاء التحديد';

  @override
  String inventorySelected(int count) {
    return '$count محدّد';
  }

  @override
  String get inventoryTransfer => 'نقل';

  @override
  String get inventoryRestock => 'إعادة تعبئة';

  @override
  String get inventoryOutOfStock => 'نفد المخزون';

  @override
  String get inventoryOutOfStockBadge => 'نفد المخزون';

  @override
  String inventoryThresholdReached(int threshold) {
    return 'بلغ الحد الأدنى (≤ $threshold)';
  }

  @override
  String inventoryLowBadge(int count) {
    return 'منخفض ($count)';
  }

  @override
  String inventoryHighBadge(int count) {
    return 'جيد ($count)';
  }

  @override
  String get inventoryInStock => 'في المخزون';

  @override
  String get inventoryAdjustStock => 'تعديل المخزون';

  @override
  String get productAddTitle => 'إضافة منتج';

  @override
  String get productTitle => 'المنتج';

  @override
  String get productMoveLocation => 'نقل إلى فرع آخر';

  @override
  String get productDeleteTooltip => 'حذف المنتج';

  @override
  String get productName => 'اسم المنتج *';

  @override
  String get productSku => 'SKU';

  @override
  String get productCategory => 'الفئة';

  @override
  String get productCreateCategory => '+ إنشاء فئة جديدة';

  @override
  String get productNewCategory => 'اسم الفئة الجديدة';

  @override
  String get productNewCategoryHint => 'مثلاً: سناكات، مشروبات';

  @override
  String get productPricingHeader => 'التسعير (دولار)';

  @override
  String get productCostPrice => 'سعر الكلفة *';

  @override
  String get productSellPrice => 'سعر البيع *';

  @override
  String get productStockHeader => 'المخزون';

  @override
  String get productQuantity => 'الكمية *';

  @override
  String get productQuantityHelper =>
      'استخدم تعديل المخزون (في الأعلى) للتغيير';

  @override
  String get productLowStockThreshold => 'حد المخزون المنخفض';

  @override
  String get productReturnsHeader => 'الإرجاع';

  @override
  String get productReturnDays => 'مدة الإرجاع (أيام)';

  @override
  String get productReturnDaysHelper =>
      'اتركه فارغاً لـ 14 يوماً. 0 = لا يُرجَع.';

  @override
  String get productUpdate => 'تحديث المنتج';

  @override
  String get productRequired => 'هذا الحقل مطلوب';

  @override
  String get productInvalidNumber => 'أدخل رقماً صحيحاً غير سالب';

  @override
  String get productInvalidWholeNumber => 'أدخل عدداً صحيحاً غير سالب';

  @override
  String get productInvalidReturnDays => 'أدخل من 0 إلى 3650 يوماً';

  @override
  String get productNoBusiness =>
      'لم يُعثر على متجر. يرجى تسجيل الدخول مجدداً.';

  @override
  String get productUpdated => 'تم تحديث المنتج';

  @override
  String get productAdded => 'تمت إضافة المنتج';

  @override
  String get productDeleteTitle => 'حذف المنتج';

  @override
  String get productDeleteBody => 'حذف هذا المنتج؟ لا يمكن التراجع عن ذلك.';

  @override
  String get productDeleted => 'تم حذف المنتج';

  @override
  String get stockAdjustTitle => 'تعديل المخزون';

  @override
  String get stockAdjustCurrent => 'الحالي';

  @override
  String get stockAdjustNew => 'الجديد';

  @override
  String get stockAdjustNoChange => 'بلا تغيير';

  @override
  String stockAdjustConfirm(String delta) {
    return 'تأكيد ($delta)';
  }

  @override
  String get stockAdjustBelowZero => 'لا يمكن أن يقل المخزون عن صفر';

  @override
  String stockAdjustUpdated(int from, int to) {
    return 'تم تحديث المخزون: $from ← $to';
  }

  @override
  String get locationSwitchTitle => 'تبديل الفرع؟';

  @override
  String get locationSwitchBody =>
      'في سلتك أصناف من الفرع الحالي. التبديل سيُفرغ السلة.';

  @override
  String get locationSwitchConfirm => 'تبديل وإفراغ';

  @override
  String get locationSwitchSelect => 'اختر الفرع';

  @override
  String get locationSwitchSubtitle => 'بدّل عرض المخزون أو وزّع الأصناف';

  @override
  String get locationSwitchTransfer => 'نقل البضاعة بين الفروع';

  @override
  String get locationSwitchNone => 'لا توجد فروع بعد';

  @override
  String get locationSwitchManage => 'إدارة';

  @override
  String get locationSwitchAdd => 'إضافة مستودع / فرع جديد';

  @override
  String get locationSwitchPrimary => 'رئيسي';

  @override
  String locationSwitchLowStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف مخزونه منخفض',
      many: '$count صنفًا مخزونه منخفض',
      few: '$count أصناف مخزونها منخفض',
      two: 'صنفان مخزونهما منخفض',
      one: 'صنف واحد مخزونه منخفض',
    );
    return '$_temp0';
  }

  @override
  String get locationSwitchNoStock => 'لا مخزون بعد';

  @override
  String get locationSwitchHealthy => 'مستوى المخزون جيد';

  @override
  String locationSwitchProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String locationSwitchUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة',
      many: '$count وحدة',
      few: '$count وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get locationFormFacilitySoon => 'نوع المنشأة — قريباً';

  @override
  String get locationFormMapSoon => 'الموقع على الخريطة — قريباً';

  @override
  String get locationFormAddressSoon => 'العنوان والتواصل — قريباً';

  @override
  String get locationFormStaffAccess => 'صلاحيات الموظفين';

  @override
  String locationFormUnitsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة',
      many: '$count وحدة',
      few: '$count وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get locationAddTitle => 'إضافة مستودع / فرع';

  @override
  String get locationAddSubtitle => 'إعداد الفرع';

  @override
  String get locationAddAdminOnly => 'فقط المالك أو المسؤول يمكنه إضافة فروع.';

  @override
  String get locationAddGeneral => 'معلومات عامة';

  @override
  String get locationAddRequired => 'مطلوب';

  @override
  String get locationAddName => 'اسم الفرع';

  @override
  String get locationAddNameHint => 'مثلاً: مستودع الشمال، فرع المول';

  @override
  String get locationAddSystemId => 'رقم النظام التلقائي';

  @override
  String get locationAddFacilityType => 'نوع المنشأة';

  @override
  String get locationAddTypeHub => 'مركز رئيسي';

  @override
  String get locationAddTypeHubSub => 'المستودع الرئيسي';

  @override
  String get locationAddTypeKiosk => 'كشك بيع';

  @override
  String get locationAddTypeKioskSub => 'واجهة محل / مول';

  @override
  String get locationAddTypeFarm => 'منحل';

  @override
  String get locationAddTypeFarmSub => 'حصاد وكميات كبيرة';

  @override
  String get locationAddTypeFulfillment => 'تجهيز الطلبات';

  @override
  String get locationAddTypeFulfillmentSub => 'مركز التجارة الإلكترونية';

  @override
  String get locationAddAddressSection => 'العنوان ومسؤول الفرع';

  @override
  String get locationAddPinOnMap => 'تحديد على الخريطة';

  @override
  String get locationAddStreet => 'عنوان الشارع';

  @override
  String get locationAddStreetHint => 'رقم المبنى، اسم الشارع، المنطقة';

  @override
  String get locationAddCity => 'المدينة / البلدية';

  @override
  String get locationAddCityHint => 'مثلاً: بيروت';

  @override
  String get locationAddPostal => 'الرمز البريدي';

  @override
  String get locationAddPostalHint => 'مثلاً: 11564';

  @override
  String get locationAddManager => 'المدير المسؤول / جهة التواصل';

  @override
  String get locationAddManagerHint => 'الاسم الكامل للمدير';

  @override
  String get locationAddPhone => 'رقم الهاتف';

  @override
  String get locationAddSettings => 'إعدادات المخزون ونقطة البيع';

  @override
  String get locationAddPos => 'تفعيل نقطة البيع';

  @override
  String get locationAddPosSub => 'السماح بالبيع والدفع مباشرة من هذا الفرع';

  @override
  String get locationAddThreshold => 'حد تنبيه المخزون المنخفض';

  @override
  String get locationAddThresholdSub =>
      'إظهار شارات تنبيه عندما ينخفض المخزون عن';

  @override
  String get locationAddPrimary => 'تعيين كمستودع رئيسي';

  @override
  String get locationAddPrimarySub =>
      'المشتريات الجديدة تذهب إلى هذا المستودع ما لم يُختر غيره';

  @override
  String get locationAddNextStep => 'الخطوة التالية: توزيع المنتجات';

  @override
  String locationAddNextStepBody(String location) {
    return 'بعد الحفظ، يمكنك فوراً نقل منتجات من $location.';
  }

  @override
  String get locationAddAnotherLocation => 'فرع آخر';

  @override
  String get locationAddSave => 'حفظ وإضافة الفرع';

  @override
  String get locationAddDiscardBack => 'تجاهل والرجوع';

  @override
  String locationAddAccessFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تم إنشاء الفرع، لكن تعذّر حفظ $count إعداد من صلاحيات الموظفين. اضبطها من إدارة الفروع.',
      many:
          'تم إنشاء الفرع، لكن تعذّر حفظ $count إعدادًا من صلاحيات الموظفين. اضبطها من إدارة الفروع.',
      few:
          'تم إنشاء الفرع، لكن تعذّر حفظ $count إعدادات من صلاحيات الموظفين. اضبطها من إدارة الفروع.',
      two:
          'تم إنشاء الفرع، لكن تعذّر حفظ إعدادين من صلاحيات الموظفين. اضبطهما من إدارة الفروع.',
      one:
          'تم إنشاء الفرع، لكن تعذّر حفظ إعداد واحد من صلاحيات الموظفين. اضبطه من إدارة الفروع.',
    );
    return '$_temp0';
  }

  @override
  String locationAddCreated(String name) {
    return 'تم إنشاء \"$name\"';
  }

  @override
  String get locationAddCreatedBody =>
      'الفرع فارغ حالياً. يمكنك التبديل إليه، أو نقل بضاعة إليه من فرع آخر.';

  @override
  String get locationAddDone => 'تم';

  @override
  String get locationAddTransferIn => 'نقل بضاعة إليه';

  @override
  String get locationAddSwitchTo => 'التبديل إليه';

  @override
  String get locationAddDiscardTitle => 'تجاهل هذا الفرع؟';

  @override
  String get locationAddDiscardBody => 'سيضيع ما كتبته.';

  @override
  String get locationAddKeepEditing => 'متابعة التعديل';

  @override
  String get locationAddDiscard => 'تجاهل';

  @override
  String get locationNameRequired => 'الاسم مطلوب';

  @override
  String get locationNameTooLong => 'اجعل الاسم أقل من 40 حرفاً';

  @override
  String get locationNameDuplicate => 'يوجد فرع بهذا الاسم مسبقاً';

  @override
  String get locationArchivePrimary => 'لا يمكن أرشفة الفرع الرئيسي.';

  @override
  String get locationArchiveLast => 'لا يمكنك أرشفة آخر فرع نشط لديك.';

  @override
  String locationArchiveAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لا يمكن الأرشفة وما زالت فيه $count وحدة. انقل البضاعة المتبقية أولاً.',
      many:
          'لا يمكن الأرشفة وما زالت فيه $count وحدة. انقل البضاعة المتبقية أولاً.',
      few:
          'لا يمكن الأرشفة وما زالت فيه $count وحدات. انقل البضاعة المتبقية أولاً.',
      two: 'لا يمكن الأرشفة وما زالت فيه وحدتان. انقل البضاعة المتبقية أولاً.',
      one:
          'لا يمكن الأرشفة وما زالت فيه وحدة واحدة. انقل البضاعة المتبقية أولاً.',
    );
    return '$_temp0';
  }

  @override
  String get locationEditTitle => 'تعديل الفرع';

  @override
  String get locationEditSubtitle => 'إعدادات المستودع';

  @override
  String get locationEditGone => 'هذا الفرع لم يعد متاحاً.';

  @override
  String get locationEditRenamed => 'تمت إعادة تسمية الفرع';

  @override
  String locationEditArchiveTitle(String name) {
    return 'أرشفة \"$name\"؟';
  }

  @override
  String get locationEditArchiveBody =>
      'سيختفي من نقطة البيع وقائمة الفروع وعمليات النقل. تبقى المبيعات السابقة والسجل محفوظة، ويمكنك استعادته لاحقاً من الإدارة.';

  @override
  String get locationEditArchive => 'أرشفة';

  @override
  String locationEditArchived(String name) {
    return 'تمت أرشفة \"$name\"';
  }

  @override
  String locationEditTotalUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة إجمالاً',
      many: '$count وحدة إجمالاً',
      few: '$count وحدات إجمالاً',
      two: 'وحدتان إجمالاً',
      one: 'وحدة واحدة إجمالاً',
    );
    return '$_temp0';
  }

  @override
  String get locationEditNeedsAttention => 'يحتاج انتباهاً';

  @override
  String locationEditAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تنبيهًا',
      many: '$count تنبيهًا',
      few: '$count تنبيهات',
      two: 'تنبيهان',
      one: 'تنبيه واحد',
    );
    return '$_temp0';
  }

  @override
  String get locationEditProfile => 'بيانات الفرع';

  @override
  String get locationEditQuickRename => 'إعادة تسمية سريعة';

  @override
  String get locationEditNameLabel => 'اسم المستودع / الفرع';

  @override
  String get locationEditNameHint => 'اسم الفرع';

  @override
  String get locationEditType => 'النوع';

  @override
  String get locationEditCode => 'رمز التعريف';

  @override
  String get locationEditAddress => 'العنوان والعمليات';

  @override
  String get locationEditStorage => 'تفاصيل مكان التخزين';

  @override
  String get locationEditStorageHint => 'العنوان، الممر، القسم...';

  @override
  String get locationEditOpsManager => 'مدير العمليات';

  @override
  String get locationEditOpsManagerHint => 'اسم المدير ورقم هاتفه';

  @override
  String get locationEditRules => 'قواعد المخزون والتنبيهات';

  @override
  String get locationEditDefaultAlert => 'تنبيه المخزون المنخفض الافتراضي';

  @override
  String get locationEditDefaultAlertSub =>
      'يُظهر شارة إعادة الطلب على المنتجات';

  @override
  String get locationEditPosTerminal => 'نقطة بيع نشطة';

  @override
  String get locationEditPosTerminalSub => 'تفعيل الدفع المباشر في هذه المنشأة';

  @override
  String get locationEditRestock => 'إشعارات إعادة التعبئة';

  @override
  String get locationEditRestockSub =>
      'إرسال إشعارات عندما تنخفض الأصناف عن الحد';

  @override
  String get locationEditGovernance => 'إدارة الفرع';

  @override
  String get locationEditArchiveHeader => 'إيقاف الفرع أو أرشفته';

  @override
  String get locationEditArchiveHint =>
      'الأرشفة تُخفي هذا الفرع من نقطة البيع وعمليات النقل. يبقى السجل محفوظاً ويمكنك استعادته من الإدارة.';

  @override
  String get locationEditTransferFirst => 'انقل البضاعة أولاً';

  @override
  String get locationEditArchiveButton => 'أرشفة الفرع';

  @override
  String get locationEditSave => 'حفظ التغييرات';

  @override
  String locationEditTransferOut(String name) {
    return 'نقل البضاعة من $name';
  }

  @override
  String get locationManageTitle => 'إدارة الفروع';

  @override
  String get locationManageSubtitle => 'المستودعات والفروع';

  @override
  String get locationManageAdminOnly =>
      'فقط المالك أو المسؤول يمكنه إدارة الفروع.';

  @override
  String get locationManageArchived => 'مؤرشفة';

  @override
  String get locationManageRestore => 'استعادة';

  @override
  String locationManageRestored(String name) {
    return 'تمت استعادة \"$name\"';
  }

  @override
  String get inventoryAccessNeedsPos =>
      'البيع يحتاج أيضاً صلاحية \"استخدام نقطة البيع\"';

  @override
  String get inventoryAccessNeedsEdit =>
      'التعديل يحتاج أيضاً صلاحية \"تعديل المخزون\"';

  @override
  String get inventoryAccessNeedsView =>
      'العرض يحتاج صلاحية \"عرض المخزون\" أو \"استخدام نقطة البيع\" أو \"عرض لوحة التحكم\"';

  @override
  String inventoryAccessNote(String extra) {
    return 'المالكون والمسؤولون لديهم صلاحية كاملة دائماً. بيع = استخدام نقطة البيع، عرض = رؤية المخزون والمبيعات، تعديل = تغيير المخزون والأسعار ونقل البضاعة. $extra';
  }

  @override
  String get inventoryAccessSell => 'بيع';

  @override
  String get inventoryAccessView => 'عرض';

  @override
  String get inventoryAccessEdit => 'تعديل';

  @override
  String get inventoryAccessOffline => 'اتصل بالإنترنت لتحميل قائمة الموظفين.';

  @override
  String get inventoryAccessNoStaff =>
      'لا موظفين نشطين بعد. ادعُ موظفين من إدارة الموظفين، ثم اختر صلاحياتهم هنا.';

  @override
  String get inventoryAccessStaffMember => 'موظف';

  @override
  String get inventoryAccessSavesInstantly => 'تُحفظ التغييرات فوراً.';

  @override
  String get inventoryAccessDraft =>
      'تُطبَّق عند الحفظ. اترك الجميع دون صلاحية ليبقى الفرع خاصاً بالمالكين والمسؤولين.';

  @override
  String get inventoryAccessNoLocations => 'لا فروع بعد.';

  @override
  String get transferTitle => 'نقل البضاعة';

  @override
  String get transferBatch => 'دفعة #—';

  @override
  String get transferSubtitle => 'انقل المخزون بين الفروع النشطة';

  @override
  String get transferNotEnough =>
      'تحتاج إلى فرعين على الأقل يحق لك تعديلهما قبل أن تتمكن من نقل البضاعة.';

  @override
  String get transferNoMoreProducts => 'لا منتجات أخرى فيها مخزون في هذا الفرع';

  @override
  String transferUnitsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة متاحة',
      many: '$count وحدة متاحة',
      few: '$count وحدات متاحة',
      two: 'وحدتان متاحتان',
      one: 'وحدة واحدة متاحة',
    );
    return '$_temp0';
  }

  @override
  String transferDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم نقل $count وحدة',
      many: 'تم نقل $count وحدة',
      few: 'تم نقل $count وحدات',
      two: 'تم نقل وحدتين',
      one: 'تم نقل وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get transferFrom => 'الفرع المصدر (من)';

  @override
  String get transferTo => 'الوجهة (إلى)';

  @override
  String transferLowBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تنبيه مخزون منخفض ($count صنفًا)',
      many: 'تنبيه مخزون منخفض ($count صنفًا)',
      few: 'تنبيه مخزون منخفض ($count أصناف)',
      two: 'تنبيه مخزون منخفض (صنفان)',
      one: 'تنبيه مخزون منخفض (صنف واحد)',
    );
    return '$_temp0';
  }

  @override
  String transferUnitsInStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة في المخزون',
      many: '$count وحدة في المخزون',
      few: '$count وحدات في المخزون',
      two: 'وحدتان في المخزون',
      one: 'وحدة واحدة في المخزون',
    );
    return '$_temp0';
  }

  @override
  String get transferSelectLocation => 'اختر الفرع';

  @override
  String get transferPrimary => 'رئيسي';

  @override
  String transferProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجًا',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String transferUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة',
      many: '$count وحدة',
      few: '$count وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String transferUnitsLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة (منخفض)',
      many: '$count وحدة (منخفض)',
      few: '$count وحدات (منخفض)',
      two: 'وحدتان (منخفض)',
      one: 'وحدة واحدة (منخفض)',
    );
    return '$_temp0';
  }

  @override
  String get transferSelectProduct => 'اختر المنتج المراد نقله';

  @override
  String get transferAddMore => '+ إضافة أصناف أخرى';

  @override
  String get transferTapToChoose => 'اضغط لاختيار منتج';

  @override
  String transferPerUnit(String price) {
    return '$price / وحدة';
  }

  @override
  String transferAt(String location) {
    return 'في $location: ';
  }

  @override
  String get transferChange => 'تغيير';

  @override
  String get transferRemove => 'إزالة';

  @override
  String get transferQuantity => 'الكمية المنقولة';

  @override
  String get transferPresets => 'اختصارات:';

  @override
  String transferMax(int count) {
    return 'الحد الأقصى ($count)';
  }

  @override
  String get transferProjected => 'المخزون المتوقع بعد النقل';

  @override
  String get transferResolved => 'تم حل نقص المخزون';

  @override
  String get transferStillHealthy => 'لا يزال جيداً';

  @override
  String get transferOptimal => 'مثالي (جيد)';

  @override
  String transferItemsLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنفًا منخفضًا',
      many: '$count صنفًا منخفضًا',
      few: '$count أصناف منخفضة',
      two: 'صنفان منخفضان',
      one: 'صنف واحد منخفض',
    );
    return '$_temp0';
  }

  @override
  String get transferReason => 'سبب النقل والإرسال';

  @override
  String get transferInstant => 'نقل فوري';

  @override
  String get transferInstantSub => 'تحديث المخزون فوراً';

  @override
  String get transferInTransit => 'إرسال قيد التوصيل';

  @override
  String get transferInTransitSub => 'يتطلب تأكيد الوصول';

  @override
  String get transferNoteHint =>
      'أضف ملاحظة للنقل (مثلاً: السائق: أحمد، الشاحنة رقم 2)...';

  @override
  String get transferConfirm => 'تأكيد النقل';

  @override
  String transferConfirmUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تأكيد النقل ($count وحدة)',
      many: 'تأكيد النقل ($count وحدة)',
      few: 'تأكيد النقل ($count وحدات)',
      two: 'تأكيد النقل (وحدتان)',
      one: 'تأكيد النقل (وحدة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get transferCancel => 'إلغاء والعودة إلى المخزون';

  @override
  String get commonSearch => 'بحث...';

  @override
  String get periodAllTime => 'كل الوقت';

  @override
  String get periodThisWeek => 'هذا الأسبوع';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodLastMonth => 'الشهر الماضي';

  @override
  String get periodCustom => 'مخصص';

  @override
  String get customersTabOverview => 'نظرة عامة';

  @override
  String customersTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زبونًا في المجموع',
      many: '$count زبونًا في المجموع',
      few: '$count زبائن في المجموع',
      two: 'زبونان في المجموع',
      one: 'زبون واحد في المجموع',
    );
    return '$_temp0';
  }

  @override
  String get customersLoadFailed => 'تعذّر تحميل الزبائن';

  @override
  String customersNoMatch(String query) {
    return 'لا يوجد زبائن يطابقون \"$query\"';
  }

  @override
  String get customersEmpty => 'لا يوجد زبائن بعد';

  @override
  String get customersEmptyHint => 'اضغط + لإضافة أول زبون';

  @override
  String customersOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String get crmLoadFailed => 'تعذّر تحميل بيانات النظرة العامة';

  @override
  String get crmRevenue => 'الإيرادات عبر الوقت';

  @override
  String get crmNoSales => 'لا مبيعات في هذه الفترة';

  @override
  String get crmTopProducts => 'المنتجات الأكثر مبيعاً';

  @override
  String get crmNoProductsSold => 'لم يُبَع أي منتج في هذه الفترة';

  @override
  String get crmAverageOrder => 'متوسط قيمة الطلب';

  @override
  String get crmOrdersPerPeriod => 'الطلبات لكل فترة';

  @override
  String get crmNoOrders => 'لا طلبات في هذه الفترة';

  @override
  String crmOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String get crmNewCustomers => 'الزبائن الجدد';

  @override
  String get crmNoNewCustomers => 'لا زبائن جدد في هذه الفترة';

  @override
  String crmCustomers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زبونًا',
      many: '$count زبونًا',
      few: '$count زبائن',
      two: 'زبونان',
      one: 'زبون واحد',
    );
    return '$_temp0';
  }

  @override
  String get customerDetailTitle => 'الزبون';

  @override
  String get customerDetailEditProfile => 'تعديل الملف';

  @override
  String get customerDetailAllTimeOrders => 'كل الطلبات';

  @override
  String customerDetailTotal(int count) {
    return '$count في المجموع';
  }

  @override
  String get customerDetailFavorite => 'المنتج المفضل';

  @override
  String get customerDetailFavoriteFailed => 'تعذّر تحميل المنتج المفضل';

  @override
  String get customerDetailNoOrdersYet => 'لا طلبات مسجلة بعد';

  @override
  String customerDetailUnitsBought(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم شراء $count وحدة في المجموع',
      many: 'تم شراء $count وحدة في المجموع',
      few: 'تم شراء $count وحدات في المجموع',
      two: 'تم شراء وحدتين في المجموع',
      one: 'تم شراء وحدة واحدة في المجموع',
    );
    return '$_temp0';
  }

  @override
  String get customerDetailHistory => 'سجل الطلبات';

  @override
  String customerDetailHistoryFailed(String error) {
    return 'تعذّر تحميل سجل الطلبات: $error';
  }

  @override
  String get customerDetailNoPastOrders => 'لا توجد طلبات سابقة';

  @override
  String get customerDetailNoPhone => 'لا يوجد رقم هاتف صالح لهذا الزبون';

  @override
  String get customerDetailTags => 'الوسوم';

  @override
  String customerDetailRemoveTagFailed(String error) {
    return 'تعذّرت إزالة الوسم: $error';
  }

  @override
  String customerDetailMaxTags(int count) {
    return '$count وسوم كحد أقصى';
  }

  @override
  String get customerFormRequired => 'هذا الحقل مطلوب';

  @override
  String get customerFormUpdated => 'تم تحديث الزبون';

  @override
  String get customerFormAdded => 'تمت إضافة الزبون';

  @override
  String get customerFormDeleteTitle => 'حذف الزبون';

  @override
  String customerFormDeleteBody(String name) {
    return 'حذف \"$name\"؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get customerFormDeleted => 'تم حذف الزبون';

  @override
  String get customerFormEditTitle => 'تعديل الزبون';

  @override
  String get customerFormDeleteTooltip => 'حذف الزبون';

  @override
  String get customerFormName => 'اسم الزبون *';

  @override
  String get customerFormPhone => 'الهاتف (اختياري)';

  @override
  String get customerFormUpdate => 'تحديث الزبون';

  @override
  String get tagPickerTitle => 'إضافة وسم';

  @override
  String tagPickerAddFailed(String error) {
    return 'تعذّرت إضافة الوسم: $error';
  }

  @override
  String get tagPickerEmpty => 'لا وسوم بعد';

  @override
  String get tagPickerEmptyHint =>
      'أنشئ أول وسم في الأسفل، أو أدِر الوسوم من الإعدادات';

  @override
  String get tagPickerAllAttached => 'كل الوسوم مضافة لهذا الزبون مسبقاً';

  @override
  String get tagPickerOrCreate => 'أو أنشئ وسماً جديداً';

  @override
  String get tagPickerHint => 'مثلاً: VIP، جملة…';

  @override
  String get tagPickerCreate => 'إنشاء وإضافة';

  @override
  String get permissionViewDashboard => 'عرض لوحة التحكم';

  @override
  String get permissionViewCrmOverview => 'عرض نظرة الزبائن العامة';

  @override
  String get permissionManageCustomers => 'إدارة الزبائن';

  @override
  String get permissionManageCustomersDetailed =>
      'إدارة الزبائن (عرض/تعديل الملفات، الوسوم، واتساب)';

  @override
  String get permissionViewInventory => 'عرض المخزون';

  @override
  String get permissionEditInventory => 'تعديل المخزون';

  @override
  String get permissionEditInventoryDetailed =>
      'تعديل المخزون (إضافة/تعديل/حذف المنتجات، تعديل الكمية)';

  @override
  String get permissionUsePos => 'استخدام نقطة البيع';

  @override
  String get permissionUsePosDetailed => 'استخدام نقطة البيع (البيع والدفع)';

  @override
  String get permissionProcessRefunds => 'إجراء الإرجاع والاسترداد';

  @override
  String get permissionProcessRefundsDetailed =>
      'إجراء الإرجاع والاسترداد (إرجاع الأصناف وردّ المال)';

  @override
  String get permissionManageExpenses => 'إدارة المصاريف';

  @override
  String get staffStatusInvited => 'تمت الدعوة';

  @override
  String get staffStatusAwaiting => 'بانتظار الموافقة';

  @override
  String get staffStatusAccepted => 'مقبول';

  @override
  String get staffStatusActive => 'نشط';

  @override
  String get staffStatusDeclined => 'مرفوض';

  @override
  String get staffStatusInactive => 'غير نشط';

  @override
  String get staffTabMembers => 'الموظفون';

  @override
  String get staffTabInvitations => 'الدعوات';

  @override
  String get staffMembersLoadFailed => 'تعذّر تحميل الموظفين';

  @override
  String get staffMembersEmpty => 'لا يوجد موظفون نشطون';

  @override
  String get staffAddButton => 'إضافة موظف';

  @override
  String get staffMemberFallback => 'موظف';

  @override
  String staffMemberSummary(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صلاحية • $status',
      many: '$count صلاحية • $status',
      few: '$count صلاحيات • $status',
      two: 'صلاحيتان • $status',
      one: 'صلاحية واحدة • $status',
    );
    return '$_temp0';
  }

  @override
  String get staffInvitationsLoadFailed => 'تعذّر تحميل الدعوات';

  @override
  String get staffInvitationsEmpty => 'لا توجد دعوات موظفين';

  @override
  String get staffDecline => 'رفض';

  @override
  String get staffAccept => 'قبول';

  @override
  String staffAcceptFailed(String error) {
    return 'تعذّر القبول: $error';
  }

  @override
  String get staffDeclineTitle => 'رفض الطلب؟';

  @override
  String get staffDeclineBody => 'هل أنت متأكد أنك تريد رفض هذا الموظف؟';

  @override
  String staffDeclineFailed(String error) {
    return 'تعذّر الرفض: $error';
  }

  @override
  String get staffCancelTitle => 'إلغاء الدعوة؟';

  @override
  String get staffCancelBody => 'هل أنت متأكد أنك تريد إلغاء هذه الدعوة؟';

  @override
  String get staffCancelKeep => 'إبقاء';

  @override
  String get staffCancelConfirm => 'إلغاء الدعوة';

  @override
  String get staffCancelled => 'تم إلغاء الدعوة.';

  @override
  String staffCancelFailed(String error) {
    return 'تعذّر الإلغاء: $error';
  }

  @override
  String get staffAddEmailRequired => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get staffAddEmailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get staffAddEmailTaken => 'لهذا البريد دعوة معلّقة أو مقبولة مسبقاً.';

  @override
  String staffAddSent(String email) {
    return 'تم إرسال الدعوة إلى $email';
  }

  @override
  String get staffAddWho => 'من تريد أن تدعو؟';

  @override
  String get staffAddWhoHint =>
      'أدخل البريد الإلكتروني الذي سيستخدمه لتسجيل الدخول.';

  @override
  String get staffAddEmailLabel => 'البريد الإلكتروني';

  @override
  String get staffAddSetPermissions => 'تحديد الصلاحيات';

  @override
  String get staffAddSetPermissionsHint =>
      'اختر ما يمكن لهذا الموظف الوصول إليه.';

  @override
  String get staffAddReview => 'مراجعة الدعوة';

  @override
  String get staffAddPermissions => 'الصلاحيات';

  @override
  String staffAddGranted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم منح $count صلاحية',
      many: 'تم منح $count صلاحية',
      few: 'تم منح $count صلاحيات',
      two: 'تم منح صلاحيتين',
      one: 'تم منح صلاحية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get staffAddBack => 'رجوع';

  @override
  String get staffAddNext => 'التالي';

  @override
  String get staffAddFinish => 'إنهاء';

  @override
  String get staffEditSaved => 'تم تحديث الصلاحيات بنجاح.';

  @override
  String staffEditSaveFailed(String error) {
    return 'تعذّر التحديث: $error';
  }

  @override
  String get staffEditDeactivate => 'إيقاف';

  @override
  String get staffEditReactivate => 'إعادة تفعيل';

  @override
  String get staffEditDeactivateTitle => 'إيقاف الموظف؟';

  @override
  String get staffEditReactivateTitle => 'إعادة تفعيل الموظف؟';

  @override
  String get staffEditDeactivateBody =>
      'هل أنت متأكد أنك تريد إيقاف هذا الموظف؟';

  @override
  String get staffEditReactivateBody =>
      'هل أنت متأكد أنك تريد إعادة تفعيل هذا الموظف؟';

  @override
  String staffEditNowStatus(String status) {
    return 'أصبحت حالة الموظف: $status.';
  }

  @override
  String staffEditStatusFailed(String error) {
    return 'تعذّر تحديث الحالة: $error';
  }

  @override
  String get staffEditPermissions => 'تعديل الصلاحيات';

  @override
  String get staffEditLocationAccess => 'الوصول إلى الفروع';

  @override
  String get staffEditSave => 'حفظ الصلاحيات';

  @override
  String get expenseLoadFailed => 'تعذّر تحميل المصاريف';

  @override
  String get expenseEmpty => 'لا مصاريف بعد';

  @override
  String get expenseEmptyHint => 'اضغط + لإضافة أول مصروف';

  @override
  String expenseRecurringSection(int count) {
    return 'مصاريف شهرية دورية ($count)';
  }

  @override
  String expenseOneOffSection(int count) {
    return 'مصاريف لمرة واحدة ($count)';
  }

  @override
  String get expenseAddTooltip => 'إضافة مصروف';

  @override
  String get expenseMonthly => 'شهري';

  @override
  String get expenseOneOff => 'لمرة واحدة';

  @override
  String get expenseInvalidAmount => 'أدخل رقماً موجباً صحيحاً';

  @override
  String get expenseUpdated => 'تم تحديث المصروف';

  @override
  String get expenseAdded => 'تمت إضافة المصروف';

  @override
  String get expenseDeleteTitle => 'حذف المصروف';

  @override
  String get expenseDeleteBody => 'حذف هذا المصروف؟ لا يمكن التراجع عن ذلك.';

  @override
  String get expenseDeleted => 'تم حذف المصروف';

  @override
  String get expenseEditTitle => 'تعديل المصروف';

  @override
  String get expenseAddTitle => 'إضافة مصروف';

  @override
  String get expenseDeleteTooltip => 'حذف المصروف';

  @override
  String get expenseLabel => 'اسم المصروف *';

  @override
  String get expenseLabelHint => 'مثلاً: إيجار المحل، راتب موظف - علي';

  @override
  String get expenseAmount => 'المبلغ (دولار) *';

  @override
  String get expenseRecurringQuestion => 'مصروف شهري دوري؟';

  @override
  String get expenseRecurringHint =>
      'هذه تكلفة شهرية ثابتة (مثل الإيجار أو الراتب)';

  @override
  String get expenseOneOffHint => 'هذا مصروف لمرة واحدة';

  @override
  String get expenseUpdate => 'تحديث المصروف';

  @override
  String get offlineTitle => 'تحتاج هذه الصفحة إلى اتصال بالإنترنت لتحميلها';

  @override
  String get offlineSubtitle => 'اتصل بالإنترنت للوصول إلى هذه الصفحة';

  @override
  String get syncAllSynced => 'تمت مزامنة كل التغييرات';

  @override
  String get syncPending => 'بعض التغييرات بانتظار المزامنة وستُزامَن تلقائياً';

  @override
  String syncRejectedOne(String reason) {
    return 'تم رفض تغيير: $reason';
  }

  @override
  String syncRejectedMany(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم رفض $count تغيير. آخرها: $reason',
      many: 'تم رفض $count تغييراً. آخرها: $reason',
      few: 'تم رفض $count تغييرات. آخرها: $reason',
      two: 'تم رفض تغييرين. آخرها: $reason',
      one: 'تم رفض تغيير واحد. آخرها: $reason',
    );
    return '$_temp0';
  }

  @override
  String get errorNoPermission => 'ليست لديك صلاحية لهذا التغيير';

  @override
  String get errorAlreadyExists => 'هذا موجود مسبقاً';

  @override
  String errorServerInsufficientStock(String have, String need) {
    return 'الكمية غير كافية: المتوفر $have، المطلوب $need';
  }

  @override
  String get errorServerRefundNotAllowed => 'غير مسموح بإرجاع هذا البيع';

  @override
  String get errorServerProductInventoryMismatch =>
      'المنتج والفرع لا يتبعان المتجر نفسه';

  @override
  String get errorServerRefundSaleMismatch => 'هذا الإرجاع لا يخص هذا البيع';

  @override
  String get errorServerRefundTooMuch => 'الإرجاع أكثر مما تم بيعه';

  @override
  String get errorServerRefundItemNotInSale =>
      'الصنف المُرجَع ليس من هذا البيع';

  @override
  String get errorServerRefundSaleItemNotFound =>
      'لم يُعثر على صنف البيع المراد إرجاعه';

  @override
  String get errorServerRefundSaleNotFound =>
      'لم يُعثر على البيع المراد إرجاعه';

  @override
  String errorServerUnknownStockReason(String reason) {
    return 'سبب غير معروف لحركة المخزون: $reason';
  }

  @override
  String get errorInventoryNameRequired => 'اسم الفرع مطلوب';

  @override
  String errorInventoryNameTooLong(int max) {
    return 'اجعل الاسم أقل من $max حرفاً';
  }

  @override
  String get errorInventoryNameDuplicate => 'يوجد فرع بهذا الاسم مسبقاً';

  @override
  String get errorInventoryNotFound => 'لم يُعثر على الفرع';

  @override
  String get errorInventoryNotFoundOrArchived => 'الفرع غير موجود أو مؤرشف';

  @override
  String get errorInventoryLastActive => 'لا يمكن أرشفة آخر فرع نشط';

  @override
  String errorInventoryHoldsUnits(int units) {
    return 'لا يزال في الفرع $units وحدة. انقلها منه أولاً';
  }

  @override
  String get errorOwnerAdminOnly => 'فقط المالك أو المسؤول يمكنه إدارة الفروع';

  @override
  String get errorNoMovePermission => 'ليست لديك صلاحية لنقل البضاعة';

  @override
  String get errorTransferSameInventory =>
      'يجب أن يختلف الفرع المصدر عن الوجهة';

  @override
  String get errorTransferNoItems => 'لا أصناف للنقل';

  @override
  String get errorTransferQuantityPositive => 'يجب أن تكون الكميات أكبر من 0';

  @override
  String errorTransferInsufficientStock(String name, int have, int need) {
    return 'الكمية غير كافية لـ\"$name\": المتوفر $have، المطلوب $need';
  }

  @override
  String get errorProductNotFound => 'لم يُعثر على المنتج';

  @override
  String get errorProductNotStockedHere =>
      'هذا المنتج غير موجود في مخزون هذا الفرع';

  @override
  String get errorStockBelowZero => 'لا يمكن أن يقل المخزون عن صفر.';

  @override
  String get errorRefundNegativeCash => 'لا يمكن أن تكون المبالغ النقدية سالبة';

  @override
  String get errorRefundWhishNoCash => 'الإرجاع عبر Whish لا يتضمن مبالغ نقدية';

  @override
  String get errorRefundNothing => 'لا شيء لإرجاعه';

  @override
  String errorRefundQuantityMin(String product) {
    return 'يجب أن تكون الكمية 1 على الأقل: $product';
  }

  @override
  String errorRefundOnlyLeft(int left, String product) {
    return 'يمكن إرجاع $left فقط من $product';
  }

  @override
  String errorOnlyLeftInStock(int count) {
    return 'تبقّى $count فقط في المخزون';
  }

  @override
  String errorOutOfStock(String name) {
    return '$name غير متوفر في المخزون';
  }

  @override
  String errorCashShort(String amount) {
    return 'المبلغ النقدي المستلم ناقص $amount';
  }

  @override
  String get errorCartEmpty => 'السلة فارغة';

  @override
  String errorItemNotStockedHere(String name) {
    return '\"$name\" غير موجود في مخزون هذا الفرع';
  }

  @override
  String errorProductGone(String name) {
    return 'المنتج \"$name\" لم يعد موجوداً';
  }

  @override
  String errorNotEnoughStock(String name, int requested, int available) {
    return 'المخزون غير كافٍ لـ\"$name\". المطلوب: $requested، المتوفر: $available';
  }

  @override
  String get errorSignIn => 'تعذّر تسجيل الدخول. تحقّق من اتصالك بالإنترنت.';

  @override
  String get errorSignOut => 'تعذّر تسجيل الخروج.';

  @override
  String get errorCreateAccount =>
      'تعذّر إنشاء الحساب. تحقّق من اتصالك بالإنترنت.';

  @override
  String get errorAccountNoUserId =>
      'تم إنشاء الحساب لكن لم يُستلم رقم المستخدم. حاول تسجيل الدخول.';

  @override
  String get errorCreateBusiness => 'تعذّر إنشاء متجرك. حاول مرة أخرى.';

  @override
  String get errorSetupLoadBusiness =>
      'اكتمل الإعداد لكن تعذّر تحميل متجرك. حاول تسجيل الدخول.';

  @override
  String get errorLoadBusiness => 'تعذّر تحميل بيانات المتجر. حاول مرة أخرى.';

  @override
  String get errorUpdateBusinessName =>
      'تعذّر تحديث اسم المتجر. حاول مرة أخرى.';

  @override
  String get errorUpdateBusinessType =>
      'تعذّر تحديث نوع النشاط. حاول مرة أخرى.';

  @override
  String get errorUpdateExchangeRate => 'تعذّر تحديث سعر الصرف. حاول مرة أخرى.';

  @override
  String get errorInvalidRoundingStep => 'خطوة تقريب غير صالحة.';

  @override
  String get errorUpdateRounding => 'تعذّر تحديث تقريب الباقي. حاول مرة أخرى.';

  @override
  String get errorLoadRevenue => 'تعذّر تحميل بيانات الإيرادات.';

  @override
  String get errorLoadTopProducts => 'تعذّر تحميل المنتجات الأكثر مبيعاً.';

  @override
  String get errorLoadAverageOrder => 'تعذّر تحميل متوسط قيمة الطلب.';

  @override
  String get errorLoadOrders => 'تعذّر تحميل بيانات الطلبات.';

  @override
  String get errorLoadNewCustomers => 'تعذّر تحميل بيانات الزبائن الجدد.';

  @override
  String get errorLoadCustomers => 'تعذّر تحميل الزبائن. حاول مرة أخرى.';

  @override
  String get errorLoadCustomer => 'تعذّر تحميل بيانات الزبون. حاول مرة أخرى.';

  @override
  String get errorAddCustomer => 'تعذّرت إضافة الزبون. حاول مرة أخرى.';

  @override
  String get errorUpdateCustomer => 'تعذّر تحديث الزبون. حاول مرة أخرى.';

  @override
  String get errorDeleteCustomer => 'تعذّر حذف الزبون. حاول مرة أخرى.';

  @override
  String get errorLoadCustomerSales =>
      'تعذّر تحميل مشتريات الزبون. حاول مرة أخرى.';

  @override
  String get errorLoadMonthlySalesCount => 'تعذّر تحميل عدد مبيعات الشهر.';

  @override
  String get errorLoadTotalSalesCount => 'تعذّر تحميل إجمالي عدد المبيعات.';

  @override
  String get errorLoadFavoriteProduct => 'تعذّر تحميل المنتج المفضّل.';

  @override
  String get errorLoadTodaySales => 'تعذّر تحميل مبيعات اليوم.';

  @override
  String get errorLoadMonthRevenue => 'تعذّر تحميل إيرادات الشهر.';

  @override
  String get errorLoadRecurringExpenses =>
      'تعذّر تحميل المصاريف الشهرية الدورية.';

  @override
  String get errorLoadOneOffExpenses => 'تعذّر تحميل المصاريف لمرة واحدة.';

  @override
  String get errorLoadBestSeller => 'تعذّر تحميل المنتج الأكثر مبيعاً.';

  @override
  String get errorLoadRangeData => 'تعذّر تحميل بيانات الفترة المحددة.';

  @override
  String get errorLoadExpenses => 'تعذّر تحميل المصاريف. حاول مرة أخرى.';

  @override
  String get errorAddExpense => 'تعذّرت إضافة المصروف. حاول مرة أخرى.';

  @override
  String get errorUpdateExpense => 'تعذّر تحديث المصروف. حاول مرة أخرى.';

  @override
  String get errorDeleteExpense => 'تعذّر حذف المصروف. حاول مرة أخرى.';

  @override
  String get errorCreateSale => 'تعذّر تسجيل البيع. حاول مرة أخرى.';

  @override
  String get errorLoadSalesHistory =>
      'تعذّر تحميل سجل المبيعات. حاول مرة أخرى.';

  @override
  String get errorLoadSaleDetails => 'تعذّر تحميل تفاصيل البيع. حاول مرة أخرى.';

  @override
  String get errorLoadInvitations =>
      'تعذّر تحميل دعوات الموظفين. حاول مرة أخرى.';

  @override
  String get errorCheckInvitations => 'تعذّر التحقق من الدعوات الحالية.';

  @override
  String get errorLoadStaff => 'تعذّر تحميل الموظفين.';

  @override
  String get errorUpdateStaffPermissions => 'تعذّر تحديث صلاحيات الموظف.';

  @override
  String get errorUpdateStaffStatus => 'تعذّر تحديث حالة الموظف.';

  @override
  String get errorCancelInvitation => 'تعذّر إلغاء الدعوة.';

  @override
  String get errorCreateInvitation => 'تعذّر إنشاء الدعوة. حاول مرة أخرى.';

  @override
  String get errorLookUpInvitation => 'تعذّر العثور على الدعوة. حاول مرة أخرى.';

  @override
  String get errorSubmitDetails => 'تعذّر إرسال بياناتك. حاول مرة أخرى.';

  @override
  String get errorCheckInvitationStatus => 'تعذّر التحقق من حالة الدعوة.';

  @override
  String get errorActivateAccount => 'تعذّر تفعيل حسابك. حاول مرة أخرى.';

  @override
  String errorSetupIncomplete(String name) {
    return 'تم إنشاء حسابك ومتجرك لكن تعذّر إكمال الإعداد. تواصل مع الدعم واذكر اسم المتجر هذا: $name';
  }

  @override
  String errorTagExists(String label) {
    return 'يوجد وسم باسم \"$label\" مسبقاً';
  }

  @override
  String get errorAuthInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errorAuthEmailNotConfirmed => 'لم يتم تأكيد البريد الإلكتروني';

  @override
  String get errorAuthUserExists => 'هذا البريد الإلكتروني مسجّل مسبقاً';

  @override
  String get errorAuthWeakPassword =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get errorAuthRateLimit =>
      'تم تجاوز عدد الرسائل المسموح به. حاول لاحقاً.';

  @override
  String get staffAddEmailHint => 'employee@example.com';
}
