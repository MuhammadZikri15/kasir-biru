import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef KategoriSubmit = void Function(Map<String, dynamic> kategori);

const String appFont = "Poppins";

class TambahKategoriPage extends StatefulWidget {
  final VoidCallback? onBack;
  final KategoriSubmit? onSimpanKategori;
  final Map<String, dynamic>? initialKategori;

  const TambahKategoriPage({
    super.key,
    this.onBack,
    this.onSimpanKategori,
    this.initialKategori,
  });

  @override
  State<TambahKategoriPage> createState() => _TambahKategoriPageState();
}

class _TambahKategoriPageState extends State<TambahKategoriPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kodeController = TextEditingController();

  bool _isActive = true;
  String bahasaAktif = "id";

  bool get isEditMode => widget.initialKategori != null;

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F5F7);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textMedium = Color(0xff4B5563);
  static const Color softBlue = Color(0xffEAF0FF);

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "add_category": "Tambah Kategori",
      "edit_category": "Edit Kategori",
      "change_category_data": "Ubah Data Kategori",
      "create_new_category": "Buat Kategori Baru",
      "category_description":
          "Kategori digunakan untuk mengelompokkan produk di kasir.",
      "category_information": "INFORMASI KATEGORI",
      "category_name": "Nama Kategori",
      "category_name_hint": "Contoh: Makanan",
      "category_code": "Kode Kategori",
      "category_code_hint": "Contoh: KT001",
      "category_status": "STATUS KATEGORI",
      "category_displayed": "Kategori ditampilkan",
      "category_hidden": "Kategori disembunyikan",
      "category_displayed_desc":
          "Kategori akan muncul pada daftar kategori aktif.",
      "category_hidden_desc":
          "Kategori tidak akan ditampilkan di halaman kasir.",
      "save": "Simpan",
      "save_changes": "Simpan Perubahan",
      "name_empty": "Nama kategori tidak boleh kosong",
      "code_empty": "Kode kategori tidak boleh kosong",
    },
    "en": {
      "add_category": "Add Category",
      "edit_category": "Edit Category",
      "change_category_data": "Update Category Data",
      "create_new_category": "Create New Category",
      "category_description":
          "Categories are used to group products on the cashier page.",
      "category_information": "CATEGORY INFORMATION",
      "category_name": "Category Name",
      "category_name_hint": "Example: Food",
      "category_code": "Category Code",
      "category_code_hint": "Example: KT001",
      "category_status": "CATEGORY STATUS",
      "category_displayed": "Category is visible",
      "category_hidden": "Category is hidden",
      "category_displayed_desc":
          "Category will appear in the active category list.",
      "category_hidden_desc":
          "Category will not be displayed on the cashier page.",
      "save": "Save",
      "save_changes": "Save Changes",
      "name_empty": "Category name cannot be empty",
      "code_empty": "Category code cannot be empty",
    },
    "ms": {
      "add_category": "Tambah Kategori",
      "edit_category": "Edit Kategori",
      "change_category_data": "Ubah Data Kategori",
      "create_new_category": "Buat Kategori Baru",
      "category_description":
          "Kategori digunakan untuk mengelompokkan produk di halaman juruwang.",
      "category_information": "MAKLUMAT KATEGORI",
      "category_name": "Nama Kategori",
      "category_name_hint": "Contoh: Makanan",
      "category_code": "Kod Kategori",
      "category_code_hint": "Contoh: KT001",
      "category_status": "STATUS KATEGORI",
      "category_displayed": "Kategori ditampilkan",
      "category_hidden": "Kategori disembunyikan",
      "category_displayed_desc":
          "Kategori akan muncul pada senarai kategori aktif.",
      "category_hidden_desc":
          "Kategori tidak akan ditampilkan di halaman juruwang.",
      "save": "Simpan",
      "save_changes": "Simpan Perubahan",
      "name_empty": "Nama kategori tidak boleh kosong",
      "code_empty": "Kod kategori tidak boleh kosong",
    },
    "ar": {
      "add_category": "إضافة فئة",
      "edit_category": "تعديل الفئة",
      "change_category_data": "تحديث بيانات الفئة",
      "create_new_category": "إنشاء فئة جديدة",
      "category_description": "تُستخدم الفئات لتجميع المنتجات في صفحة الكاشير.",
      "category_information": "معلومات الفئة",
      "category_name": "اسم الفئة",
      "category_name_hint": "مثال: طعام",
      "category_code": "رمز الفئة",
      "category_code_hint": "مثال: KT001",
      "category_status": "حالة الفئة",
      "category_displayed": "الفئة ظاهرة",
      "category_hidden": "الفئة مخفية",
      "category_displayed_desc": "ستظهر الفئة في قائمة الفئات النشطة.",
      "category_hidden_desc": "لن تظهر الفئة في صفحة الكاشير.",
      "save": "حفظ",
      "save_changes": "حفظ التغييرات",
      "name_empty": "لا يمكن أن يكون اسم الفئة فارغاً",
      "code_empty": "لا يمكن أن يكون رمز الفئة فارغاً",
    },
    "ja": {
      "add_category": "カテゴリーを追加",
      "edit_category": "カテゴリーを編集",
      "change_category_data": "カテゴリー情報を変更",
      "create_new_category": "新しいカテゴリーを作成",
      "category_description": "カテゴリーはレジ画面の商品分類に使用されます。",
      "category_information": "カテゴリー情報",
      "category_name": "カテゴリー名",
      "category_name_hint": "例: 食品",
      "category_code": "カテゴリーコード",
      "category_code_hint": "例: KT001",
      "category_status": "カテゴリー状態",
      "category_displayed": "カテゴリーを表示",
      "category_hidden": "カテゴリーを非表示",
      "category_displayed_desc": "カテゴリーは有効なカテゴリー一覧に表示されます。",
      "category_hidden_desc": "カテゴリーはレジ画面に表示されません。",
      "save": "保存",
      "save_changes": "変更を保存",
      "name_empty": "カテゴリー名は空にできません",
      "code_empty": "カテゴリーコードは空にできません",
    },
    "ko": {
      "add_category": "카테고리 추가",
      "edit_category": "카테고리 수정",
      "change_category_data": "카테고리 데이터 변경",
      "create_new_category": "새 카테고리 만들기",
      "category_description": "카테고리는 계산대 페이지에서 상품을 그룹화하는 데 사용됩니다.",
      "category_information": "카테고리 정보",
      "category_name": "카테고리 이름",
      "category_name_hint": "예: 음식",
      "category_code": "카테고리 코드",
      "category_code_hint": "예: KT001",
      "category_status": "카테고리 상태",
      "category_displayed": "카테고리 표시됨",
      "category_hidden": "카테고리 숨김",
      "category_displayed_desc": "카테고리가 활성 카테고리 목록에 표시됩니다.",
      "category_hidden_desc": "카테고리가 계산대 페이지에 표시되지 않습니다.",
      "save": "저장",
      "save_changes": "변경 저장",
      "name_empty": "카테고리 이름은 비워둘 수 없습니다",
      "code_empty": "카테고리 코드는 비워둘 수 없습니다",
    },
    "zh": {
      "add_category": "添加分类",
      "edit_category": "编辑分类",
      "change_category_data": "修改分类数据",
      "create_new_category": "创建新分类",
      "category_description": "分类用于在收银页面对商品进行分组。",
      "category_information": "分类信息",
      "category_name": "分类名称",
      "category_name_hint": "例如: 食品",
      "category_code": "分类代码",
      "category_code_hint": "例如: KT001",
      "category_status": "分类状态",
      "category_displayed": "分类已显示",
      "category_hidden": "分类已隐藏",
      "category_displayed_desc": "分类将显示在启用分类列表中。",
      "category_hidden_desc": "分类不会显示在收银页面。",
      "save": "保存",
      "save_changes": "保存更改",
      "name_empty": "分类名称不能为空",
      "code_empty": "分类代码不能为空",
    },
  };

  String t(String key) {
    return translations[bahasaAktif]?[key] ?? translations["id"]?[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _loadBahasaDanDataAwal();
  }

  Future<void> _loadBahasaDanDataAwal() async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic>? kategori = widget.initialKategori;

    if (kategori != null) {
      _namaController.text = kategori["nama"]?.toString() ?? "";
      _kodeController.text = kategori["kode"]?.toString() ?? "";
      _isActive = _toBool(kategori["isActive"]);
    }

    if (!mounted) return;

    setState(() {
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kodeController.dispose();
    super.dispose();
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

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: primaryBlue,
        content: Text(
          message,
          style: appTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _simpanKategori() {
    final String nama = _namaController.text.trim();
    final String kode = _kodeController.text.trim().toUpperCase();

    if (nama.isEmpty) {
      _showSnackBar(t("name_empty"));
      return;
    }

    if (kode.isEmpty) {
      _showSnackBar(t("code_empty"));
      return;
    }

    final Map<String, dynamic> kategoriData = {
      "nama": nama,
      "kode": kode,
      "isActive": _isActive,
    };

    if (widget.onSimpanKategori != null) {
      widget.onSimpanKategori!(kategoriData);
    }

    Navigator.pop(context, kategoriData);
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
          child: Column(
            children: [
              buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 28.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildInfoHeader(),
                      SizedBox(height: 18.h),
                      buildFormKategoriCard(),
                      SizedBox(height: 18.h),
                      buildStatusKategoriCard(),
                      SizedBox(height: 36.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: buildBottomButton(),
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
                onTap: _handleBack,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 42.w,
                  height: 42.w,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: const Color(0xff003A99),
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ),
            Text(
              isEditMode ? t("edit_category") : t("add_category"),
              textAlign: TextAlign.center,
              style: appTextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInfoHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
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
      child: Row(
        children: [
          Container(
            width: 46.w,
            height: 46.w,
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.category_outlined,
              color: primaryBlue,
              size: 25.sp,
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditMode
                      ? t("change_category_data")
                      : t("create_new_category"),
                  style: appTextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  t("category_description"),
                  style: appTextStyle(
                    color: textGrey,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFormKategoriCard() {
    return buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(t("category_information")),
          SizedBox(height: 16.h),
          buildLabel(t("category_name")),
          SizedBox(height: 8.h),
          buildTextField(
            controller: _namaController,
            hintText: t("category_name_hint"),
            icon: Icons.drive_file_rename_outline_rounded,
            textCapitalization: TextCapitalization.words,
          ),
          SizedBox(height: 16.h),
          buildLabel(t("category_code")),
          SizedBox(height: 8.h),
          buildTextField(
            controller: _kodeController,
            hintText: t("category_code_hint"),
            icon: Icons.qr_code_2_rounded,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9\-_]")),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildStatusKategoriCard() {
    return buildWhiteCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildSectionTitle(t("category_status")),
                SizedBox(height: 10.h),
                Text(
                  _isActive ? t("category_displayed") : t("category_hidden"),
                  style: appTextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  _isActive
                      ? t("category_displayed_desc")
                      : t("category_hidden_desc"),
                  style: appTextStyle(
                    color: textGrey,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          buildStatusSwitch(
            value: _isActive,
            onChanged: (value) {
              setState(() {
                _isActive = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildWhiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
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
      child: child,
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: appTextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: primaryBlue,
        letterSpacing: 0.55,
        height: 1.1,
      ),
    );
  }

  Widget buildLabel(String label) {
    return Text(
      label,
      style: appTextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: textMedium,
        height: 1.1,
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: const Color(0xffF9FAFB),
        borderRadius: BorderRadius.circular(13.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 7.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        style: appTextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textDark,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: textGrey, size: 22.sp),
          hintText: hintText,
          hintStyle: appTextStyle(
            color: Colors.grey.shade400,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 15.w,
            vertical: 15.h,
          ),
          filled: true,
          fillColor: const Color(0xffF9FAFB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13.r),
            borderSide: BorderSide.none,
          ),
        ),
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
        width: 52.w,
        height: 28.h,
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: value ? primaryBlue : const Color(0xffCBD5E1),
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: [
            BoxShadow(
              color:
                  value
                      ? primaryBlue.withOpacity(0.16)
                      : Colors.black.withOpacity(0.06),
              blurRadius: 8.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22.w,
            height: 22.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBottomButton() {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
        decoration: BoxDecoration(
          color: backgroundGrey,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 10.r,
              offset: Offset(0, -3.h),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: _simpanKategori,
          child: Container(
            width: double.infinity,
            height: 54.h,
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withOpacity(0.24),
                  blurRadius: 12.r,
                  offset: Offset(0, 5.h),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              isEditMode ? t("save_changes") : t("save"),
              style: appTextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
