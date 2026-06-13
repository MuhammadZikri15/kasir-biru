import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_data.dart';
import '../services/local_data_service.dart';
import 'tambahkategori_page.dart';

typedef KategoriAction = void Function(Map<String, dynamic> kategori);

const String appFont = "Poppins";

class KelolaKategoriScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final KategoriAction? onEditKategoriTap;
  final KategoriAction? onHapusKategoriTap;
  final bool showHeader;

  const KelolaKategoriScreen({
    super.key,
    this.onBack,
    this.onEditKategoriTap,
    this.onHapusKategoriTap,
    this.showHeader = true,
  });

  @override
  State<KelolaKategoriScreen> createState() => _KelolaKategoriScreenState();
}

class _KelolaKategoriScreenState extends State<KelolaKategoriScreen> {
  String searchQuery = "";
  String bahasaAktif = "id";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F5F7);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textMedium = Color(0xff4B5563);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color dangerDark = Color(0xffDC2626);
  static const Color softBlue = Color(0xffEAF0FF);
  static const Color softRed = Color(0xffFEE2E2);
  static const Color softGrey = Color(0xffF3F4F6);

  static final List<Map<String, dynamic>> _kategoriMemory = [];

  List<Map<String, dynamic>> get kategoriList => _kategoriMemory;

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "category": "Kategori",
      "categories": "Kategori",
      "visible": "Tampil",
      "hidden": "Disembunyikan",
      "search_category": "Cari kategori",
      "category_list": "DAFTAR KATEGORI",
      "category_not_found": "Kategori tidak ditemukan",
      "category_not_found_subtitle":
          "Coba gunakan kata kunci lain untuk mencari kategori.",
      "general": "Umum",
      "uncategorized": "Tanpa Kategori",
      "data_incomplete": "Data kategori tidak lengkap",
      "name_exists": "Nama kategori sudah ada",
      "code_exists": "Kode kategori sudah ada",
      "category_added": "Kategori berhasil ditambahkan",
      "category_not_exist": "Kategori tidak ditemukan",
      "category_updated": "Kategori berhasil diperbarui",
      "category_deleted": "Kategori berhasil dihapus",
      "category_displayed": "Kategori berhasil ditampilkan",
      "category_hidden": "Kategori berhasil disembunyikan",
      "delete_category": "Hapus Kategori",
      "delete_category_message":
          "Apakah kamu yakin ingin menghapus kategori \"{name}\"?",
      "cancel": "Batal",
      "delete": "Hapus",
    },
    "en": {
      "category": "Category",
      "categories": "Categories",
      "visible": "Visible",
      "hidden": "Hidden",
      "search_category": "Search category",
      "category_list": "CATEGORY LIST",
      "category_not_found": "Category not found",
      "category_not_found_subtitle":
          "Try another keyword to search for a category.",
      "general": "General",
      "uncategorized": "Uncategorized",
      "data_incomplete": "Category data is incomplete",
      "name_exists": "Category name already exists",
      "code_exists": "Category code already exists",
      "category_added": "Category added successfully",
      "category_not_exist": "Category not found",
      "category_updated": "Category updated successfully",
      "category_deleted": "Category deleted successfully",
      "category_displayed": "Category is now visible",
      "category_hidden": "Category is now hidden",
      "delete_category": "Delete Category",
      "delete_category_message":
          "Are you sure you want to delete the category \"{name}\"?",
      "cancel": "Cancel",
      "delete": "Delete",
    },
    "ms": {
      "category": "Kategori",
      "categories": "Kategori",
      "visible": "Tampil",
      "hidden": "Disembunyikan",
      "search_category": "Cari kategori",
      "category_list": "SENARAI KATEGORI",
      "category_not_found": "Kategori tidak ditemukan",
      "category_not_found_subtitle":
          "Cuba gunakan kata kunci lain untuk mencari kategori.",
      "general": "Umum",
      "uncategorized": "Tanpa Kategori",
      "data_incomplete": "Data kategori tidak lengkap",
      "name_exists": "Nama kategori sudah ada",
      "code_exists": "Kod kategori sudah ada",
      "category_added": "Kategori berjaya ditambahkan",
      "category_not_exist": "Kategori tidak ditemukan",
      "category_updated": "Kategori berjaya dikemas kini",
      "category_deleted": "Kategori berjaya dihapus",
      "category_displayed": "Kategori berjaya ditampilkan",
      "category_hidden": "Kategori berjaya disembunyikan",
      "delete_category": "Hapus Kategori",
      "delete_category_message":
          "Adakah anda pasti ingin menghapus kategori \"{name}\"?",
      "cancel": "Batal",
      "delete": "Hapus",
    },
    "ar": {
      "category": "الفئة",
      "categories": "الفئات",
      "visible": "ظاهر",
      "hidden": "مخفي",
      "search_category": "بحث عن فئة",
      "category_list": "قائمة الفئات",
      "category_not_found": "لم يتم العثور على الفئة",
      "category_not_found_subtitle": "حاول استخدام كلمة بحث أخرى.",
      "general": "عام",
      "uncategorized": "بدون فئة",
      "data_incomplete": "بيانات الفئة غير مكتملة",
      "name_exists": "اسم الفئة موجود بالفعل",
      "code_exists": "رمز الفئة موجود بالفعل",
      "category_added": "تمت إضافة الفئة بنجاح",
      "category_not_exist": "الفئة غير موجودة",
      "category_updated": "تم تحديث الفئة بنجاح",
      "category_deleted": "تم حذف الفئة بنجاح",
      "category_displayed": "تم إظهار الفئة",
      "category_hidden": "تم إخفاء الفئة",
      "delete_category": "حذف الفئة",
      "delete_category_message": "هل أنت متأكد أنك تريد حذف الفئة \"{name}\"؟",
      "cancel": "إلغاء",
      "delete": "حذف",
    },
    "ja": {
      "category": "カテゴリー",
      "categories": "カテゴリー",
      "visible": "表示",
      "hidden": "非表示",
      "search_category": "カテゴリーを検索",
      "category_list": "カテゴリー一覧",
      "category_not_found": "カテゴリーが見つかりません",
      "category_not_found_subtitle": "別のキーワードで検索してください。",
      "general": "一般",
      "uncategorized": "未分類",
      "data_incomplete": "カテゴリー情報が不完全です",
      "name_exists": "カテゴリー名はすでに存在します",
      "code_exists": "カテゴリーコードはすでに存在します",
      "category_added": "カテゴリーを追加しました",
      "category_not_exist": "カテゴリーが見つかりません",
      "category_updated": "カテゴリーを更新しました",
      "category_deleted": "カテゴリーを削除しました",
      "category_displayed": "カテゴリーを表示しました",
      "category_hidden": "カテゴリーを非表示にしました",
      "delete_category": "カテゴリーを削除",
      "delete_category_message": "カテゴリー「{name}」を削除してもよろしいですか？",
      "cancel": "キャンセル",
      "delete": "削除",
    },
    "ko": {
      "category": "카테고리",
      "categories": "카테고리",
      "visible": "표시",
      "hidden": "숨김",
      "search_category": "카테고리 검색",
      "category_list": "카테고리 목록",
      "category_not_found": "카테고리를 찾을 수 없습니다",
      "category_not_found_subtitle": "다른 키워드로 카테고리를 검색해 보세요.",
      "general": "일반",
      "uncategorized": "미분류",
      "data_incomplete": "카테고리 데이터가 완전하지 않습니다",
      "name_exists": "카테고리 이름이 이미 있습니다",
      "code_exists": "카테고리 코드가 이미 있습니다",
      "category_added": "카테고리가 추가되었습니다",
      "category_not_exist": "카테고리를 찾을 수 없습니다",
      "category_updated": "카테고리가 업데이트되었습니다",
      "category_deleted": "카테고리가 삭제되었습니다",
      "category_displayed": "카테고리가 표시되었습니다",
      "category_hidden": "카테고리가 숨겨졌습니다",
      "delete_category": "카테고리 삭제",
      "delete_category_message": "\"{name}\" 카테고리를 삭제하시겠습니까?",
      "cancel": "취소",
      "delete": "삭제",
    },
    "zh": {
      "category": "分类",
      "categories": "分类",
      "visible": "显示",
      "hidden": "隐藏",
      "search_category": "搜索分类",
      "category_list": "分类列表",
      "category_not_found": "未找到分类",
      "category_not_found_subtitle": "请尝试使用其他关键词搜索分类。",
      "general": "通用",
      "uncategorized": "未分类",
      "data_incomplete": "分类数据不完整",
      "name_exists": "分类名称已存在",
      "code_exists": "分类代码已存在",
      "category_added": "分类添加成功",
      "category_not_exist": "未找到分类",
      "category_updated": "分类更新成功",
      "category_deleted": "分类删除成功",
      "category_displayed": "分类已显示",
      "category_hidden": "分类已隐藏",
      "delete_category": "删除分类",
      "delete_category_message": "确定要删除分类“{name}”吗？",
      "cancel": "取消",
      "delete": "删除",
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

  @override
  void initState() {
    super.initState();
    loadKategoriAwal();
  }

  TextStyle textStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double height = 1.2,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: appFont,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  Future<void> loadKategoriAwal() async {
    final prefs = await SharedPreferences.getInstance();
    final String bahasa = prefs.getString("bahasa_aktif") ?? "id";

    final List<Map<String, dynamic>> dataTersimpan =
        await LocalDataService.loadKategori();

    bahasaAktif = bahasa;

    if (dataTersimpan.isNotEmpty) {
      _kategoriMemory
        ..clear()
        ..addAll(
          dataTersimpan.map((item) {
            return {
              "nama": item["nama"]?.toString() ?? "",
              "kode": item["kode"]?.toString() ?? "",
              "isActive": _toBool(item["isActive"]),
            };
          }),
        );
    } else {
      _kategoriMemory
        ..clear()
        ..addAll(buildKategoriFromProduk());

      await LocalDataService.saveKategori(_kategoriMemory);
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> simpanKategori() async {
    final List<Map<String, dynamic>> dataBersih =
        kategoriList.map((kategori) {
          return {
            "nama": kategori["nama"]?.toString() ?? "",
            "kode": kategori["kode"]?.toString() ?? "",
            "isActive": _toBool(kategori["isActive"]),
          };
        }).toList();

    await LocalDataService.saveKategori(dataBersih);
  }

  List<Map<String, dynamic>> buildKategoriFromProduk() {
    final Set<String> kategoriSet = {};

    for (final produk in ProductData.produk) {
      final String namaKategori =
          produk["kategori"]?.toString().trim().isNotEmpty == true
              ? produk["kategori"].toString().trim()
              : t("uncategorized");

      kategoriSet.add(namaKategori);
    }

    if (kategoriSet.isEmpty) {
      return [
        {"nama": t("general"), "kode": "KT001", "isActive": true},
      ];
    }

    int index = 0;

    return kategoriSet.map((namaKategori) {
      index++;

      return {
        "nama": namaKategori,
        "kode": "KT${index.toString().padLeft(3, '0')}",
        "isActive": true,
      };
    }).toList();
  }

  bool _toBool(dynamic value, {bool defaultValue = true}) {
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

  String normalizeText(String value) {
    return value.trim().toLowerCase();
  }

  List<Map<String, dynamic>> get filteredKategori {
    if (searchQuery.trim().isEmpty) {
      return kategoriList;
    }

    return kategoriList.where((kategori) {
      final String nama = kategori["nama"]?.toString().toLowerCase() ?? "";
      final String kode = kategori["kode"]?.toString().toLowerCase() ?? "";
      final String query = searchQuery.toLowerCase().trim();

      return nama.contains(query) || kode.contains(query);
    }).toList();
  }

  int get totalKategori => kategoriList.length;

  int get totalTampil {
    int total = 0;

    for (final kategori in kategoriList) {
      if (_toBool(kategori["isActive"])) {
        total++;
      }
    }

    return total;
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

  void showMessage(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: textStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: backgroundColor ?? primaryBlue,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool isKodeKategoriSudahAda(String kode, {int? excludeIndex}) {
    final String kodeBaru = kode.trim().toLowerCase();

    for (int i = 0; i < kategoriList.length; i++) {
      if (excludeIndex != null && i == excludeIndex) continue;

      final String kodeLama =
          kategoriList[i]["kode"]?.toString().trim().toLowerCase() ?? "";

      if (kodeLama == kodeBaru) {
        return true;
      }
    }

    return false;
  }

  bool isNamaKategoriSudahAda(String nama, {int? excludeIndex}) {
    final String namaBaru = nama.trim().toLowerCase();

    for (int i = 0; i < kategoriList.length; i++) {
      if (excludeIndex != null && i == excludeIndex) continue;

      final String namaLama =
          kategoriList[i]["nama"]?.toString().trim().toLowerCase() ?? "";

      if (namaLama == namaBaru) {
        return true;
      }
    }

    return false;
  }

  Future<void> handleTambahKategori() async {
    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(builder: (context) => const TambahKategoriPage()),
        );

    if (!mounted) return;
    if (result == null) return;

    final String nama = result["nama"]?.toString().trim() ?? "";
    final String kode = result["kode"]?.toString().trim().toUpperCase() ?? "";

    if (nama.isEmpty || kode.isEmpty) {
      showMessage(t("data_incomplete"), backgroundColor: dangerRed);
      return;
    }

    if (isNamaKategoriSudahAda(nama)) {
      showMessage(t("name_exists"), backgroundColor: dangerRed);
      return;
    }

    if (isKodeKategoriSudahAda(kode)) {
      showMessage(t("code_exists"), backgroundColor: dangerRed);
      return;
    }

    setState(() {
      kategoriList.add({
        "nama": nama,
        "kode": kode,
        "isActive": _toBool(result["isActive"]),
      });
    });

    await simpanKategori();

    showMessage(t("category_added"));
  }

  Future<void> handleEditKategori(Map<String, dynamic> kategori) async {
    final int kategoriIndex = kategoriList.indexOf(kategori);

    if (kategoriIndex < 0) {
      showMessage(t("category_not_exist"), backgroundColor: dangerRed);
      return;
    }

    final String namaLama = kategori["nama"]?.toString() ?? "";

    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(
            builder:
                (context) => TambahKategoriPage(
                  initialKategori: Map<String, dynamic>.from(kategori),
                ),
          ),
        );

    if (!mounted) return;
    if (result == null) return;

    final String nama = result["nama"]?.toString().trim() ?? "";
    final String kode = result["kode"]?.toString().trim().toUpperCase() ?? "";

    if (nama.isEmpty || kode.isEmpty) {
      showMessage(t("data_incomplete"), backgroundColor: dangerRed);
      return;
    }

    if (isNamaKategoriSudahAda(nama, excludeIndex: kategoriIndex)) {
      showMessage(t("name_exists"), backgroundColor: dangerRed);
      return;
    }

    if (isKodeKategoriSudahAda(kode, excludeIndex: kategoriIndex)) {
      showMessage(t("code_exists"), backgroundColor: dangerRed);
      return;
    }

    for (final produk in ProductData.produk) {
      final String kategoriProduk = produk["kategori"]?.toString() ?? "";

      if (normalizeText(kategoriProduk) == normalizeText(namaLama)) {
        produk["kategori"] = nama;
      }
    }

    final List<Map<String, dynamic>> produkTersimpan =
        await LocalDataService.loadProduk();

    if (produkTersimpan.isNotEmpty) {
      for (final produk in produkTersimpan) {
        final String kategoriProduk = produk["kategori"]?.toString() ?? "";

        if (normalizeText(kategoriProduk) == normalizeText(namaLama)) {
          produk["kategori"] = nama;
        }
      }

      ProductData.produk
        ..clear()
        ..addAll(
          produkTersimpan.map((item) {
            return Map<String, dynamic>.from(item);
          }),
        );

      await LocalDataService.saveProduk(produkTersimpan);
    }

    setState(() {
      kategoriList[kategoriIndex] = {
        "nama": nama,
        "kode": kode,
        "isActive": _toBool(result["isActive"]),
      };
    });

    await simpanKategori();

    showMessage(t("category_updated"));
  }

  Future<void> handleHapusKategori(Map<String, dynamic> kategori) async {
    final String nama = kategori["nama"]?.toString() ?? t("category");

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 26.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.13),
                  blurRadius: 24.r,
                  offset: Offset(0, 8.h),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    color: softRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: dangerRed.withOpacity(0.14),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.delete_forever_rounded,
                    color: dangerDark,
                    size: 40.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  t("delete_category"),
                  textAlign: TextAlign.center,
                  style: textStyle(
                    color: textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 9.h),
                Text(
                  tr("delete_category_message", params: {"name": nama}),
                  textAlign: TextAlign.center,
                  style: textStyle(
                    color: textMedium,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46.h,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide.none,
                            backgroundColor: softGrey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            t("cancel"),
                            style: textStyle(
                              color: const Color(0xff374151),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: SizedBox(
                        height: 46.h,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: dangerDark,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            t("delete"),
                            style: textStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (confirmed != true) return;

    setState(() {
      kategoriList.remove(kategori);
    });

    await simpanKategori();

    if (widget.onHapusKategoriTap != null) {
      widget.onHapusKategoriTap!(kategori);
    }

    showMessage(t("category_deleted"));
  }

  Future<void> toggleKategoriAktif(
    Map<String, dynamic> kategori,
    bool value,
  ) async {
    setState(() {
      kategori["isActive"] = value;
    });

    await simpanKategori();

    showMessage(value ? t("category_displayed") : t("category_hidden"));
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
      child: Scaffold(
        backgroundColor: backgroundGrey,
        body: SafeArea(
          top: widget.showHeader,
          bottom: false,
          child: Column(
            children: [
              if (widget.showHeader) buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 22.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildSummarySection(),
                      SizedBox(height: 16.h),
                      buildSearchAndAddSection(),
                      SizedBox(height: 18.h),
                      buildKategoriSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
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
            Center(
              child: Text(
                t("category"),
                textAlign: TextAlign.center,
                style: textStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSummarySection() {
    return Row(
      children: [
        buildSummaryCard(
          icon: Icons.category_outlined,
          title: t("categories"),
          value: "$totalKategori",
        ),
        SizedBox(width: 12.w),
        buildSummaryCard(
          icon: Icons.visibility_outlined,
          title: t("visible"),
          value: "$totalTampil",
        ),
      ],
    );
  }

  Widget buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        height: 86.h,
        padding: EdgeInsets.all(13.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.055),
              blurRadius: 12.r,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: softBlue,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: primaryBlue, size: 22.sp),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle(
                      color: textGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 7.h),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle(
                      color: textDark,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSearchAndAddSection() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.045),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              style: textStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: textDark,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: t("search_category"),
                hintStyle: textStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.grey.shade500,
                  size: 23.sp,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 15.h),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        GestureDetector(
          onTap: handleTambahKategori,
          child: Container(
            width: 52.w,
            height: 52.h,
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withOpacity(0.22),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Icon(Icons.add_rounded, color: Colors.white, size: 28.sp),
          ),
        ),
      ],
    );
  }

  Widget buildKategoriSection() {
    final List<Map<String, dynamic>> data = filteredKategori;

    if (data.isEmpty) {
      return buildEmptyKategori();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t("category_list"),
          style: textStyle(
            color: textGrey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.45,
            height: 1.1,
          ),
        ),
        SizedBox(height: 12.h),
        ListView.separated(
          itemCount: data.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          separatorBuilder: (context, index) {
            return SizedBox(height: 12.h);
          },
          itemBuilder: (context, index) {
            return buildKategoriCard(data[index]);
          },
        ),
      ],
    );
  }

  Widget buildKategoriCard(Map<String, dynamic> kategori) {
    final String nama = kategori["nama"]?.toString() ?? t("category");
    final String kode = kategori["kode"]?.toString() ?? "KT001";
    final bool isActive = _toBool(kategori["isActive"]);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 12.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: buildKategoriInfo(
              nama: nama,
              kode: kode,
              isActive: isActive,
            ),
          ),
          SizedBox(width: 10.w),
          buildActionButton(
            icon: Icons.edit_outlined,
            backgroundColor: softBlue,
            iconColor: primaryBlue,
            onTap: () => handleEditKategori(kategori),
          ),
          SizedBox(width: 8.w),
          buildActionButton(
            icon: Icons.delete_outline_rounded,
            backgroundColor: softRed,
            iconColor: dangerRed,
            onTap: () => handleHapusKategori(kategori),
          ),
          SizedBox(width: 8.w),
          buildStatusSwitch(
            value: isActive,
            onChanged: (value) => toggleKategoriAktif(kategori, value),
          ),
        ],
      ),
    );
  }

  Widget buildKategoriInfo({
    required String nama,
    required String kode,
    required bool isActive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle(
            color: const Color(0xff2D3142),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.12,
          ),
        ),
        SizedBox(height: 7.h),
        Text(
          kode,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle(
            color: textGrey,
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            height: 1.15,
          ),
        ),
        SizedBox(height: 7.h),
        Text(
          isActive ? t("visible") : t("hidden"),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle(
            color: isActive ? primaryBlue : textGrey,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ],
    );
  }

  Widget buildActionButton({
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38.w,
        height: 38.w,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: iconColor, size: 22.sp),
      ),
    );
  }

  Widget buildStatusSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46.w,
        height: 24.h,
        padding: EdgeInsets.all(2.5.w),
        decoration: BoxDecoration(
          color: value ? primaryBlue : const Color(0xffCBD5E1),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 19.w,
            height: 19.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildEmptyKategori() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 12.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82.w,
            height: 82.w,
            decoration: const BoxDecoration(
              color: Color(0xffEAF0FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.category_outlined,
              color: primaryBlue,
              size: 38.sp,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            t("category_not_found"),
            textAlign: TextAlign.center,
            style: textStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          SizedBox(height: 7.h),
          Text(
            t("category_not_found_subtitle"),
            textAlign: TextAlign.center,
            style: textStyle(
              color: textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
