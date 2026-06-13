import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_karyawan_service.dart';

class KaryawanPage extends StatefulWidget {
  const KaryawanPage({super.key});

  @override
  State<KaryawanPage> createState() => _KaryawanPageState();
}

class _KaryawanPageState extends State<KaryawanPage> {
  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF8FAFC);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textLightGrey = Color(0xff9CA3AF);
  static const Color successGreen = Color(0xff16A34A);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color softDivider = Color(0xffE5E7EB);

  bool isLoading = true;

  String idAkunAktif = "";
  String bahasaAktif = "id";

  List<Map<String, dynamic>> karyawanData = [];

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "employees": "Karyawan",
      "employee": "Karyawan",
      "employee_list": "DAFTAR KARYAWAN",
      "employee_management": "Manajemen Karyawan",
      "active": "Aktif",
      "inactive": "Nonaktif",
      "admin": "Admin",
      "cashier": "Kasir",
      "login": "Login",
      "code": "Kode",
      "task": "Tugas",
      "add_employee": "Tambah Karyawan",
      "edit_employee": "Edit Karyawan",
      "add_employee_subtitle": "Buat akun admin atau kasir baru.",
      "edit_employee_subtitle": "Perbarui data akun, peran, dan status akses.",
      "employee_name": "Nama Karyawan",
      "employee_name_hint": "Contoh: Kasir Rina",
      "email_login": "Email Login",
      "email_hint": "rina.kasir@gmail.com",
      "password": "Password",
      "new_password": "Password Baru",
      "password_hint": "Minimal 6 karakter",
      "new_password_hint": "Kosongkan jika tidak diganti",
      "role_account": "Role Akun",
      "account_status": "Status Akun",
      "account_can_login": "Akun dapat digunakan login",
      "account_cannot_login": "Akun tidak dapat login",
      "save_changes": "Simpan Perubahan",
      "name_required": "Nama karyawan wajib diisi",
      "email_required": "Email wajib diisi",
      "email_invalid": "Format email tidak valid",
      "password_required": "Password wajib diisi",
      "password_min": "Password minimal 6 karakter",
      "task_required": "Tugas wajib diisi",
      "email_used": "Email sudah digunakan akun lain",
      "cannot_deactivate_current":
          "Akun yang sedang login tidak bisa dinonaktifkan",
      "last_admin_cannot_deactivate":
          "Admin aktif terakhir tidak bisa dinonaktifkan",
      "last_admin_cannot_change":
          "Admin aktif terakhir tidak bisa diubah menjadi kasir",
      "employee_updated": "Data karyawan berhasil diperbarui",
      "employee_added": "Karyawan baru berhasil ditambahkan",
      "delete_employee": "Hapus Karyawan",
      "delete_employee_message":
          "Akun {name} akan dihapus dari sistem. Lanjutkan?",
      "cancel": "Batal",
      "delete": "Hapus",
      "cannot_delete_current": "Akun yang sedang login tidak bisa dihapus",
      "last_admin_cannot_delete": "Admin aktif terakhir tidak bisa dihapus",
      "employee_deleted": "Karyawan berhasil dihapus",
      "empty_employee": "Belum ada karyawan",
      "empty_employee_subtitle":
          "Tambahkan akun admin atau kasir agar bisa digunakan untuk login.",
      "summary_format": "{active} aktif • {admin} admin • {cashier} kasir",
      "administrator": "Administrator",
    },
    "en": {
      "employees": "Employees",
      "employee": "Employee",
      "employee_list": "EMPLOYEE LIST",
      "employee_management": "Employee Management",
      "active": "Active",
      "inactive": "Inactive",
      "admin": "Admin",
      "cashier": "Cashier",
      "login": "Login",
      "code": "Code",
      "task": "Task",
      "add_employee": "Add Employee",
      "edit_employee": "Edit Employee",
      "add_employee_subtitle": "Create a new admin or cashier account.",
      "edit_employee_subtitle": "Update account data, role, and access status.",
      "employee_name": "Employee Name",
      "employee_name_hint": "Example: Cashier Rina",
      "email_login": "Login Email",
      "email_hint": "rina.cashier@gmail.com",
      "password": "Password",
      "new_password": "New Password",
      "password_hint": "Minimum 6 characters",
      "new_password_hint": "Leave empty if unchanged",
      "role_account": "Account Role",
      "account_status": "Account Status",
      "account_can_login": "Account can be used to login",
      "account_cannot_login": "Account cannot login",
      "save_changes": "Save Changes",
      "name_required": "Employee name is required",
      "email_required": "Email is required",
      "email_invalid": "Invalid email format",
      "password_required": "Password is required",
      "password_min": "Password must be at least 6 characters",
      "task_required": "Task is required",
      "email_used": "Email is already used by another account",
      "cannot_deactivate_current":
          "The currently logged-in account cannot be deactivated",
      "last_admin_cannot_deactivate":
          "The last active admin cannot be deactivated",
      "last_admin_cannot_change":
          "The last active admin cannot be changed into cashier",
      "employee_updated": "Employee data updated successfully",
      "employee_added": "New employee added successfully",
      "delete_employee": "Delete Employee",
      "delete_employee_message":
          "Account {name} will be removed from the system. Continue?",
      "cancel": "Cancel",
      "delete": "Delete",
      "cannot_delete_current":
          "The currently logged-in account cannot be deleted",
      "last_admin_cannot_delete": "The last active admin cannot be deleted",
      "employee_deleted": "Employee deleted successfully",
      "empty_employee": "No employees yet",
      "empty_employee_subtitle":
          "Add an admin or cashier account so it can be used to login.",
      "summary_format": "{active} active • {admin} admin • {cashier} cashier",
      "administrator": "Administrator",
    },
    "ms": {
      "employees": "Pekerja",
      "employee": "Pekerja",
      "employee_list": "SENARAI PEKERJA",
      "employee_management": "Pengurusan Pekerja",
      "active": "Aktif",
      "inactive": "Tidak Aktif",
      "admin": "Admin",
      "cashier": "Juruwang",
      "login": "Login",
      "code": "Kod",
      "task": "Tugas",
      "add_employee": "Tambah Pekerja",
      "edit_employee": "Edit Pekerja",
      "add_employee_subtitle": "Buat akaun admin atau juruwang baru.",
      "edit_employee_subtitle":
          "Kemas kini data akaun, peranan, dan status akses.",
      "employee_name": "Nama Pekerja",
      "employee_name_hint": "Contoh: Juruwang Rina",
      "email_login": "Emel Login",
      "email_hint": "rina.kasir@gmail.com",
      "password": "Kata Laluan",
      "new_password": "Kata Laluan Baru",
      "password_hint": "Minimum 6 aksara",
      "new_password_hint": "Kosongkan jika tidak diganti",
      "role_account": "Role Akaun",
      "account_status": "Status Akaun",
      "account_can_login": "Akaun boleh digunakan untuk login",
      "account_cannot_login": "Akaun tidak boleh login",
      "save_changes": "Simpan Perubahan",
      "name_required": "Nama pekerja wajib diisi",
      "email_required": "Emel wajib diisi",
      "email_invalid": "Format emel tidak sah",
      "password_required": "Kata laluan wajib diisi",
      "password_min": "Kata laluan minimum 6 aksara",
      "task_required": "Tugas wajib diisi",
      "email_used": "Emel sudah digunakan akaun lain",
      "cannot_deactivate_current":
          "Akaun yang sedang login tidak boleh dinonaktifkan",
      "last_admin_cannot_deactivate":
          "Admin aktif terakhir tidak boleh dinonaktifkan",
      "last_admin_cannot_change":
          "Admin aktif terakhir tidak boleh diubah menjadi juruwang",
      "employee_updated": "Data pekerja berjaya dikemas kini",
      "employee_added": "Pekerja baru berjaya ditambahkan",
      "delete_employee": "Hapus Pekerja",
      "delete_employee_message":
          "Akaun {name} akan dihapus daripada sistem. Teruskan?",
      "cancel": "Batal",
      "delete": "Hapus",
      "cannot_delete_current": "Akaun yang sedang login tidak boleh dihapus",
      "last_admin_cannot_delete": "Admin aktif terakhir tidak boleh dihapus",
      "employee_deleted": "Pekerja berjaya dihapus",
      "empty_employee": "Belum ada pekerja",
      "empty_employee_subtitle":
          "Tambahkan akaun admin atau juruwang agar boleh digunakan untuk login.",
      "summary_format": "{active} aktif • {admin} admin • {cashier} juruwang",
      "administrator": "Administrator",
    },
    "ar": {
      "employees": "الموظفون",
      "employee": "موظف",
      "employee_list": "قائمة الموظفين",
      "employee_management": "إدارة الموظفين",
      "active": "نشط",
      "inactive": "غير نشط",
      "admin": "مدير",
      "cashier": "كاشير",
      "login": "تسجيل الدخول",
      "code": "الرمز",
      "task": "المهمة",
      "add_employee": "إضافة موظف",
      "edit_employee": "تعديل موظف",
      "add_employee_subtitle": "إنشاء حساب مدير أو كاشير جديد.",
      "edit_employee_subtitle": "تحديث بيانات الحساب والدور وحالة الوصول.",
      "employee_name": "اسم الموظف",
      "employee_name_hint": "مثال: كاشير رينا",
      "email_login": "بريد تسجيل الدخول",
      "email_hint": "rina.cashier@gmail.com",
      "password": "كلمة المرور",
      "new_password": "كلمة مرور جديدة",
      "password_hint": "6 أحرف على الأقل",
      "new_password_hint": "اتركه فارغاً إذا لم يتغير",
      "role_account": "دور الحساب",
      "account_status": "حالة الحساب",
      "account_can_login": "يمكن استخدام الحساب لتسجيل الدخول",
      "account_cannot_login": "لا يمكن للحساب تسجيل الدخول",
      "save_changes": "حفظ التغييرات",
      "name_required": "اسم الموظف مطلوب",
      "email_required": "البريد الإلكتروني مطلوب",
      "email_invalid": "تنسيق البريد الإلكتروني غير صالح",
      "password_required": "كلمة المرور مطلوبة",
      "password_min": "يجب أن تكون كلمة المرور 6 أحرف على الأقل",
      "task_required": "المهمة مطلوبة",
      "email_used": "البريد الإلكتروني مستخدم من حساب آخر",
      "cannot_deactivate_current": "لا يمكن إلغاء تنشيط الحساب المستخدم حالياً",
      "last_admin_cannot_deactivate": "لا يمكن إلغاء تنشيط آخر مدير نشط",
      "last_admin_cannot_change": "لا يمكن تغيير آخر مدير نشط إلى كاشير",
      "employee_updated": "تم تحديث بيانات الموظف بنجاح",
      "employee_added": "تمت إضافة موظف جديد بنجاح",
      "delete_employee": "حذف الموظف",
      "delete_employee_message":
          "سيتم حذف حساب {name} من النظام. هل تريد المتابعة؟",
      "cancel": "إلغاء",
      "delete": "حذف",
      "cannot_delete_current": "لا يمكن حذف الحساب المستخدم حالياً",
      "last_admin_cannot_delete": "لا يمكن حذف آخر مدير نشط",
      "employee_deleted": "تم حذف الموظف بنجاح",
      "empty_employee": "لا يوجد موظفون بعد",
      "empty_employee_subtitle":
          "أضف حساب مدير أو كاشير حتى يمكن استخدامه لتسجيل الدخول.",
      "summary_format": "{active} نشط • {admin} مدير • {cashier} كاشير",
      "administrator": "مدير",
    },
    "ja": {
      "employees": "従業員",
      "employee": "従業員",
      "employee_list": "従業員一覧",
      "employee_management": "従業員管理",
      "active": "有効",
      "inactive": "無効",
      "admin": "管理者",
      "cashier": "レジ担当者",
      "login": "ログイン",
      "code": "コード",
      "task": "担当",
      "add_employee": "従業員を追加",
      "edit_employee": "従業員を編集",
      "add_employee_subtitle": "新しい管理者またはレジ担当者アカウントを作成します。",
      "edit_employee_subtitle": "アカウント情報、役割、アクセス状態を更新します。",
      "employee_name": "従業員名",
      "employee_name_hint": "例: レジ担当者 Rina",
      "email_login": "ログインメール",
      "email_hint": "rina.cashier@gmail.com",
      "password": "パスワード",
      "new_password": "新しいパスワード",
      "password_hint": "6文字以上",
      "new_password_hint": "変更しない場合は空欄",
      "role_account": "アカウント役割",
      "account_status": "アカウント状態",
      "account_can_login": "このアカウントはログインできます",
      "account_cannot_login": "このアカウントはログインできません",
      "save_changes": "変更を保存",
      "name_required": "従業員名は必須です",
      "email_required": "メールは必須です",
      "email_invalid": "メール形式が正しくありません",
      "password_required": "パスワードは必須です",
      "password_min": "パスワードは6文字以上です",
      "task_required": "担当は必須です",
      "email_used": "このメールは別のアカウントで使用されています",
      "cannot_deactivate_current": "現在ログイン中のアカウントは無効化できません",
      "last_admin_cannot_deactivate": "最後の有効な管理者は無効化できません",
      "last_admin_cannot_change": "最後の有効な管理者をレジ担当者に変更できません",
      "employee_updated": "従業員情報を更新しました",
      "employee_added": "新しい従業員を追加しました",
      "delete_employee": "従業員を削除",
      "delete_employee_message": "アカウント {name} をシステムから削除します。続行しますか？",
      "cancel": "キャンセル",
      "delete": "削除",
      "cannot_delete_current": "現在ログイン中のアカウントは削除できません",
      "last_admin_cannot_delete": "最後の有効な管理者は削除できません",
      "employee_deleted": "従業員を削除しました",
      "empty_employee": "従業員はまだいません",
      "empty_employee_subtitle": "ログインに使用できる管理者またはレジ担当者アカウントを追加してください。",
      "summary_format": "{active} 有効 • {admin} 管理者 • {cashier} レジ",
      "administrator": "管理者",
    },
    "ko": {
      "employees": "직원",
      "employee": "직원",
      "employee_list": "직원 목록",
      "employee_management": "직원 관리",
      "active": "활성",
      "inactive": "비활성",
      "admin": "관리자",
      "cashier": "계산원",
      "login": "로그인",
      "code": "코드",
      "task": "업무",
      "add_employee": "직원 추가",
      "edit_employee": "직원 수정",
      "add_employee_subtitle": "새 관리자 또는 계산원 계정을 만듭니다.",
      "edit_employee_subtitle": "계정 정보, 역할 및 접근 상태를 업데이트합니다.",
      "employee_name": "직원 이름",
      "employee_name_hint": "예: 계산원 Rina",
      "email_login": "로그인 이메일",
      "email_hint": "rina.cashier@gmail.com",
      "password": "비밀번호",
      "new_password": "새 비밀번호",
      "password_hint": "최소 6자",
      "new_password_hint": "변경하지 않으면 비워두세요",
      "role_account": "계정 역할",
      "account_status": "계정 상태",
      "account_can_login": "계정으로 로그인할 수 있습니다",
      "account_cannot_login": "계정으로 로그인할 수 없습니다",
      "save_changes": "변경 저장",
      "name_required": "직원 이름은 필수입니다",
      "email_required": "이메일은 필수입니다",
      "email_invalid": "이메일 형식이 올바르지 않습니다",
      "password_required": "비밀번호는 필수입니다",
      "password_min": "비밀번호는 최소 6자여야 합니다",
      "task_required": "업무는 필수입니다",
      "email_used": "이메일이 다른 계정에서 이미 사용 중입니다",
      "cannot_deactivate_current": "현재 로그인한 계정은 비활성화할 수 없습니다",
      "last_admin_cannot_deactivate": "마지막 활성 관리자는 비활성화할 수 없습니다",
      "last_admin_cannot_change": "마지막 활성 관리자는 계산원으로 변경할 수 없습니다",
      "employee_updated": "직원 정보가 업데이트되었습니다",
      "employee_added": "새 직원이 추가되었습니다",
      "delete_employee": "직원 삭제",
      "delete_employee_message": "{name} 계정이 시스템에서 삭제됩니다. 계속하시겠습니까?",
      "cancel": "취소",
      "delete": "삭제",
      "cannot_delete_current": "현재 로그인한 계정은 삭제할 수 없습니다",
      "last_admin_cannot_delete": "마지막 활성 관리자는 삭제할 수 없습니다",
      "employee_deleted": "직원이 삭제되었습니다",
      "empty_employee": "아직 직원이 없습니다",
      "empty_employee_subtitle": "로그인에 사용할 관리자 또는 계산원 계정을 추가하세요.",
      "summary_format": "{active} 활성 • {admin} 관리자 • {cashier} 계산원",
      "administrator": "관리자",
    },
    "zh": {
      "employees": "员工",
      "employee": "员工",
      "employee_list": "员工列表",
      "employee_management": "员工管理",
      "active": "启用",
      "inactive": "停用",
      "admin": "管理员",
      "cashier": "收银员",
      "login": "登录",
      "code": "代码",
      "task": "任务",
      "add_employee": "添加员工",
      "edit_employee": "编辑员工",
      "add_employee_subtitle": "创建新的管理员或收银员账户。",
      "edit_employee_subtitle": "更新账户数据、角色和访问状态。",
      "employee_name": "员工姓名",
      "employee_name_hint": "例如：收银员 Rina",
      "email_login": "登录邮箱",
      "email_hint": "rina.cashier@gmail.com",
      "password": "密码",
      "new_password": "新密码",
      "password_hint": "至少 6 个字符",
      "new_password_hint": "如不更改请留空",
      "role_account": "账户角色",
      "account_status": "账户状态",
      "account_can_login": "账户可以用于登录",
      "account_cannot_login": "账户无法登录",
      "save_changes": "保存更改",
      "name_required": "员工姓名不能为空",
      "email_required": "邮箱不能为空",
      "email_invalid": "邮箱格式无效",
      "password_required": "密码不能为空",
      "password_min": "密码至少 6 个字符",
      "task_required": "任务不能为空",
      "email_used": "邮箱已被其他账户使用",
      "cannot_deactivate_current": "当前登录账户不能被停用",
      "last_admin_cannot_deactivate": "最后一个启用管理员不能被停用",
      "last_admin_cannot_change": "最后一个启用管理员不能改为收银员",
      "employee_updated": "员工数据更新成功",
      "employee_added": "新员工添加成功",
      "delete_employee": "删除员工",
      "delete_employee_message": "账户 {name} 将从系统中删除。是否继续？",
      "cancel": "取消",
      "delete": "删除",
      "cannot_delete_current": "当前登录账户不能被删除",
      "last_admin_cannot_delete": "最后一个启用管理员不能被删除",
      "employee_deleted": "员工删除成功",
      "empty_employee": "暂无员工",
      "empty_employee_subtitle": "请添加管理员或收银员账户，以便用于登录。",
      "summary_format": "{active} 启用 • {admin} 管理员 • {cashier} 收银员",
      "administrator": "管理员",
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
    loadKaryawan();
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

  Future<void> loadKaryawan() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> data =
        await LocalKaryawanService.loadKaryawan();

    if (!mounted) return;

    setState(() {
      idAkunAktif = prefs.getString("id_akun_aktif") ?? "";
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";

      karyawanData =
          data.map((item) => Map<String, dynamic>.from(item)).toList();

      isLoading = false;
    });
  }

  void showInfo(String message, {Color color = primaryBlue}) {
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
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String getInitial(String nama) {
    final String clean = nama.trim();

    if (clean.isEmpty) return "K";

    return clean[0].toUpperCase();
  }

  bool isAktif(Map<String, dynamic> data) {
    return data["isActive"] == true;
  }

  String roleLabel(String role) {
    return role == "admin" ? t("admin") : t("cashier");
  }

  int get totalKaryawan => karyawanData.length;

  int get totalAktif {
    return karyawanData.where((item) => item["isActive"] == true).length;
  }

  int get totalAdmin {
    return karyawanData.where((item) {
      return item["role"]?.toString() == "admin";
    }).length;
  }

  int get totalKasir {
    return karyawanData.where((item) {
      return item["role"]?.toString() == "kasir";
    }).length;
  }

  Future<void> bukaFormKaryawan({Map<String, dynamic>? dataEdit}) async {
    final bool isEdit = dataEdit != null;

    final namaController = TextEditingController(
      text: dataEdit?["nama"]?.toString() ?? "",
    );

    final emailController = TextEditingController(
      text: dataEdit?["email"]?.toString() ?? "",
    );

    final passwordController = TextEditingController();

    final tugasController = TextEditingController(
      text: dataEdit?["tugas"]?.toString() ?? t("cashier"),
    );

    String roleTerpilih = dataEdit?["role"]?.toString() ?? "kasir";
    bool akunAktif = dataEdit?["isActive"] == false ? false : true;
    bool obscurePassword = true;
    bool isSaving = false;

    final bool? result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> simpan() async {
              final String nama = namaController.text.trim();
              final String email = emailController.text.trim();
              final String password = passwordController.text.trim();
              final String tugas = tugasController.text.trim();

              if (nama.isEmpty) {
                showInfo(t("name_required"), color: dangerRed);
                return;
              }

              if (email.isEmpty) {
                showInfo(t("email_required"), color: dangerRed);
                return;
              }

              if (!email.contains("@") || !email.contains(".")) {
                showInfo(t("email_invalid"), color: dangerRed);
                return;
              }

              if (!isEdit && password.isEmpty) {
                showInfo(t("password_required"), color: dangerRed);
                return;
              }

              if (password.isNotEmpty && password.length < 6) {
                showInfo(t("password_min"), color: dangerRed);
                return;
              }

              if (tugas.isEmpty) {
                showInfo(t("task_required"), color: dangerRed);
                return;
              }

              final String? idEdit = dataEdit?["id"]?.toString();

              final bool emailDipakai =
                  await LocalKaryawanService.emailSudahDigunakan(
                    email,
                    kecualiId: idEdit,
                  );

              if (emailDipakai) {
                showInfo(t("email_used"), color: dangerRed);
                return;
              }

              if (isEdit && idEdit == idAkunAktif && akunAktif == false) {
                showInfo(t("cannot_deactivate_current"), color: dangerRed);
                return;
              }

              final int jumlahAdminAktif =
                  await LocalKaryawanService.jumlahAdminAktif();

              final bool adminTerakhirDinonaktifkan =
                  isEdit &&
                  dataEdit["role"] == "admin" &&
                  dataEdit["isActive"] == true &&
                  akunAktif == false &&
                  jumlahAdminAktif <= 1;

              if (adminTerakhirDinonaktifkan) {
                showInfo(t("last_admin_cannot_deactivate"), color: dangerRed);
                return;
              }

              final bool adminTerakhirDiubahJadiKasir =
                  isEdit &&
                  dataEdit["role"] == "admin" &&
                  dataEdit["isActive"] == true &&
                  roleTerpilih == "kasir" &&
                  jumlahAdminAktif <= 1;

              if (adminTerakhirDiubahJadiKasir) {
                showInfo(t("last_admin_cannot_change"), color: dangerRed);
                return;
              }

              setSheetState(() {
                isSaving = true;
              });

              if (isEdit) {
                final Map<String, dynamic> dataBaru = Map<String, dynamic>.from(
                  dataEdit,
                );

                dataBaru["nama"] = nama;
                dataBaru["email"] = email;
                dataBaru["tugas"] = tugas;
                dataBaru["role"] = roleTerpilih;
                dataBaru["isActive"] = akunAktif;

                if (password.isNotEmpty) {
                  dataBaru["password"] = password;
                }

                await LocalKaryawanService.updateKaryawan(idEdit!, dataBaru);

                if (idEdit == idAkunAktif) {
                  final prefs = await SharedPreferences.getInstance();

                  await prefs.setString("nama_akun_aktif", nama);
                  await prefs.setString("email_akun_aktif", email);
                  await prefs.setString("role_aktif", roleTerpilih);

                  await prefs.setString("kasir_aktif", nama);
                  await prefs.setString("email_kasir_aktif", email);
                }
              } else {
                final String kodeBaru = await LocalKaryawanService.buatKodeBaru(
                  roleTerpilih,
                );

                final Map<String, dynamic> dataBaru = {
                  "id": DateTime.now().microsecondsSinceEpoch.toString(),
                  "kode": kodeBaru,
                  "nama": nama,
                  "email": email,
                  "password": password,
                  "tugas": tugas,
                  "role": roleTerpilih,
                  "isActive": true,
                };

                await LocalKaryawanService.tambahKaryawan(dataBaru);
              }

              if (!mounted) return;

              Navigator.pop(bottomSheetContext, true);
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 18.h,
                bottom:
                    MediaQuery.of(bottomSheetContext).viewInsets.bottom + 24.h,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 46.w,
                        height: 5.h,
                        decoration: BoxDecoration(
                          color: const Color(0xffD1D5DB),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      isEdit ? t("edit_employee") : t("add_employee"),
                      style: appTextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      isEdit
                          ? t("edit_employee_subtitle")
                          : t("add_employee_subtitle"),
                      style: appTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: textGrey,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    buildInputLabel(t("employee_name")),
                    SizedBox(height: 8.h),
                    buildInputField(
                      controller: namaController,
                      hintText: t("employee_name_hint"),
                      icon: Icons.person_outline_rounded,
                    ),
                    SizedBox(height: 14.h),
                    buildInputLabel(t("email_login")),
                    SizedBox(height: 8.h),
                    buildInputField(
                      controller: emailController,
                      hintText: t("email_hint"),
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 14.h),
                    buildInputLabel(isEdit ? t("new_password") : t("password")),
                    SizedBox(height: 8.h),
                    buildInputField(
                      controller: passwordController,
                      hintText:
                          isEdit ? t("new_password_hint") : t("password_hint"),
                      icon: Icons.lock_outline_rounded,
                      obscureText: obscurePassword,
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setSheetState(() {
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
                    SizedBox(height: 14.h),
                    buildInputLabel(t("task")),
                    SizedBox(height: 8.h),
                    buildInputField(
                      controller: tugasController,
                      hintText:
                          roleTerpilih == "admin"
                              ? t("administrator")
                              : t("cashier"),
                      icon: Icons.badge_outlined,
                    ),
                    SizedBox(height: 14.h),
                    buildInputLabel(t("role_account")),
                    SizedBox(height: 8.h),
                    buildRoleSelector(
                      roleTerpilih: roleTerpilih,
                      onRoleChanged: (value) {
                        setSheetState(() {
                          roleTerpilih = value;

                          tugasController.text =
                              value == "admin"
                                  ? t("administrator")
                                  : t("cashier");
                        });
                      },
                    ),
                    if (isEdit) ...[
                      SizedBox(height: 18.h),
                      buildStatusSwitch(
                        value: akunAktif,
                        onChanged: (value) {
                          setSheetState(() {
                            akunAktif = value;
                          });
                        },
                      ),
                    ],
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: isSaving ? null : simpan,
                      child: Container(
                        width: double.infinity,
                        height: 56.h,
                        decoration: BoxDecoration(
                          color:
                              isSaving ? const Color(0xff94A3B8) : primaryBlue,
                          borderRadius: BorderRadius.circular(28.r),
                          boxShadow: [
                            BoxShadow(
                              color: primaryBlue.withOpacity(0.22),
                              blurRadius: 12.r,
                              offset: Offset(0, 5.h),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child:
                            isSaving
                                ? SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                                : Text(
                                  isEdit
                                      ? t("save_changes")
                                      : t("add_employee"),
                                  style: appTextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    tugasController.dispose();

    if (result == true) {
      await loadKaryawan();

      showInfo(
        isEdit ? t("employee_updated") : t("employee_added"),
        color: successGreen,
      );
    }
  }

  Future<void> konfirmasiHapus(Map<String, dynamic> data) async {
    final String id = data["id"]?.toString() ?? "";
    final String nama = data["nama"]?.toString() ?? t("employee");

    if (id == idAkunAktif) {
      showInfo(t("cannot_delete_current"), color: dangerRed);
      return;
    }

    if (data["role"] == "admin") {
      final int jumlahAdminAktif =
          await LocalKaryawanService.jumlahAdminAktif();

      if (jumlahAdminAktif <= 1 && data["isActive"] == true) {
        showInfo(t("last_admin_cannot_delete"), color: dangerRed);
        return;
      }
    }

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Text(
            t("delete_employee"),
            style: appTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          content: Text(
            tr("delete_employee_message", params: {"name": nama}),
            style: appTextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: textGrey,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                t("cancel"),
                style: appTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textGrey,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                t("delete"),
                style: appTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: dangerRed,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    await LocalKaryawanService.hapusKaryawan(id);
    await loadKaryawan();

    showInfo(t("employee_deleted"), color: successGreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGrey,
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child:
                  isLoading
                      ? const Center(
                        child: CircularProgressIndicator(color: primaryBlue),
                      )
                      : RefreshIndicator(
                        color: primaryBlue,
                        onRefresh: loadKaryawan,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildSummaryCard(),
                              SizedBox(height: 20.h),
                              buildTambahButton(),
                              SizedBox(height: 22.h),
                              Text(
                                t("employee_list"),
                                style: appTextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textGrey,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              if (karyawanData.isEmpty)
                                buildEmptyState()
                              else
                                ListView.separated(
                                  itemCount: karyawanData.length,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  separatorBuilder: (context, index) {
                                    return SizedBox(height: 14.h);
                                  },
                                  itemBuilder: (context, index) {
                                    return buildKaryawanCard(
                                      karyawanData[index],
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
            ),
          ],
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
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 42.w, minHeight: 42.w),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: primaryBlue,
                  size: 24.sp,
                ),
              ),
            ),
            Center(
              child: Text(
                t("employees"),
                style: appTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSummaryCard() {
    final String summaryText = tr(
      "summary_format",
      params: {
        "active": "$totalAktif",
        "admin": "$totalAdmin",
        "cashier": "$totalKasir",
      },
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 14.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: const BoxDecoration(
              color: Color(0xffEAF0FF),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.groups_rounded, color: primaryBlue, size: 29.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("employee_management"),
                  style: appTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  summaryText,
                  style: appTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTambahButton() {
    return GestureDetector(
      onTap: () => bukaFormKaryawan(),
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: primaryBlue,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.22),
              blurRadius: 12.r,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_add_alt_1_rounded,
              color: Colors.white,
              size: 22.sp,
            ),
            SizedBox(width: 9.w),
            Text(
              t("add_employee"),
              style: appTextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildKaryawanCard(Map<String, dynamic> data) {
    final String id = data["id"]?.toString() ?? "";
    final String nama = data["nama"]?.toString() ?? t("employee");
    final String email = data["email"]?.toString() ?? "-";
    final String kode = data["kode"]?.toString() ?? "-";
    final String tugas = data["tugas"]?.toString() ?? "-";
    final String role = data["role"]?.toString() ?? "kasir";
    final bool aktif = isAktif(data);
    final bool sedangLogin = id == idAkunAktif;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 13.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color:
                      aktif ? const Color(0xffEAF0FF) : const Color(0xffF3F4F6),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  getInitial(nama),
                  style: appTextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: aktif ? primaryBlue : textGrey,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appTextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: textDark,
                            ),
                          ),
                        ),
                        if (sedangLogin) ...[
                          SizedBox(width: 7.w),
                          smallBadge(
                            label: t("login"),
                            background: const Color(0xffEAF0FF),
                            textColor: primaryBlue,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, thickness: 1, color: softDivider),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(child: buildInfoMini(label: t("code"), value: kode)),
              SizedBox(width: 12.w),
              Expanded(child: buildInfoMini(label: t("task"), value: tugas)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              smallBadge(
                label: roleLabel(role),
                background:
                    role == "admin"
                        ? const Color(0xffFEF3C7)
                        : const Color(0xffEAF0FF),
                textColor:
                    role == "admin" ? const Color(0xffB45309) : primaryBlue,
              ),
              SizedBox(width: 8.w),
              smallBadge(
                label: aktif ? t("active") : t("inactive"),
                background:
                    aktif ? const Color(0xffDCFCE7) : const Color(0xffFEE2E2),
                textColor: aktif ? successGreen : dangerRed,
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => bukaFormKaryawan(dataEdit: data),
                child: actionCircle(
                  icon: Icons.edit_outlined,
                  iconColor: primaryBlue,
                  background: const Color(0xffEAF0FF),
                ),
              ),
              SizedBox(width: 10.w),
              GestureDetector(
                onTap: () => konfirmasiHapus(data),
                child: actionCircle(
                  icon: Icons.delete_outline_rounded,
                  iconColor: dangerRed,
                  background: const Color(0xffFEE2E2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget smallBadge({
    required String label,
    required Color background,
    required Color textColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: appTextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget buildInfoMini({required String label, required String value}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: appTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textGrey,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionCircle({
    required IconData icon,
    required Color iconColor,
    required Color background,
  }) {
    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(icon, color: iconColor, size: 20.sp),
    );
  }

  Widget buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 30.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: [
          Icon(Icons.group_off_outlined, color: textLightGrey, size: 42.sp),
          SizedBox(height: 12.h),
          Text(
            t("empty_employee"),
            style: appTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            t("empty_employee_subtitle"),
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

  Widget buildInputLabel(String label) {
    return Text(
      label,
      style: appTextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textDark.withOpacity(0.80),
      ),
    );
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      height: 54.h,
      decoration: BoxDecoration(
        color: const Color(0xffF9FAFB),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xffE5E7EB), width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: appTextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textDark,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: appTextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: textLightGrey,
          ),
          prefixIcon: Icon(icon, color: textLightGrey, size: 21.sp),
          suffixIcon:
              suffixIcon == null
                  ? null
                  : Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: suffixIcon,
                  ),
          suffixIconConstraints: BoxConstraints(
            minWidth: 42.w,
            minHeight: 54.h,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 16.h),
        ),
      ),
    );
  }

  Widget buildRoleSelector({
    required String roleTerpilih,
    required ValueChanged<String> onRoleChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: roleButton(
            label: t("cashier"),
            isActive: roleTerpilih == "kasir",
            onTap: () => onRoleChanged("kasir"),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: roleButton(
            label: t("admin"),
            isActive: roleTerpilih == "admin",
            onTap: () => onRoleChanged("admin"),
          ),
        ),
      ],
    );
  }

  Widget roleButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isActive ? primaryBlue : const Color(0xffE5E7EB),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: appTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : textDark,
          ),
        ),
      ),
    );
  }

  Widget buildStatusSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: value ? const Color(0xffDCFCE7) : const Color(0xffFEE2E2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              value ? Icons.check_circle_outline_rounded : Icons.block_rounded,
              color: value ? successGreen : dangerRed,
              size: 21.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("account_status"),
                  style: appTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  value ? t("account_can_login") : t("account_cannot_login"),
                  style: appTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, activeColor: primaryBlue, onChanged: onChanged),
        ],
      ),
    );
  }
}
