import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_karyawan_service.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? onForgotPasswordTap;
  final VoidCallback? onSignUpTap;
  final VoidCallback? onGoogleTap;

  const LoginPage({
    super.key,
    this.onForgotPasswordTap,
    this.onSignUpTap,
    this.onGoogleTap,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool rememberMe = false;
  bool obscurePassword = true;
  bool isLoading = false;

  String bahasaAktif = "id";

  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F6FA);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textLightGrey = Color(0xff9CA3AF);
  static const Color inputStrokeColor = Color(0xffE5E7EB);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color softBlue = Color(0xffEAF0FF);

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "login": "Login",
      "subtitle": "Masukkan Akun Anda",
      "email": "Email",
      "password": "Password",
      "remember_me": "Ingat saya",
      "forgot_password": "Lupa Password?",
      "or_login_with": "Atau login dengan",
      "continue_google": "Lanjutkan dengan Google",
      "dont_have_account": "Belum punya akun? ",
      "sign_up": "Daftar",
      "app_version": "Aplikasi Versi 1.0.0",
      "email_required": "Email wajib diisi",
      "email_invalid": "Format email tidak valid",
      "password_required": "Password wajib diisi",
      "login_failed": "Email, password, atau status akun tidak valid",
      "login_success": "Login berhasil sebagai {name}",
      "google_not_active": "Login Google belum diaktifkan",
      "forgot_not_active": "Fitur lupa password belum diaktifkan",
      "signup_info": "Akun dibuat melalui menu Karyawan oleh Admin",
      "language": "Bahasa",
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
      "default_user": "Pengguna",
      "admin_store": "Admin Toko",
      "administrator": "Administrator",
    },
    "en": {
      "login": "Login",
      "subtitle": "Enter Your Account",
      "email": "Email",
      "password": "Password",
      "remember_me": "Remember me",
      "forgot_password": "Forgot Password?",
      "or_login_with": "Or login with",
      "continue_google": "Continue with Google",
      "dont_have_account": "Don’t have an account? ",
      "sign_up": "Sign Up",
      "app_version": "Application Version 1.0.0",
      "email_required": "Email is required",
      "email_invalid": "Invalid email format",
      "password_required": "Password is required",
      "login_failed": "Email, password, or account status is invalid",
      "login_success": "Logged in successfully as {name}",
      "google_not_active": "Google login is not active yet",
      "forgot_not_active": "Forgot password feature is not active yet",
      "signup_info": "Accounts are created from the Employee menu by Admin",
      "language": "Language",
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
      "default_user": "User",
      "admin_store": "Store Admin",
      "administrator": "Administrator",
    },
  };

  String t(String key) {
    return translations[bahasaAktif]?[key] ?? translations["id"]?[key] ?? key;
  }

  String tr(String key, {Map<String, String>? params}) {
    String value = t(key);

    if (params != null) {
      params.forEach((key, replacement) {
        value = value.replaceAll("{$key}", replacement);
      });
    }

    return value;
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
  double get screenHeight => MediaQuery.of(context).size.height;

  bool get isSmallDevice => screenWidth < 380;
  bool get isTablet => screenWidth >= 700;

  double responsiveValue({
    required double small,
    required double normal,
    required double tablet,
  }) {
    if (isTablet) return tablet;
    if (isSmallDevice) return small;
    return normal;
  }

  double responsiveFont(double value) {
    final double factor = responsiveValue(
      small: 0.98,
      normal: 1.05,
      tablet: 1.12,
    );

    return (value * factor).sp;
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
      fontSize: responsiveFont(fontSize),
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();
    loadBahasa();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loadBahasa() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";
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

    showInfo(
      "${t("language_changed")} $namaBahasaAktif",
      backgroundColor: primaryBlue,
    );
  }

  void showInfo(String message, {Color backgroundColor = dangerRed}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: appTextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(milliseconds: 1300),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<Map<String, dynamic>?> pastikanAdminUtama({
    required String email,
    required String password,
  }) async {
    const String adminEmail = "admin@gmail.com";
    const String adminPassword = "admin123";

    if (email.trim().toLowerCase() != adminEmail ||
        password.trim() != adminPassword) {
      return null;
    }

    final List<Map<String, dynamic>> karyawan =
        await LocalKaryawanService.loadKaryawan();

    final Map<String, dynamic> adminUtama = {
      "id": "ADM001",
      "kode": "ADM-001",
      "nama": t("admin_store"),
      "email": adminEmail,
      "password": adminPassword,
      "tugas": t("administrator"),
      "role": "admin",
      "isActive": true,
    };

    final int indexAdmin = karyawan.indexWhere((item) {
      final String id = item["id"]?.toString().trim() ?? "";
      final String kode = item["kode"]?.toString().trim() ?? "";
      final String role = item["role"]?.toString().trim().toLowerCase() ?? "";

      return id == "ADM001" || kode == "ADM-001" || role == "admin";
    });

    if (indexAdmin == -1) {
      karyawan.insert(0, adminUtama);
    } else {
      karyawan[indexAdmin] = {...karyawan[indexAdmin], ...adminUtama};
    }

    await LocalKaryawanService.saveKaryawan(karyawan);

    return adminUtama;
  }

  Future<void> handleLogin() async {
    final String email = emailController.text.trim().toLowerCase();
    final String password = passwordController.text.trim();

    if (email.isEmpty) {
      showInfo(t("email_required"));
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      showInfo(t("email_invalid"));
      return;
    }

    if (password.isEmpty) {
      showInfo(t("password_required"));
      return;
    }

    setState(() {
      isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    Map<String, dynamic>? akun = await LocalKaryawanService.cariAkunUntukLogin(
      email: email,
      password: password,
    );

    akun ??= await pastikanAdminUtama(email: email, password: password);

    if (!mounted) return;

    if (akun == null) {
      setState(() {
        isLoading = false;
      });

      showInfo(t("login_failed"));
      return;
    }

    final String nama = akun["nama"]?.toString() ?? t("default_user");
    final String role = akun["role"]?.toString() ?? "kasir";

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("id_akun_aktif", akun["id"]?.toString() ?? "");
    await prefs.setString("nama_akun_aktif", nama);
    await prefs.setString(
      "email_akun_aktif",
      akun["email"]?.toString() ?? email,
    );
    await prefs.setString("role_aktif", role);
    await prefs.setString("kasir_aktif", nama);
    await prefs.setString(
      "email_kasir_aktif",
      akun["email"]?.toString() ?? email,
    );
    await prefs.setBool("sudah_login", true);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    showInfo(
      tr("login_success", params: {"name": nama}),
      backgroundColor: primaryBlue,
    );

    await Future.delayed(const Duration(milliseconds: 420));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  void handleGoogleTap() {
    if (widget.onGoogleTap != null) {
      widget.onGoogleTap!();
      return;
    }

    showInfo(t("google_not_active"), backgroundColor: primaryBlue);
  }

  void handleForgotPasswordTap() {
    if (widget.onForgotPasswordTap != null) {
      widget.onForgotPasswordTap!();
      return;
    }

    showInfo(t("forgot_not_active"), backgroundColor: primaryBlue);
  }

  void handleSignUpTap() {
    if (widget.onSignUpTap != null) {
      widget.onSignUpTap!();
      return;
    }

    showInfo(t("signup_info"), backgroundColor: primaryBlue);
  }

  @override
  Widget build(BuildContext context) {
    final double blueHeight = responsiveValue(
      small: screenHeight * 0.47,
      normal: screenHeight * 0.48,
      tablet: screenHeight * 0.46,
    );

    final double estimatedCardHeight =
        responsiveValue(small: 505, normal: 525, tablet: 545).h;

    final double versionTextHeight =
        responsiveValue(small: 42, normal: 44, tablet: 46).h;

    final double cardTopOffset = responsiveValue(
      small: ((screenHeight - estimatedCardHeight) / 2) + 72.h,
      normal: ((screenHeight - estimatedCardHeight) / 2) + 76.h,
      tablet: ((screenHeight - estimatedCardHeight) / 2) + 70.h,
    );

    final double contentHeight =
        cardTopOffset + estimatedCardHeight + versionTextHeight + 30.h >
                screenHeight
            ? cardTopOffset + estimatedCardHeight + versionTextHeight + 30.h
            : screenHeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: primaryBlue,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: backgroundGrey,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundGrey,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(
            children: [
              buildBackground(blueHeight),
              Positioned(
                top: MediaQuery.of(context).viewPadding.top + 12.h,
                right: 18.w,
                child: buildLanguageButton(),
              ),
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
                  ),
                  child: SizedBox(
                    height: contentHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        buildHeaderContent(blueHeight),
                        Positioned(
                          top: cardTopOffset,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              buildCenteredLoginCard(),
                              SizedBox(height: 16.h),
                              buildAppVersionText(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLanguageButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: Colors.white.withOpacity(0.35), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language_rounded, color: Colors.white, size: 17.sp),
            SizedBox(width: 5.w),
            Text(
              bahasaAktif.toUpperCase(),
              style: appTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBackground(double blueHeight) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: blueHeight,
          color: primaryBlue,
        ),
        Expanded(
          child: Container(width: double.infinity, color: backgroundGrey),
        ),
      ],
    );
  }

  Widget buildHeaderContent(double blueHeight) {
    return SizedBox(
      width: double.infinity,
      height: blueHeight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          responsiveValue(small: 32, normal: 40, tablet: 48).w,
          10.h,
          responsiveValue(small: 32, normal: 40, tablet: 48).w,
          responsiveValue(small: 118, normal: 126, tablet: 138).h,
        ),
        child: Transform.translate(
          offset: Offset(0, -20.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  "assets/login2.png",
                  width:
                      responsiveValue(small: 160, normal: 185, tablet: 215).w,
                  height:
                      responsiveValue(small: 160, normal: 185, tablet: 215).h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(
                height: responsiveValue(small: 10, normal: 12, tablet: 14).h,
              ),
              Text(
                t("login"),
                textAlign: TextAlign.left,
                style: appTextStyle(
                  fontSize: isSmallDevice ? 30 : 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.15,
                  letterSpacing: -0.35,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                t("subtitle"),
                textAlign: TextAlign.left,
                style: appTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.92),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCenteredLoginCard() {
    final double horizontalMargin =
        responsiveValue(small: 32, normal: 40, tablet: 0).w;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isTablet ? 420.w : double.infinity,
          ),
          child: buildLoginCard(),
        ),
      ),
    );
  }

  Widget buildLoginCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(17.w, 20.h, 17.w, 19.h),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 17.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildInputLabel(t("email")),
          SizedBox(height: 8.h),
          buildInputField(
            controller: emailController,
            hintText: "admin@gmail.com",
            keyboardType: TextInputType.emailAddress,
            obscureText: false,
          ),
          SizedBox(height: 14.h),
          buildInputLabel(t("password")),
          SizedBox(height: 8.h),
          buildInputField(
            controller: passwordController,
            hintText: "******",
            keyboardType: TextInputType.visiblePassword,
            obscureText: obscurePassword,
            suffixIcon: GestureDetector(
              onTap: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
              child: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: textLightGrey,
                size: 21.sp,
              ),
            ),
          ),
          SizedBox(height: 13.h),
          buildRememberForgotRow(),
          SizedBox(height: 24.h),
          buildLoginButton(),
          SizedBox(height: 18.h),
          buildDividerText(),
          SizedBox(height: 16.h),
          buildGoogleButton(),
          SizedBox(height: 21.h),
          buildSignUpRow(),
        ],
      ),
    );
  }

  Widget buildInputLabel(String title) {
    return Text(
      title,
      style: appTextStyle(
        fontSize: 13.2,
        fontWeight: FontWeight.w600,
        color: textDark.withOpacity(0.72),
        height: 1,
      ),
    );
  }

  Widget buildGoogleButton() {
    return GestureDetector(
      onTap: handleGoogleTap,
      child: Container(
        width: double.infinity,
        height: responsiveValue(small: 54, normal: 58, tablet: 62).h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: inputStrokeColor, width: 1.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/google.png",
              width: 28.sp,
              height: 28.sp,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 12.w),
            Text(
              t("continue_google"),
              style: appTextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDividerText() {
    return Row(
      children: [
        Expanded(
          child: Divider(thickness: 1, color: inputStrokeColor, height: 1.h),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            t("or_login_with"),
            style: appTextStyle(
              fontSize: 12.7,
              fontWeight: FontWeight.w500,
              color: textGrey,
              height: 1,
            ),
          ),
        ),
        Expanded(
          child: Divider(thickness: 1, color: inputStrokeColor, height: 1.h),
        ),
      ],
    );
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    required bool obscureText,
    Widget? suffixIcon,
  }) {
    return SizedBox(
      height: responsiveValue(small: 48, normal: 51, tablet: 54).h,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        cursorColor: primaryBlue,
        textInputAction:
            obscureText ? TextInputAction.done : TextInputAction.next,
        onSubmitted: (_) {
          if (obscureText) {
            handleLogin();
          }
        },
        style: appTextStyle(
          fontSize: 14.4,
          fontWeight: FontWeight.w500,
          color: textDark,
          height: 1.1,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: appTextStyle(
            fontSize: 13.9,
            fontWeight: FontWeight.w500,
            color: textGrey,
            height: 1,
          ),
          suffixIcon:
              suffixIcon == null
                  ? null
                  : Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: suffixIcon,
                  ),
          suffixIconConstraints: BoxConstraints(
            minWidth: 38.w,
            minHeight: 48.h,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 13.w,
            vertical: 13.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: inputStrokeColor, width: 1.1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: inputStrokeColor, width: 1.1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: primaryBlue, width: 1.3),
          ),
        ),
      ),
    );
  }

  Widget buildRememberForgotRow() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              rememberMe = !rememberMe;
            });
          },
          child: Row(
            children: [
              Container(
                width: 17.w,
                height: 17.w,
                decoration: BoxDecoration(
                  color: rememberMe ? primaryBlue : Colors.white,
                  borderRadius: BorderRadius.circular(3.r),
                  border: Border.all(
                    color:
                        rememberMe ? primaryBlue : textGrey.withOpacity(0.65),
                    width: 1.1,
                  ),
                ),
                child:
                    rememberMe
                        ? Icon(Icons.check, size: 12.5.sp, color: Colors.white)
                        : null,
              ),
              SizedBox(width: 8.w),
              Text(
                t("remember_me"),
                style: appTextStyle(
                  fontSize: 12.6,
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: handleForgotPasswordTap,
          child: Text(
            t("forgot_password"),
            style: appTextStyle(
              fontSize: 12.7,
              fontWeight: FontWeight.w700,
              color: primaryBlue,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: responsiveValue(small: 50, normal: 53, tablet: 55).h,
      child: ElevatedButton(
        onPressed: isLoading ? null : handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          disabledBackgroundColor: primaryBlue.withOpacity(0.55),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
          ),
        ),
        child:
            isLoading
                ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
                : Text(
                  t("login"),
                  style: appTextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
      ),
    );
  }

  Widget buildSignUpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            t("dont_have_account"),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 12.8,
              fontWeight: FontWeight.w500,
              color: textGrey,
              height: 1,
            ),
          ),
        ),
        GestureDetector(
          onTap: handleSignUpTap,
          child: Text(
            t("sign_up"),
            style: appTextStyle(
              fontSize: 12.8,
              fontWeight: FontWeight.w800,
              color: primaryBlue,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildAppVersionText() {
    return Text(
      t("app_version"),
      textAlign: TextAlign.center,
      style: appTextStyle(
        fontSize: 12.2,
        fontWeight: FontWeight.w500,
        color: textLightGrey,
        height: 1,
      ),
    );
  }
}
