import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_page.dart';

class PengaturanPage extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onKaryawanTap;
  final VoidCallback? onKelolaProdukTap;
  final VoidCallback? onKelolaKategoriTap;
  final VoidCallback? onBahasaTap;
  final VoidCallback? onStrukPrinterTap;

  const PengaturanPage({
    super.key,
    this.onBack,
    this.onKaryawanTap,
    this.onKelolaProdukTap,
    this.onKelolaKategoriTap,
    this.onBahasaTap,
    this.onStrukPrinterTap,
  });

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color adminGold = Color(0xffB45309);
  static const Color adminSoft = Color(0xffFEF3C7);
  static const Color backgroundGrey = Color(0xffF8FAFC);

  bool isLoading = true;

  String namaAkunAktif = "Pengguna";
  String emailAkunAktif = "";
  String roleAktif = "kasir";
  String bahasaAktif = "id";

  bool get isAdmin => roleAktif == "admin";

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "settings": "Pengaturan",
      "store_info": "INFORMASI TOKO",
      "employee": "Karyawan",
      "employee_subtitle": "Kelola akun admin, kasir, dan hak akses",
      "system": "SISTEM",
      "language": "Bahasa",
      "receipt_printer": "Struk dan Printer",
      "receipt_printer_subtitle": "Atur struk, printer, dan format cetak",
      "application": "APLIKASI",
      "about_app": "Tentang Aplikasi",
      "app_version": "Kasir Biru versi 1.0.0",
      "logout": "Keluar",
      "store_name": "Toko Sembako Utama",
      "email_empty": "Email akun belum tersedia",
      "admin": "Admin",
      "cashier": "Kasir",
      "admin_active": "Admin Aktif",
      "cashier_active": "Kasir Aktif",
      "choose_language": "Pilih Bahasa",
      "choose_language_subtitle":
          "Pilih bahasa yang ingin digunakan pada aplikasi.",
      "language_changed": "Bahasa berhasil diubah ke",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "en": {
      "settings": "Settings",
      "store_info": "STORE INFORMATION",
      "employee": "Employees",
      "employee_subtitle": "Manage admin, cashier, and access rights",
      "system": "SYSTEM",
      "language": "Language",
      "receipt_printer": "Receipt and Printer",
      "receipt_printer_subtitle": "Manage receipt, printer, and print format",
      "application": "APPLICATION",
      "about_app": "About App",
      "app_version": "Kasir Biru version 1.0.0",
      "logout": "Logout",
      "store_name": "Main Grocery Store",
      "email_empty": "Account email is not available yet",
      "admin": "Admin",
      "cashier": "Cashier",
      "admin_active": "Active Admin",
      "cashier_active": "Active Cashier",
      "choose_language": "Choose Language",
      "choose_language_subtitle":
          "Choose the language you want to use in the application.",
      "language_changed": "Language changed to",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Malay language",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "ms": {
      "settings": "Tetapan",
      "store_info": "MAKLUMAT KEDAI",
      "employee": "Pekerja",
      "employee_subtitle": "Urus akaun admin, juruwang, dan hak akses",
      "system": "SISTEM",
      "language": "Bahasa",
      "receipt_printer": "Resit dan Printer",
      "receipt_printer_subtitle": "Atur resit, printer, dan format cetakan",
      "application": "APLIKASI",
      "about_app": "Tentang Aplikasi",
      "app_version": "Kasir Biru versi 1.0.0",
      "logout": "Keluar",
      "store_name": "Kedai Sembako Utama",
      "email_empty": "Emel akaun belum tersedia",
      "admin": "Admin",
      "cashier": "Juruwang",
      "admin_active": "Admin Aktif",
      "cashier_active": "Juruwang Aktif",
      "choose_language": "Pilih Bahasa",
      "choose_language_subtitle":
          "Pilih bahasa yang ingin digunakan pada aplikasi.",
      "language_changed": "Bahasa berjaya diubah ke",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "ar": {
      "settings": "الإعدادات",
      "store_info": "معلومات المتجر",
      "employee": "الموظفون",
      "employee_subtitle": "إدارة حسابات المدير والكاشير وحقوق الوصول",
      "system": "النظام",
      "language": "اللغة",
      "receipt_printer": "الإيصال والطابعة",
      "receipt_printer_subtitle": "إدارة الإيصال والطابعة وتنسيق الطباعة",
      "application": "التطبيق",
      "about_app": "حول التطبيق",
      "app_version": "Kasir Biru الإصدار 1.0.0",
      "logout": "تسجيل الخروج",
      "store_name": "متجر البقالة الرئيسي",
      "email_empty": "البريد الإلكتروني للحساب غير متوفر بعد",
      "admin": "مدير",
      "cashier": "كاشير",
      "admin_active": "المدير النشط",
      "cashier_active": "الكاشير النشط",
      "choose_language": "اختر اللغة",
      "choose_language_subtitle": "اختر اللغة التي تريد استخدامها في التطبيق.",
      "language_changed": "تم تغيير اللغة إلى",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "ja": {
      "settings": "設定",
      "store_info": "店舗情報",
      "employee": "従業員",
      "employee_subtitle": "管理者、レジ担当者、アクセス権を管理",
      "system": "システム",
      "language": "言語",
      "receipt_printer": "レシートとプリンター",
      "receipt_printer_subtitle": "レシート、プリンター、印刷形式を管理",
      "application": "アプリ",
      "about_app": "アプリについて",
      "app_version": "Kasir Biru バージョン 1.0.0",
      "logout": "ログアウト",
      "store_name": "メイン食料品店",
      "email_empty": "アカウントメールはまだ利用できません",
      "admin": "管理者",
      "cashier": "レジ担当者",
      "admin_active": "有効な管理者",
      "cashier_active": "有効なレジ担当者",
      "choose_language": "言語を選択",
      "choose_language_subtitle": "アプリで使用する言語を選択してください。",
      "language_changed": "言語が変更されました:",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "ko": {
      "settings": "설정",
      "store_info": "매장 정보",
      "employee": "직원",
      "employee_subtitle": "관리자, 계산원 및 접근 권한 관리",
      "system": "시스템",
      "language": "언어",
      "receipt_printer": "영수증 및 프린터",
      "receipt_printer_subtitle": "영수증, 프린터 및 인쇄 형식 관리",
      "application": "앱",
      "about_app": "앱 정보",
      "app_version": "Kasir Biru 버전 1.0.0",
      "logout": "로그아웃",
      "store_name": "메인 식료품점",
      "email_empty": "계정 이메일을 사용할 수 없습니다",
      "admin": "관리자",
      "cashier": "계산원",
      "admin_active": "활성 관리자",
      "cashier_active": "활성 계산원",
      "choose_language": "언어 선택",
      "choose_language_subtitle": "앱에서 사용할 언어를 선택하세요.",
      "language_changed": "언어가 변경되었습니다:",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
    "zh": {
      "settings": "设置",
      "store_info": "店铺信息",
      "employee": "员工",
      "employee_subtitle": "管理管理员、收银员和访问权限",
      "system": "系统",
      "language": "语言",
      "receipt_printer": "小票和打印机",
      "receipt_printer_subtitle": "管理小票、打印机和打印格式",
      "application": "应用",
      "about_app": "关于应用",
      "app_version": "Kasir Biru 版本 1.0.0",
      "logout": "退出登录",
      "store_name": "主杂货店",
      "email_empty": "账户邮箱尚不可用",
      "admin": "管理员",
      "cashier": "收银员",
      "admin_active": "当前管理员",
      "cashier_active": "当前收银员",
      "choose_language": "选择语言",
      "choose_language_subtitle": "请选择应用程序使用的语言。",
      "language_changed": "语言已更改为",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
      "indonesia_subtitle": "Bahasa Indonesia",
      "english_subtitle": "International language",
      "malaysia_subtitle": "Bahasa Melayu",
      "arabic_subtitle": "العربية",
      "japanese_subtitle": "日本語",
      "korean_subtitle": "한국어",
      "chinese_subtitle": "中文",
    },
  };

  String t(String key) {
    return translations[bahasaAktif]?[key] ?? translations["id"]?[key] ?? key;
  }

  String get namaBahasaAktif {
    if (bahasaAktif == "id") return t("indonesia");
    if (bahasaAktif == "en") return t("english");
    if (bahasaAktif == "ms") return t("malaysia");
    if (bahasaAktif == "ar") return t("arabic");
    if (bahasaAktif == "ja") return t("japanese");
    if (bahasaAktif == "ko") return t("korean");
    if (bahasaAktif == "zh") return t("chinese");
    return t("indonesia");
  }

  double get screenWidth => MediaQuery.of(context).size.width;

  bool get isSmallDevice => screenWidth < 380;

  bool get isMediumDevice => screenWidth >= 380 && screenWidth < 430;

  double responsiveValue({
    required double small,
    required double medium,
    required double large,
  }) {
    if (isSmallDevice) return small;
    if (isMediumDevice) return medium;
    return large;
  }

  double get appBarHeight {
    return responsiveValue(small: 56, medium: 58, large: 60).h;
  }

  @override
  void initState() {
    super.initState();
    loadAkunAktif();
  }

  Future<void> loadAkunAktif() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      namaAkunAktif =
          prefs.getString("nama_akun_aktif") ??
          prefs.getString("kasir_aktif") ??
          "Pengguna";

      emailAkunAktif =
          prefs.getString("email_akun_aktif") ??
          prefs.getString("email_kasir_aktif") ??
          "";

      roleAktif = prefs.getString("role_aktif") ?? "kasir";
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";
      isLoading = false;
    });
  }

  Future<void> simpanBahasa(String kodeBahasa) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("bahasa_aktif", kodeBahasa);

    if (!mounted) return;

    setState(() {
      bahasaAktif = kodeBahasa;
    });

    Navigator.pop(context);

    showInfo("${t("language_changed")} $namaBahasaAktif");

    if (widget.onBahasaTap != null) {
      widget.onBahasaTap!();
    }
  }

  void showInfo(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: appTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryBlue,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> bukaPilihanBahasa() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: const Color(0xffD1D5DB),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      t("choose_language"),
                      style: appTextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      t("choose_language_subtitle"),
                      style: appTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: textGrey,
                        height: 1.35,
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  buildLanguageOption(
                    code: "id",
                    title: "Indonesia",
                    subtitle: t("indonesia_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "en",
                    title: "English",
                    subtitle: t("english_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "ms",
                    title: "Malaysia",
                    subtitle: t("malaysia_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "ar",
                    title: "Arabic",
                    subtitle: t("arabic_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "ja",
                    title: "Japanese",
                    subtitle: t("japanese_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "ko",
                    title: "Korean",
                    subtitle: t("korean_subtitle"),
                  ),
                  SizedBox(height: 10.h),
                  buildLanguageOption(
                    code: "zh",
                    title: "Chinese",
                    subtitle: t("chinese_subtitle"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildLanguageOption({
    required String code,
    required String title,
    required String subtitle,
  }) {
    final bool isActive = bahasaAktif == code;

    return GestureDetector(
      onTap: () => simpanBahasa(code),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xffEAF0FF) : backgroundGrey,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isActive ? primaryBlue : const Color(0xffE5E7EB),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isActive ? primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.language,
                  color: isActive ? Colors.white : primaryBlue,
                  size: 18.sp,
                ),
              ),
            ),
            SizedBox(width: 13.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textDark,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    style: appTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: textGrey,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              Icon(Icons.check_circle_rounded, color: primaryBlue, size: 22.sp),
          ],
        ),
      ),
    );
  }

  Future<void> handleLogout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("id_akun_aktif");
    await prefs.remove("nama_akun_aktif");
    await prefs.remove("email_akun_aktif");
    await prefs.remove("role_aktif");

    await prefs.remove("kasir_aktif");
    await prefs.remove("email_kasir_aktif");

    await prefs.remove("sudah_login");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }

    Navigator.maybePop(context);
  }

  TextStyle appTextStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double height = 1.2,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: appFont,
      color: color,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: backgroundGrey,
      body: Column(
        children: [
          buildAppBar(),
          Expanded(
            child:
                isLoading
                    ? const Center(
                      child: CircularProgressIndicator(color: primaryBlue),
                    )
                    : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildStoreProfileCard(isTablet: isTablet),
                          SizedBox(height: 24.h),

                          if (isAdmin) ...[
                            SectionHeader(title: t("store_info")),
                            SizedBox(height: 12.h),
                            buildSettingGroup(
                              children: [
                                SettingItem(
                                  icon: FontAwesomeIcons.userTie,
                                  title: t("employee"),
                                  subtitle: t("employee_subtitle"),
                                  onTap: widget.onKaryawanTap,
                                  isLast: true,
                                ),
                              ],
                            ),
                            SizedBox(height: 24.h),
                          ],

                          SectionHeader(title: t("system")),
                          SizedBox(height: 12.h),
                          buildSettingGroup(
                            children: [
                              SettingItem(
                                icon: FontAwesomeIcons.language,
                                title: t("language"),
                                subtitle: namaBahasaAktif,
                                onTap: bukaPilihanBahasa,
                              ),
                              SettingItem(
                                icon: FontAwesomeIcons.print,
                                title: t("receipt_printer"),
                                subtitle: t("receipt_printer_subtitle"),
                                onTap: widget.onStrukPrinterTap,
                                isLast: true,
                              ),
                            ],
                          ),

                          SizedBox(height: 24.h),

                          SectionHeader(title: t("application")),
                          SizedBox(height: 12.h),
                          buildSettingGroup(
                            children: [
                              SettingItem(
                                icon: FontAwesomeIcons.circleInfo,
                                title: t("about_app"),
                                subtitle: t("app_version"),
                                isLast: true,
                              ),
                            ],
                          ),

                          SizedBox(height: 34.h),
                          buildLogoutButton(),
                          SizedBox(height: 18.h),
                        ],
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget buildAppBar() {
    return Container(
      width: double.infinity,
      height: appBarHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 12.r,
            spreadRadius: 0,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 4.w,
            child: IconButton(
              onPressed: handleBack,
              icon: Icon(
                Icons.arrow_back_rounded,
                color: primaryBlue,
                size: 24.sp,
              ),
            ),
          ),
          Text(
            t("settings"),
            style: appTextStyle(
              fontSize: 18.5,
              fontWeight: FontWeight.w600,
              color: textDark,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStoreProfileCard({required bool isTablet}) {
    final String labelAktif = isAdmin ? t("admin_active") : t("cashier_active");

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.065),
            blurRadius: 14.r,
            spreadRadius: 0,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: isTablet ? 70.w : 60.w,
            height: isTablet ? 70.w : 60.w,
            decoration: const BoxDecoration(
              color: primaryBlue,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: FaIcon(
                FontAwesomeIcons.store,
                color: Colors.white,
                size: isTablet ? 30.sp : 26.sp,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("store_name"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: appFont,
                    color: textDark,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  emailAkunAktif.isEmpty ? t("email_empty") : emailAkunAktif,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: appFont,
                    color: textGrey,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 7.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: isAdmin ? adminSoft : const Color(0xffEAF0FF),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        isAdmin ? t("admin") : t("cashier"),
                        style: TextStyle(
                          fontFamily: appFont,
                          color: isAdmin ? adminGold : primaryBlue,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffEAF0FF),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        "$labelAktif: $namaAkunAktif",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: appFont,
                          color: primaryBlue,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSettingGroup({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 13.r,
            spreadRadius: 0,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget buildLogoutButton() {
    return GestureDetector(
      onTap: handleLogout,
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: dangerRed.withOpacity(0.14),
              blurRadius: 14.r,
              spreadRadius: 0,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              FontAwesomeIcons.rightFromBracket,
              color: dangerRed,
              size: 18.sp,
            ),
            SizedBox(width: 9.w),
            Text(
              t("logout"),
              style: TextStyle(
                fontFamily: appFont,
                color: dangerRed,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: appFont,
        color: const Color(0xff6B7280),
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.45,
        height: 1.1,
      ),
    );
  }
}

class SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLast;
  final VoidCallback? onTap;

  const SettingItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isLast = false,
    this.onTap,
  });

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
            child: Row(
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: const Color(0xffEAF0FF),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Center(
                    child: FaIcon(
                      icon,
                      color: const Color(0xff2F6BFF),
                      size: 18.sp,
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: appFont,
                          color: const Color(0xff111827),
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: appFont,
                          color: const Color(0xff6B7280),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                FaIcon(
                  FontAwesomeIcons.chevronRight,
                  color: const Color(0xff9CA3AF),
                  size: 13.sp,
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(height: 1.h, thickness: 1, color: const Color(0xffEEF0F5)),
      ],
    );
  }
}
