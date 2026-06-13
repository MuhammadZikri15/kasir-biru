import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KalkulatorPage extends StatefulWidget {
  final VoidCallback? onBack;

  const KalkulatorPage({super.key, this.onBack});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF8FAFC);
  static const Color textDark = Color(0xff2D3142);
  static const Color textGrey = Color(0xff6B7280);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color softDividerColor = Color(0xffE5E7EB);

  final NumberFormat numberFormatter = NumberFormat("#,##0", "id_ID");
  final NumberFormat resultFormatter = NumberFormat("#,##0.##", "id_ID");

  String bahasaAktif = "id";

  String display = "0";
  double? angkaPertama;
  String? operatorAktif;
  bool mulaiInputBaru = false;

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "calculator": "Kalkulator",
      "cashier_calculator": "Kalkulator Kasir",
    },
    "en": {
      "calculator": "Calculator",
      "cashier_calculator": "Cashier Calculator",
    },
    "ms": {
      "calculator": "Kalkulator",
      "cashier_calculator": "Kalkulator Juruwang",
    },
    "ar": {"calculator": "الحاسبة", "cashier_calculator": "حاسبة الكاشير"},
    "ja": {"calculator": "電卓", "cashier_calculator": "レジ電卓"},
    "ko": {"calculator": "계산기", "cashier_calculator": "계산원 계산기"},
    "zh": {"calculator": "计算器", "cashier_calculator": "收银计算器"},
  };

  String t(String key) {
    return translations[bahasaAktif]?[key] ?? translations["id"]?[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    loadBahasa();
  }

  Future<void> loadBahasa() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";
    });
  }

  TextStyle appTextStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double height = 1.2,
  }) {
    return TextStyle(
      fontFamily: appFont,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  double get angkaDisplay {
    return parseDisplayToNumber(display);
  }

  double parseDisplayToNumber(String value) {
    if (value == "Error") return 0;

    final String cleanValue = value
        .replaceAll(".", "")
        .replaceAll(",", ".")
        .replaceAll(RegExp(r'[^0-9\.\-]'), "");

    return double.tryParse(cleanValue) ?? 0;
  }

  String getDigitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), "");
  }

  String formatInputFromDigits(String digits) {
    final String cleanDigits = digits.replaceAll(RegExp(r'[^0-9]'), "");

    if (cleanDigits.isEmpty) return "0";

    final int number = int.tryParse(cleanDigits) ?? 0;

    return numberFormatter.format(number);
  }

  String formatHasil(double value) {
    if (value.isNaN || value.isInfinite) {
      return "Error";
    }

    if (value % 1 == 0) {
      return numberFormatter.format(value.toInt());
    }

    return resultFormatter.format(value);
  }

  void handleButton(String value) {
    if (value == "C") {
      hapusSemua();
      return;
    }

    if (value == "⌫") {
      hapusSatuDigit();
      return;
    }

    if (value == "+/-") {
      ubahPositifNegatif();
      return;
    }

    if (value == "%") {
      tekanPersen();
      return;
    }

    if (value == "+" || value == "-" || value == "×" || value == "÷") {
      tekanOperator(value);
      return;
    }

    if (value == "=") {
      setState(() {
        hitung();
      });
      return;
    }

    tekanAngka(value);
  }

  void tekanAngka(String value) {
    setState(() {
      if (display == "Error" || mulaiInputBaru) {
        display = formatInputFromDigits(value);
        mulaiInputBaru = false;
        return;
      }

      final bool isNegative = display.startsWith("-");
      String currentDigits = getDigitsOnly(display);

      if (display == "0") {
        currentDigits = "";
      }

      final String newDigits = currentDigits + value;
      final String formattedValue = formatInputFromDigits(newDigits);

      if (isNegative && formattedValue != "0") {
        display = "-$formattedValue";
      } else {
        display = formattedValue;
      }
    });
  }

  void tekanOperator(String operator) {
    setState(() {
      if (display == "Error") {
        display = "0";
      }

      if (operatorAktif != null && !mulaiInputBaru) {
        hitung();
      }

      angkaPertama = angkaDisplay;
      operatorAktif = operator;
      mulaiInputBaru = true;
    });
  }

  void hitung() {
    if (angkaPertama == null || operatorAktif == null) return;

    final double angkaKedua = angkaDisplay;
    double hasil = 0;

    if (operatorAktif == "+") {
      hasil = angkaPertama! + angkaKedua;
    } else if (operatorAktif == "-") {
      hasil = angkaPertama! - angkaKedua;
    } else if (operatorAktif == "×") {
      hasil = angkaPertama! * angkaKedua;
    } else if (operatorAktif == "÷") {
      if (angkaKedua == 0) {
        display = "Error";
        angkaPertama = null;
        operatorAktif = null;
        mulaiInputBaru = true;
        return;
      }

      hasil = angkaPertama! / angkaKedua;
    }

    display = formatHasil(hasil);
    angkaPertama = null;
    operatorAktif = null;
    mulaiInputBaru = true;
  }

  void hapusSemua() {
    setState(() {
      display = "0";
      angkaPertama = null;
      operatorAktif = null;
      mulaiInputBaru = false;
    });
  }

  void hapusSatuDigit() {
    setState(() {
      if (display == "Error" || display == "0" || mulaiInputBaru) {
        display = "0";
        mulaiInputBaru = false;
        return;
      }

      final bool isNegative = display.startsWith("-");
      String digits = getDigitsOnly(display);

      if (digits.length <= 1) {
        display = "0";
        return;
      }

      digits = digits.substring(0, digits.length - 1);
      final String formattedValue = formatInputFromDigits(digits);

      if (isNegative && formattedValue != "0") {
        display = "-$formattedValue";
      } else {
        display = formattedValue;
      }
    });
  }

  void ubahPositifNegatif() {
    setState(() {
      if (display == "0" || display == "Error") return;

      if (display.startsWith("-")) {
        display = display.substring(1);
      } else {
        display = "-$display";
      }
    });
  }

  void tekanPersen() {
    setState(() {
      if (display == "Error") return;

      final double value = angkaDisplay / 100;
      display = formatHasil(value);
      mulaiInputBaru = true;
    });
  }

  void handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundGrey,
      child: Column(
        children: [
          buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
              child: Column(
                children: [
                  buildDisplayCard(),
                  SizedBox(height: 18.h),
                  buildButtonGrid(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: softDividerColor, width: 1)),
      ),
      child: SizedBox(
        height: 44.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: handleBack,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 42.w,
                  height: 42.w,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: primaryBlue,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ),
            Text(
              t("calculator"),
              textAlign: TextAlign.center,
              style: appTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textDark,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDisplayCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 14.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            operatorAktif == null
                ? t("cashier_calculator")
                : "${formatHasil(angkaPertama ?? 0)} $operatorAktif",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textGrey,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            display,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: textDark,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildButtonGrid() {
    final List<String> buttons = [
      "C",
      "⌫",
      "%",
      "÷",
      "7",
      "8",
      "9",
      "×",
      "4",
      "5",
      "6",
      "-",
      "1",
      "2",
      "3",
      "+",
      "+/-",
      "0",
      "000",
      "=",
    ];

    return GridView.builder(
      itemCount: buttons.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        return buildCalculatorButton(buttons[index]);
      },
    );
  }

  Widget buildCalculatorButton(String value) {
    final bool isOperator =
        value == "+" || value == "-" || value == "×" || value == "÷";

    final bool isEqual = value == "=";
    final bool isDanger = value == "C";
    final bool isUtility = value == "⌫" || value == "%" || value == "+/-";

    Color backgroundColor = Colors.white;
    Color textColor = textDark;

    if (isOperator || isEqual) {
      backgroundColor = primaryBlue;
      textColor = Colors.white;
    } else if (isDanger) {
      backgroundColor = const Color(0xffFEE2E2);
      textColor = dangerRed;
    } else if (isUtility) {
      backgroundColor = const Color(0xffEAF0FF);
      textColor = primaryBlue;
    }

    return GestureDetector(
      onTap: () => handleButton(value),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
          border: Border.all(
            color:
                isOperator || isEqual ? primaryBlue : const Color(0xffE5E7EB),
            width: 1,
          ),
        ),
        child: Text(
          value,
          style: appTextStyle(
            fontSize: value == "000" ? 18 : 20,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
