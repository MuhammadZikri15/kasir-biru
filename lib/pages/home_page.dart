import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_data.dart';
import '../services/local_data_service.dart';
import 'checkout_page.dart';
import 'kategori_page.dart';
import 'karyawan_page.dart';
import 'kalkulator_page.dart';
import 'pengaturan_page.dart';
import 'produk_page.dart';
import 'transaksi_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final NumberFormat formatRupiah = NumberFormat("#,###", "id_ID");

  int selectedIndex = 0;
  int selectedProdukTab = 0;

  String searchQuery = "";
  String selectedCategory = "Semua";

  String namaAkunAktif = "Pengguna";
  String roleAktif = "kasir";
  String bahasaAktif = "id";

  final List<Map<String, dynamic>> cartItems = [];
  List<Map<String, dynamic>> kategoriData = [];

  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF8FAFC);
  static const Color textDark = Color(0xff2D3142);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textLightGrey = Color(0xff9CA3AF);
  static const Color imageGrey = Color(0xffF1F3F6);
  static const Color itemRed = Color(0xffEF4444);
  static const Color softDividerColor = Color(0xffE5E7EB);
  static const Color dangerRed = Color(0xffEF4444);

  bool get isAdmin => roleAktif == "admin";

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "welcome": "Selamat Datang,",
      "search_product": "Cari produk",
      "cashier": "Kasir",
      "product": "Produk",
      "products": "Produk",
      "category": "Kategori",
      "report": "Laporan",
      "calculator": "Kalkulator",
      "settings": "Pengaturan",
      "all": "Semua",
      "stock": "Stok",
      "stock_empty": "Stok produk habis",
      "out_of_stock": "Stok habis",
      "stock_limit": "Jumlah checkout sudah sesuai stok tersedia",
      "added_to_checkout": "ditambahkan ke checkout",
      "product_admin_only": "Menu Produk hanya dapat diakses Admin",
      "manage_product_admin_only": "Kelola produk hanya dapat diakses Admin",
      "manage_category_admin_only": "Kelola kategori hanya dapat diakses Admin",
      "employee_admin_only": "Menu Karyawan hanya dapat diakses Admin",
      "category_invalid": "Kategori tidak valid",
      "category_deleted": "Kategori berhasil dihapus",
      "receipt_feature_not_active": "Fitur struk dan printer belum diaktifkan",
      "product_not_available": "Produk belum tersedia",
      "add_product_admin": "Tambahkan produk di menu Produk.",
      "no_active_product": "Belum ada produk aktif yang dapat dijual.",
      "choose_language": "Pilih Bahasa",
      "choose_language_subtitle":
          "Pilih bahasa yang ingin digunakan pada aplikasi.",
      "language_changed": "Bahasa berhasil diubah",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "en": {
      "welcome": "Welcome,",
      "search_product": "Search product",
      "cashier": "Cashier",
      "product": "Product",
      "products": "Products",
      "category": "Category",
      "report": "Reports",
      "calculator": "Calculator",
      "settings": "Settings",
      "all": "All",
      "stock": "Stock",
      "stock_empty": "Product is out of stock",
      "out_of_stock": "Out of stock",
      "stock_limit": "Checkout quantity has reached available stock",
      "added_to_checkout": "added to checkout",
      "product_admin_only": "Products menu can only be accessed by Admin",
      "manage_product_admin_only":
          "Product management can only be accessed by Admin",
      "manage_category_admin_only":
          "Category management can only be accessed by Admin",
      "employee_admin_only": "Employee menu can only be accessed by Admin",
      "category_invalid": "Invalid category",
      "category_deleted": "Category deleted successfully",
      "receipt_feature_not_active":
          "Receipt and printer feature is not active yet",
      "product_not_available": "No products available",
      "add_product_admin": "Add products from the Products menu.",
      "no_active_product": "There are no active products available for sale.",
      "choose_language": "Choose Language",
      "choose_language_subtitle":
          "Choose the language you want to use in the application.",
      "language_changed": "Language changed successfully",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "ms": {
      "welcome": "Selamat Datang,",
      "search_product": "Cari produk",
      "cashier": "Juruwang",
      "product": "Produk",
      "products": "Produk",
      "category": "Kategori",
      "report": "Laporan",
      "calculator": "Kalkulator",
      "settings": "Tetapan",
      "all": "Semua",
      "stock": "Stok",
      "stock_empty": "Stok produk habis",
      "out_of_stock": "Stok habis",
      "stock_limit": "Jumlah checkout sudah mencapai stok tersedia",
      "added_to_checkout": "ditambahkan ke checkout",
      "product_admin_only": "Menu Produk hanya boleh diakses Admin",
      "manage_product_admin_only": "Urus produk hanya boleh diakses Admin",
      "manage_category_admin_only": "Urus kategori hanya boleh diakses Admin",
      "employee_admin_only": "Menu Karyawan hanya boleh diakses Admin",
      "category_invalid": "Kategori tidak sah",
      "category_deleted": "Kategori berjaya dihapus",
      "receipt_feature_not_active": "Fitur resit dan printer belum diaktifkan",
      "product_not_available": "Produk belum tersedia",
      "add_product_admin": "Tambahkan produk di menu Produk.",
      "no_active_product": "Belum ada produk aktif yang boleh dijual.",
      "choose_language": "Pilih Bahasa",
      "choose_language_subtitle":
          "Pilih bahasa yang ingin digunakan pada aplikasi.",
      "language_changed": "Bahasa berjaya diubah",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "ar": {
      "welcome": "مرحباً،",
      "search_product": "بحث عن منتج",
      "cashier": "الكاشير",
      "product": "منتج",
      "products": "المنتجات",
      "category": "الفئة",
      "report": "التقارير",
      "calculator": "الحاسبة",
      "settings": "الإعدادات",
      "all": "الكل",
      "stock": "المخزون",
      "stock_empty": "المنتج غير متوفر",
      "out_of_stock": "نفد المخزون",
      "stock_limit": "كمية الطلب وصلت إلى المخزون المتاح",
      "added_to_checkout": "تمت إضافته إلى السلة",
      "product_admin_only": "قائمة المنتجات متاحة للمسؤول فقط",
      "manage_product_admin_only": "إدارة المنتجات متاحة للمسؤول فقط",
      "manage_category_admin_only": "إدارة الفئات متاحة للمسؤول فقط",
      "employee_admin_only": "قائمة الموظفين متاحة للمسؤول فقط",
      "category_invalid": "فئة غير صالحة",
      "category_deleted": "تم حذف الفئة بنجاح",
      "receipt_feature_not_active": "ميزة الإيصال والطابعة غير مفعلة بعد",
      "product_not_available": "لا توجد منتجات متاحة",
      "add_product_admin": "أضف المنتجات من قائمة المنتجات.",
      "no_active_product": "لا توجد منتجات نشطة للبيع.",
      "choose_language": "اختر اللغة",
      "choose_language_subtitle": "اختر اللغة التي تريد استخدامها في التطبيق.",
      "language_changed": "تم تغيير اللغة بنجاح",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "ja": {
      "welcome": "ようこそ、",
      "search_product": "商品を検索",
      "cashier": "レジ",
      "product": "商品",
      "products": "商品",
      "category": "カテゴリー",
      "report": "レポート",
      "calculator": "電卓",
      "settings": "設定",
      "all": "すべて",
      "stock": "在庫",
      "stock_empty": "商品在庫がありません",
      "out_of_stock": "在庫切れ",
      "stock_limit": "チェックアウト数量が在庫数に達しました",
      "added_to_checkout": "チェックアウトに追加されました",
      "product_admin_only": "商品メニューは管理者のみアクセスできます",
      "manage_product_admin_only": "商品管理は管理者のみアクセスできます",
      "manage_category_admin_only": "カテゴリー管理は管理者のみアクセスできます",
      "employee_admin_only": "従業員メニューは管理者のみアクセスできます",
      "category_invalid": "無効なカテゴリー",
      "category_deleted": "カテゴリーを削除しました",
      "receipt_feature_not_active": "レシートとプリンター機能はまだ有効ではありません",
      "product_not_available": "商品がありません",
      "add_product_admin": "商品メニューから商品を追加してください。",
      "no_active_product": "販売可能な有効商品がありません。",
      "choose_language": "言語を選択",
      "choose_language_subtitle": "アプリで使用する言語を選択してください。",
      "language_changed": "言語が変更されました",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "ko": {
      "welcome": "환영합니다,",
      "search_product": "상품 검색",
      "cashier": "계산대",
      "product": "상품",
      "products": "상품",
      "category": "카테고리",
      "report": "보고서",
      "calculator": "계산기",
      "settings": "설정",
      "all": "전체",
      "stock": "재고",
      "stock_empty": "상품 재고가 없습니다",
      "out_of_stock": "품절",
      "stock_limit": "결제 수량이 사용 가능한 재고에 도달했습니다",
      "added_to_checkout": "결제 목록에 추가되었습니다",
      "product_admin_only": "상품 메뉴는 관리자만 접근할 수 있습니다",
      "manage_product_admin_only": "상품 관리는 관리자만 접근할 수 있습니다",
      "manage_category_admin_only": "카테고리 관리는 관리자만 접근할 수 있습니다",
      "employee_admin_only": "직원 메뉴는 관리자만 접근할 수 있습니다",
      "category_invalid": "잘못된 카테고리",
      "category_deleted": "카테고리가 삭제되었습니다",
      "receipt_feature_not_active": "영수증 및 프린터 기능은 아직 활성화되지 않았습니다",
      "product_not_available": "사용 가능한 상품이 없습니다",
      "add_product_admin": "상품 메뉴에서 상품을 추가하세요.",
      "no_active_product": "판매 가능한 활성 상품이 없습니다.",
      "choose_language": "언어 선택",
      "choose_language_subtitle": "앱에서 사용할 언어를 선택하세요.",
      "language_changed": "언어가 변경되었습니다",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
    "zh": {
      "welcome": "欢迎，",
      "search_product": "搜索商品",
      "cashier": "收银",
      "product": "商品",
      "products": "商品",
      "category": "分类",
      "report": "报表",
      "calculator": "计算器",
      "settings": "设置",
      "all": "全部",
      "stock": "库存",
      "stock_empty": "商品库存不足",
      "out_of_stock": "缺货",
      "stock_limit": "结账数量已达到可用库存",
      "added_to_checkout": "已添加到结账",
      "product_admin_only": "商品菜单仅管理员可访问",
      "manage_product_admin_only": "商品管理仅管理员可访问",
      "manage_category_admin_only": "分类管理仅管理员可访问",
      "employee_admin_only": "员工菜单仅管理员可访问",
      "category_invalid": "无效分类",
      "category_deleted": "分类已成功删除",
      "receipt_feature_not_active": "小票和打印机功能尚未启用",
      "product_not_available": "暂无商品",
      "add_product_admin": "请在商品菜单中添加商品。",
      "no_active_product": "暂无可销售的启用商品。",
      "choose_language": "选择语言",
      "choose_language_subtitle": "请选择应用程序使用的语言。",
      "language_changed": "语言已成功更改",
      "indonesia": "Indonesia",
      "english": "English",
      "malaysia": "Malaysia",
      "arabic": "Arabic",
      "japanese": "Japanese",
      "korean": "Korean",
      "chinese": "Chinese",
    },
  };

  String t(String key) {
    return translations[bahasaAktif]?[key] ?? translations["id"]?[key] ?? key;
  }

  String getNamaBahasa(String code) {
    if (code == "id") return "Indonesia";
    if (code == "en") return "English";
    if (code == "ms") return "Malaysia";
    if (code == "ar") return "Arabic";
    if (code == "ja") return "Japanese";
    if (code == "ko") return "Korean";
    if (code == "zh") return "Chinese";
    return "Indonesia";
  }

  @override
  void initState() {
    super.initState();
    loadDataUtama();
  }

  Future<void> loadDataUtama() async {
    final prefs = await SharedPreferences.getInstance();

    final String namaAktif =
        prefs.getString("nama_akun_aktif") ??
        prefs.getString("kasir_aktif") ??
        "Pengguna";

    final String role = prefs.getString("role_aktif") ?? "kasir";
    final String bahasa = prefs.getString("bahasa_aktif") ?? "id";

    final List<Map<String, dynamic>> produkTersimpan =
        await LocalDataService.loadProduk();

    final List<Map<String, dynamic>> kategoriTersimpan =
        await LocalDataService.loadKategori();

    if (produkTersimpan.isNotEmpty) {
      ProductData.produk
        ..clear()
        ..addAll(
          produkTersimpan.map((item) {
            return Map<String, dynamic>.from(item);
          }),
        );
    }

    if (!mounted) return;

    setState(() {
      namaAkunAktif = namaAktif;
      roleAktif = role;
      bahasaAktif = bahasa;

      if (role != "admin" && selectedIndex == 1) {
        selectedIndex = 0;
      }

      kategoriData =
          kategoriTersimpan.map((item) {
            return Map<String, dynamic>.from(item);
          }).toList();

      cleanCartFromInactiveProducts();
    });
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

  double responsiveFont(double value) {
    final double factor = responsiveValue(
      small: 0.92,
      medium: 0.97,
      large: 1.00,
    );

    return (value * factor).sp;
  }

  double get horizontalPadding {
    return responsiveValue(small: 14, medium: 15, large: 16).w;
  }

  double get headerHorizontalPadding {
    return responsiveValue(small: 20, medium: 22, large: 24).w;
  }

  double get searchBoxHeight {
    return responsiveValue(small: 52, medium: 54, large: 56).h;
  }

  double get checkoutButtonSize {
    return responsiveValue(small: 52, medium: 54, large: 56).w;
  }

  double get productImageHeight {
    return responsiveValue(small: 128, medium: 140, large: 152).h;
  }

  double get addButtonSize {
    return responsiveValue(small: 60, medium: 64, large: 68).w;
  }

  double get productCardAspectRatio {
    if (screenWidth >= 700) return 0.88;
    if (isSmallDevice) return 0.76;
    if (isMediumDevice) return 0.78;
    return 0.80;
  }

  double get bottomNavHeight {
    return responsiveValue(small: 62, medium: 66, large: 68).h;
  }

  double get productToggleHeight {
    return responsiveValue(small: 46, medium: 48, large: 50).h;
  }

  String normalizeText(String value) {
    return value.trim().toLowerCase();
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
      fontSize: responsiveFont(fontSize),
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  String getStringValue(
    Map<String, dynamic> data,
    List<String> keys, {
    String defaultValue = "",
  }) {
    for (final key in keys) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return defaultValue;
  }

  int getIntValue(
    Map<String, dynamic> data,
    List<String> keys, {
    int defaultValue = 0,
  }) {
    for (final key in keys) {
      final value = data[key];

      if (value == null) continue;

      if (value is int) return value;
      if (value is double) return value.toInt();

      if (value is String) {
        final String cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
        final int? parsedValue = int.tryParse(cleanValue);

        if (parsedValue != null) return parsedValue;
      }
    }

    return defaultValue;
  }

  bool toBool(dynamic value, {bool defaultValue = true}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is int) return value == 1;

    if (value is String) {
      final String lower = value.toLowerCase().trim();

      if (lower == "true" || lower == "1" || lower == "yes") {
        return true;
      }

      if (lower == "false" || lower == "0" || lower == "no") {
        return false;
      }
    }

    return defaultValue;
  }

  String getProductName(Map<String, dynamic> produk) {
    return getStringValue(produk, [
      "nama",
      "name",
      "namaProduk",
      "nama_produk",
      "product_name",
    ], defaultValue: "Produk");
  }

  String getProductCode(Map<String, dynamic> produk) {
    return getStringValue(produk, [
      "kode",
      "code",
      "sku",
    ], defaultValue: getProductName(produk));
  }

  String getProductCategory(Map<String, dynamic> produk) {
    return getStringValue(produk, [
      "kategori",
      "category",
      "jenis",
    ], defaultValue: "Produk");
  }

  int getProductPrice(Map<String, dynamic> produk) {
    return getIntValue(produk, [
      "harga",
      "price",
      "harga_jual",
      "hargaJual",
    ], defaultValue: 0);
  }

  int getProductStock(Map<String, dynamic> produk) {
    return getIntValue(produk, ["stok", "stock", "jumlah"], defaultValue: 0);
  }

  String getProductImage(Map<String, dynamic> produk) {
    return getStringValue(produk, [
      "gambar",
      "image",
      "foto",
      "imageUrl",
      "image_url",
    ], defaultValue: "");
  }

  bool isKategoriHidden(String kategori) {
    final String namaKategori = normalizeText(kategori);

    for (final item in kategoriData) {
      final String nama = normalizeText(item["nama"]?.toString() ?? "");
      final bool aktif = toBool(item["isActive"], defaultValue: true);

      if (nama == namaKategori && aktif == false) {
        return true;
      }
    }

    return false;
  }

  bool isProdukActive(Map<String, dynamic> produk) {
    final bool produkAktif = toBool(produk["isActive"], defaultValue: true);
    final String kategori = getProductCategory(produk);
    final bool kategoriDisembunyikan = isKategoriHidden(kategori);

    return produkAktif && !kategoriDisembunyikan;
  }

  List<Map<String, dynamic>> get produkSource {
    return ProductData.produk
        .where((produk) => isProdukActive(produk))
        .map((produk) => Map<String, dynamic>.from(produk))
        .toList();
  }

  List<String> get kategoriList {
    final Set<String> kategori = {"Semua"};

    for (final item in kategoriData) {
      final String namaKategori = item["nama"]?.toString().trim() ?? "";
      final bool aktif = toBool(item["isActive"], defaultValue: true);

      if (namaKategori.isNotEmpty && aktif) {
        kategori.add(namaKategori);
      }
    }

    for (final produk in produkSource) {
      final String namaKategori = getProductCategory(produk);

      if (namaKategori.trim().isNotEmpty) {
        kategori.add(namaKategori.trim());
      }
    }

    final List<String> result = kategori.toList();

    if (!result.contains(selectedCategory)) {
      selectedCategory = "Semua";
    }

    return result;
  }

  List<Map<String, dynamic>> get filteredProduk {
    return produkSource.where((produk) {
      final String namaProduk = getProductName(produk).toLowerCase();
      final String kodeProduk = getProductCode(produk).toLowerCase();
      final String kategoriProduk = getProductCategory(produk);

      final String query = searchQuery.toLowerCase().trim();

      final bool cocokSearch =
          query.isEmpty ||
          namaProduk.contains(query) ||
          kodeProduk.contains(query) ||
          kategoriProduk.toLowerCase().contains(query);

      final bool cocokKategori =
          selectedCategory == "Semua" ||
          kategoriProduk.toLowerCase() == selectedCategory.toLowerCase();

      return cocokSearch && cocokKategori;
    }).toList();
  }

  int get cartCount {
    int total = 0;

    for (final item in cartItems) {
      total += getIntValue(item, ["qty"], defaultValue: 1);
    }

    return total;
  }

  int get totalProdukAktif {
    return produkSource.length;
  }

  String rupiah(int value) {
    return "Rp ${formatRupiah.format(value)}";
  }

  Map<String, dynamic> normalizeProductForCart(Map<String, dynamic> produk) {
    final String nama = getProductName(produk);
    final String kode = getProductCode(produk);
    final String kategori = getProductCategory(produk);
    final int harga = getProductPrice(produk);
    final int stok = getProductStock(produk);
    final String gambar = getProductImage(produk);

    final Map<String, dynamic> result = Map<String, dynamic>.from(produk);

    result["nama"] = nama;
    result["kode"] = kode;
    result["kategori"] = kategori;
    result["harga"] = harga;
    result["stok"] = stok;
    result["qty"] = 1;
    result["gambar"] = gambar;
    result["image"] = gambar;
    result["isActive"] = true;

    return result;
  }

  void cleanCartFromInactiveProducts() {
    final List<String> activeCodes =
        produkSource.map((produk) {
          return getProductCode(produk);
        }).toList();

    cartItems.removeWhere((item) {
      final String kode = getProductCode(item);
      return !activeCodes.contains(kode);
    });
  }

  void addToCart(Map<String, dynamic> produk) {
    final int stok = getProductStock(produk);

    if (stok <= 0) {
      showSnackBar(t("stock_empty"), backgroundColor: dangerRed);
      return;
    }

    final Map<String, dynamic> normalizedProduct = normalizeProductForCart(
      produk,
    );

    final String kodeProduk = normalizedProduct["kode"]?.toString() ?? "";
    final String namaProduk = normalizedProduct["nama"]?.toString() ?? "Produk";

    final int existingIndex = cartItems.indexWhere((item) {
      final String kodeItem = item["kode"]?.toString() ?? "";
      final String namaItem = item["nama"]?.toString() ?? "";

      if (kodeProduk.trim().isNotEmpty && kodeItem.trim().isNotEmpty) {
        return kodeItem == kodeProduk;
      }

      return namaItem == namaProduk;
    });

    if (existingIndex >= 0) {
      final int qtyNow = getIntValue(cartItems[existingIndex], [
        "qty",
      ], defaultValue: 1);

      if (qtyNow >= stok) {
        showSnackBar(t("stock_limit"), backgroundColor: dangerRed);
        return;
      }

      setState(() {
        cartItems[existingIndex]["qty"] = qtyNow + 1;
      });
    } else {
      setState(() {
        cartItems.add(normalizedProduct);
      });
    }

    showSnackBar("$namaProduk ${t("added_to_checkout")}");
  }

  void showSnackBar(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: appTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.2,
          ),
        ),
        backgroundColor: backgroundColor ?? primaryBlue,
        duration: const Duration(milliseconds: 1100),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> bukaPilihanBahasa() async {
    final String? result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (bottomSheetContext) {
        return Padding(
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
                bottomSheetContext: bottomSheetContext,
                code: "id",
                title: "Indonesia",
                subtitle: "Bahasa Indonesia",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "en",
                title: "English",
                subtitle: "International language",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "ms",
                title: "Malaysia",
                subtitle: "Bahasa Melayu",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "ar",
                title: "Arabic",
                subtitle: "العربية",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "ja",
                title: "Japanese",
                subtitle: "日本語",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "ko",
                title: "Korean",
                subtitle: "한국어",
              ),
              SizedBox(height: 10.h),
              buildLanguageOption(
                bottomSheetContext: bottomSheetContext,
                code: "zh",
                title: "Chinese",
                subtitle: "中文",
              ),
            ],
          ),
        );
      },
    );

    if (result == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("bahasa_aktif", result);

    if (!mounted) return;

    setState(() {
      bahasaAktif = result;
      selectedCategory = "Semua";
    });

    showSnackBar("${t("language_changed")}: ${getNamaBahasa(result)}");
  }

  Widget buildLanguageOption({
    required BuildContext bottomSheetContext,
    required String code,
    required String title,
    required String subtitle,
  }) {
    final bool isActive = bahasaAktif == code;

    return GestureDetector(
      onTap: () {
        Navigator.pop(bottomSheetContext, code);
      },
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
              child: Icon(
                Icons.language_rounded,
                color: isActive ? Colors.white : primaryBlue,
                size: 21.sp,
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

  Future<void> openCheckoutPage() async {
    setState(() {
      cleanCartFromInactiveProducts();
    });

    final List<Map<String, dynamic>>? result =
        await Navigator.push<List<Map<String, dynamic>>>(
          context,
          MaterialPageRoute(builder: (_) => CheckoutPage(cart: cartItems)),
        );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        cartItems
          ..clear()
          ..addAll(result);

        cleanCartFromInactiveProducts();
      });
    }

    await loadDataUtama();
  }

  Future<void> changeMainTab(int index) async {
    if (index == 1 && !isAdmin) {
      showSnackBar(t("product_admin_only"), backgroundColor: dangerRed);
      return;
    }

    setState(() {
      selectedIndex = index;

      if (index == 1) {
        selectedProdukTab = 0;
      }
    });

    await loadDataUtama();
  }

  Future<void> openProdukManagement() async {
    if (!isAdmin) {
      showSnackBar(t("manage_product_admin_only"), backgroundColor: dangerRed);
      return;
    }

    setState(() {
      selectedIndex = 1;
      selectedProdukTab = 0;
    });

    await loadDataUtama();
  }

  Future<void> openKategoriManagement() async {
    if (!isAdmin) {
      showSnackBar(t("manage_category_admin_only"), backgroundColor: dangerRed);
      return;
    }

    setState(() {
      selectedIndex = 1;
      selectedProdukTab = 1;
    });

    await loadDataUtama();
  }

  Future<void> openKaryawanPage() async {
    if (!isAdmin) {
      showSnackBar(t("employee_admin_only"), backgroundColor: dangerRed);
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KaryawanPage()),
    );

    if (!mounted) return;

    await loadDataUtama();
  }

  Future<void> handleKategoriDeleted(Map<String, dynamic> kategori) async {
    final String namaKategori = kategori["nama"]?.toString().trim() ?? "";

    if (namaKategori.isEmpty) {
      showSnackBar(t("category_invalid"), backgroundColor: dangerRed);
      return;
    }

    if (normalizeText(selectedCategory) == normalizeText(namaKategori)) {
      selectedCategory = "Semua";
    }

    await loadDataUtama();

    showSnackBar("${t("category_deleted")}: $namaKategori");
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: appFont),
        primaryTextTheme: Theme.of(
          context,
        ).primaryTextTheme.apply(fontFamily: appFont),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: primaryBlue,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: backgroundGrey,
          body: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              children: [
                Expanded(child: buildCurrentPage()),
                buildBottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCurrentPage() {
    if (selectedIndex == 1 && isAdmin) {
      return buildProdukManagementPage();
    }

    if (selectedIndex == 2) {
      return SafeArea(
        bottom: false,
        child: TransaksiPage(onBack: () => changeMainTab(0)),
      );
    }

    if (selectedIndex == 3) {
      return SafeArea(
        bottom: false,
        child: KalkulatorPage(onBack: () => changeMainTab(0)),
      );
    }

    if (selectedIndex == 4) {
      return SafeArea(
        bottom: false,
        child: PengaturanPage(
          onBack: () => changeMainTab(0),
          onKelolaProdukTap: openProdukManagement,
          onKelolaKategoriTap: openKategoriManagement,
          onBahasaTap: bukaPilihanBahasa,
          onStrukPrinterTap: () {
            showSnackBar(t("receipt_feature_not_active"));
          },
          onKaryawanTap: openKaryawanPage,
        ),
      );
    }

    return buildKasirPage();
  }

  Widget buildProdukManagementPage() {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          buildProdukManagementHeader(),
          buildProdukKategoriToggle(),
          Expanded(
            child:
                selectedProdukTab == 0
                    ? ProdukPage(
                      showHeader: false,
                      onBack: () => changeMainTab(0),
                    )
                    : KelolaKategoriScreen(
                      showHeader: false,
                      onBack: () => changeMainTab(0),
                      onHapusKategoriTap: (kategori) {
                        handleKategoriDeleted(kategori);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget buildProdukManagementHeader() {
    final String title = selectedProdukTab == 0 ? t("products") : t("category");

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14.h,
        horizontalPadding,
        14.h,
      ),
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
                onTap: () => changeMainTab(0),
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
            Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: appTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProdukKategoriToggle() {
    return Container(
      width: double.infinity,
      color: backgroundGrey,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14.h,
        horizontalPadding,
        12.h,
      ),
      child: Row(
        children: [
          Expanded(
            child: buildProdukKategoriToggleButton(
              title: t("products"),
              isActive: selectedProdukTab == 0,
              onTap: () async {
                setState(() {
                  selectedProdukTab = 0;
                });

                await loadDataUtama();
              },
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: buildProdukKategoriToggleButton(
              title: t("category"),
              isActive: selectedProdukTab == 1,
              onTap: () async {
                setState(() {
                  selectedProdukTab = 1;
                });

                await loadDataUtama();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProdukKategoriToggleButton({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isActive ? primaryBlue : Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          height: productToggleHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isActive ? primaryBlue : const Color(0xffE5E7EB),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.045),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Text(
            title,
            style: appTextStyle(
              fontSize: 14.5,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? Colors.white : textDark,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildKasirPage() {
    return Column(
      children: [
        buildHeader(),
        buildCategoryListWrapper(),
        Expanded(
          child: RefreshIndicator(
            color: primaryBlue,
            onRefresh: () async {
              await loadDataUtama();
            },
            child: buildProductGridWrapper(),
          ),
        ),
      ],
    );
  }

  Widget buildHeader() {
    final double topPadding = MediaQuery.of(context).viewPadding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        headerHorizontalPadding,
        topPadding + 22.h,
        headerHorizontalPadding,
        24.h,
      ),
      decoration: const BoxDecoration(color: primaryBlue),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t("welcome"),
            style: appTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.86),
              height: 1.15,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            namaAkunAktif,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.12,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: buildSearchBox()),
              SizedBox(width: 12.w),
              buildCheckoutHeaderButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSearchBox() {
    return Container(
      height: searchBoxHeight,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13.r),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: appTextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          color: textDark,
          height: 1,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          isCollapsed: true,
          contentPadding: EdgeInsets.zero,
          hintText: t("search_product"),
          hintStyle: appTextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w400,
            color: textLightGrey,
            height: 1,
          ),
          prefixIcon: SizedBox(
            width: 42.w,
            child: Center(
              child: Icon(
                Icons.search_rounded,
                color: textLightGrey,
                size: 26.sp,
              ),
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: 42.w,
            minHeight: searchBoxHeight,
          ),
        ),
      ),
    );
  }

  Widget buildCheckoutHeaderButton() {
    return GestureDetector(
      onTap: openCheckoutPage,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: checkoutButtonSize,
        height: searchBoxHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: checkoutButtonSize,
              height: searchBoxHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Center(
                child: Icon(
                  Icons.local_mall_rounded,
                  color: primaryBlue,
                  size: 29.sp,
                ),
              ),
            ),
            if (cartCount > 0)
              Positioned(
                right: -4.w,
                top: -6.h,
                child: Container(
                  constraints: BoxConstraints(minWidth: 20.w),
                  height: 20.w,
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  decoration: BoxDecoration(
                    color: itemRed,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: Colors.white, width: 1.6),
                  ),
                  child: Center(
                    child: Text(
                      cartCount > 99 ? "99+" : "$cartCount",
                      style: TextStyle(
                        fontFamily: appFont,
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryListWrapper() {
    final List<String> kategori = kategoriList;

    if (kategori.length <= 1 && totalProdukAktif == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: backgroundGrey,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14.h,
        horizontalPadding,
        8.h,
      ),
      child: buildCategoryList(kategori),
    );
  }

  Widget buildCategoryList(List<String> kategori) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kategori.length,
        separatorBuilder: (context, index) {
          return SizedBox(width: 8.w);
        },
        itemBuilder: (context, index) {
          final String item = kategori[index];
          final bool isActive = selectedCategory == item;
          final String label = item == "Semua" ? t("all") : item;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = item;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: isActive ? primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(19.r),
                border: Border.all(
                  color: isActive ? primaryBlue : const Color(0xffE5E7EB),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: appTextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : textGrey,
                    height: 1,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildProductGridWrapper() {
    final List<Map<String, dynamic>> produk = filteredProduk;

    if (produk.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          8.h,
          horizontalPadding,
          24.h,
        ),
        child: buildEmptyProduk(),
      );
    }

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        8.h,
        horizontalPadding,
        24.h,
      ),
      itemCount: produk.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: screenWidth >= 700 ? 3 : 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: screenWidth >= 700 ? 0.88 : productCardAspectRatio,
      ),
      itemBuilder: (context, index) {
        return buildProductCard(produk[index]);
      },
    );
  }

  Widget buildProductCard(Map<String, dynamic> produk) {
    final String nama = getProductName(produk);
    final int harga = getProductPrice(produk);
    final int stok = getProductStock(produk);
    final String gambar = getProductImage(produk);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.065),
            blurRadius: 13.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8.h),
                  SizedBox(
                    height: productImageHeight,
                    width: double.infinity,
                    child: buildProductImage(gambar),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.only(right: addButtonSize * 0.76),
                    child: Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textDark,
                        height: 1.12,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Padding(
                    padding: EdgeInsets.only(right: addButtonSize * 0.76),
                    child: Text(
                      rupiah(harga),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        color: primaryBlue,
                        height: 1.1,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Padding(
                    padding: EdgeInsets.only(right: addButtonSize * 0.76),
                    child: Text(
                      stok <= 0 ? t("out_of_stock") : "${t("stock")}: $stok",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: stok <= 0 ? dangerRed : textGrey,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () => addToCart(produk),
                child: Container(
                  width: addButtonSize + 4.w,
                  height: addButtonSize + 4.h,
                  decoration: BoxDecoration(
                    color: stok <= 0 ? const Color(0xffCBD5E1) : primaryBlue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(38.r),
                      topRight: Radius.zero,
                      bottomLeft: Radius.zero,
                      bottomRight: Radius.circular(24.r),
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(left: 6.w, top: 6.h),
                      child: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 31.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProductImage(String gambar) {
    if (gambar.trim().isEmpty) {
      return buildImagePlaceholder();
    }

    if (gambar.startsWith("http")) {
      return buildImageContainer(
        child: Image.network(
          gambar,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return buildImagePlaceholder();
          },
        ),
      );
    }

    if (gambar.startsWith("assets/")) {
      return buildImageContainer(
        child: Image.asset(
          gambar,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return buildImagePlaceholder();
          },
        ),
      );
    }

    try {
      final Uint8List bytes = base64Decode(gambar);

      return buildImageContainer(
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return buildImagePlaceholder();
          },
        ),
      );
    } catch (_) {
      return buildImagePlaceholder();
    }
  }

  Widget buildImageContainer({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: imageGrey,
        child: child,
      ),
    );
  }

  Widget buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: imageGrey,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Center(
        child: Icon(Icons.image_outlined, color: primaryBlue, size: 42.sp),
      ),
    );
  }

  Widget buildEmptyProduk() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 30.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, color: textLightGrey, size: 40.sp),
          SizedBox(height: 10.h),
          Text(
            t("product_not_available"),
            style: appTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            isAdmin ? t("add_product_admin") : t("no_active_product"),
            textAlign: TextAlign.center,
            style: appTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: textGrey,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomNavigation() {
    final double bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final double safeBottomPadding = bottomPadding > 0 ? bottomPadding : 4.h;

    return Container(
      height: bottomNavHeight + safeBottomPadding,
      padding: EdgeInsets.fromLTRB(4.w, 6.h, 4.w, safeBottomPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12.r,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          buildNavItem(
            index: 0,
            icon: Icons.storefront_rounded,
            label: t("cashier"),
            onTap: () => changeMainTab(0),
          ),
          if (isAdmin)
            buildNavItem(
              index: 1,
              icon: Icons.archive_rounded,
              label: t("products"),
              onTap: () => changeMainTab(1),
            ),
          buildNavItem(
            index: 2,
            icon: Icons.bar_chart_rounded,
            label: t("report"),
            onTap: () => changeMainTab(2),
          ),
          buildNavItem(
            index: 3,
            icon: Icons.calculate_rounded,
            label: t("calculator"),
            onTap: () => changeMainTab(3),
          ),
          buildNavItem(
            index: 4,
            icon: Icons.settings_rounded,
            label: t("settings"),
            onTap: () => changeMainTab(4),
          ),
        ],
      ),
    );
  }

  Widget buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final bool isActive = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: SizedBox(
            height: 54.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 27.h,
                  child: Icon(
                    icon,
                    color: isActive ? primaryBlue : textGrey,
                    size: 21.sp,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: appTextStyle(
                    fontSize: 10.8,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive ? primaryBlue : textGrey,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
