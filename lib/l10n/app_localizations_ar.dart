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
  String get menuRoundingNone => 'بدون';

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
}
