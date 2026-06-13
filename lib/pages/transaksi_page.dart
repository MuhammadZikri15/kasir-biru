import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_data_service.dart';
import '../services/local_transaksi_service.dart';

class TransaksiPage extends StatefulWidget {
  final VoidCallback? onBack;

  const TransaksiPage({super.key, this.onBack});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  static const String appFont = "Poppins";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF8FAFC);
  static const Color textDark = Color(0xff2D3142);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textLightGrey = Color(0xff9CA3AF);
  static const Color softDividerColor = Color(0xffE5E7EB);
  static const Color softBlueBackground = Color(0xffEAF0FF);
  static const Color lightBlueCircle = Color(0xffDCE7FF);
  static const Color successGreen = Color(0xff16A34A);
  static const Color warningOrange = Color(0xffB45309);
  static const Color warningSoft = Color(0xffFEF3C7);

  final DateFormat shortDateFormat = DateFormat("dd-MM-yyyy", "id_ID");
  final DateFormat longDateFormat = DateFormat("dd MMMM yyyy", "id_ID");
  final DateFormat timeFormat = DateFormat("HH:mm", "id_ID");
  final NumberFormat formatRupiah = NumberFormat("#,###", "id_ID");

  final TextEditingController transactionSearchController =
      TextEditingController();

  DateTime selectedDate = DateTime.now();
  DateTime? selectedReportDate;

  int selectedTab = 0;
  String transactionSearchQuery = "";
  bool isLoading = true;

  String namaAkunAktif = "Pengguna";
  String roleAktif = "kasir";
  String bahasaAktif = "id";

  List<Map<String, dynamic>> transaksiData = [];
  List<Map<String, dynamic>> produkData = [];

  bool get isAdmin => roleAktif == "admin";

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "transaction": "Transaksi",
      "report": "Laporan",
      "admin_scope": "Mode Admin: menampilkan data transaksi seluruh kasir",
      "cashier_scope": "Mode Kasir: menampilkan transaksi milik {name}",
      "search_admin": "Cari pembeli, invoice, metode, kasir, atau item",
      "search_cashier": "Cari pembeli, invoice, metode, atau item",
      "choose_date": "Pilih Tanggal",
      "all_dates": "Semua Tanggal",
      "total_store_income": "Total Pendapatan Toko",
      "my_income": "Pendapatan Saya",
      "total_transaction": "Total Transaksi",
      "all_cashiers": "Semua kasir",
      "my_transaction": "Transaksi saya",
      "item_sold": "Item Terjual",
      "sold": "Sudah terjual",
      "total_available_item": "Total Item Tersedia",
      "items": "Items",
      "active_stock": "Stok aktif",
      "cashier_revenue": "Pendapatan per Kasir",
      "no_cashier_revenue": "Belum ada data pendapatan kasir pada periode ini.",
      "payment_history": "Riwayat Pembayaran",
      "cash": "Tunai",
      "transfer": "Transfer",
      "qris": "Qris",
      "unknown_cashier": "Kasir Tidak Diketahui",
      "general_customer": "Umum",
      "buyer": "Pembeli",
      "cashier": "Kasir",
      "item": "Item",
      "not_found": "Transaksi tidak ditemukan",
      "empty_transaction": "Belum ada transaksi",
      "search_empty":
          "Coba cari dengan pembeli, invoice, metode pembayaran, kasir, atau item lain.",
      "empty_admin": "Data transaksi seluruh kasir akan tampil di sini.",
      "empty_cashier":
          "Data transaksi {name} akan tampil setelah pembayaran berhasil.",
      "transaction_word": "Transaksi",
      "item_sold_lower": "item terjual",
      "product": "Produk",
    },
    "en": {
      "transaction": "Transactions",
      "report": "Reports",
      "admin_scope": "Admin Mode: showing transactions from all cashiers",
      "cashier_scope": "Cashier Mode: showing transactions owned by {name}",
      "search_admin": "Search buyer, invoice, method, cashier, or item",
      "search_cashier": "Search buyer, invoice, method, or item",
      "choose_date": "Choose Date",
      "all_dates": "All Dates",
      "total_store_income": "Total Store Income",
      "my_income": "My Income",
      "total_transaction": "Total Transactions",
      "all_cashiers": "All cashiers",
      "my_transaction": "My transactions",
      "item_sold": "Items Sold",
      "sold": "Sold",
      "total_available_item": "Total Available Items",
      "items": "Items",
      "active_stock": "Active stock",
      "cashier_revenue": "Revenue per Cashier",
      "no_cashier_revenue": "There is no cashier revenue data for this period.",
      "payment_history": "Payment History",
      "cash": "Cash",
      "transfer": "Transfer",
      "qris": "QRIS",
      "unknown_cashier": "Unknown Cashier",
      "general_customer": "General",
      "buyer": "Buyer",
      "cashier": "Cashier",
      "item": "Item",
      "not_found": "Transaction not found",
      "empty_transaction": "No transactions yet",
      "search_empty":
          "Try searching by buyer, invoice, payment method, cashier, or another item.",
      "empty_admin": "Transactions from all cashiers will appear here.",
      "empty_cashier":
          "{name}'s transactions will appear after payment is completed.",
      "transaction_word": "Transactions",
      "item_sold_lower": "items sold",
      "product": "Product",
    },
    "ms": {
      "transaction": "Transaksi",
      "report": "Laporan",
      "admin_scope": "Mode Admin: memaparkan transaksi semua juruwang",
      "cashier_scope": "Mode Juruwang: memaparkan transaksi milik {name}",
      "search_admin": "Cari pembeli, invois, kaedah, juruwang, atau item",
      "search_cashier": "Cari pembeli, invois, kaedah, atau item",
      "choose_date": "Pilih Tarikh",
      "all_dates": "Semua Tarikh",
      "total_store_income": "Jumlah Pendapatan Kedai",
      "my_income": "Pendapatan Saya",
      "total_transaction": "Jumlah Transaksi",
      "all_cashiers": "Semua juruwang",
      "my_transaction": "Transaksi saya",
      "item_sold": "Item Terjual",
      "sold": "Sudah terjual",
      "total_available_item": "Jumlah Item Tersedia",
      "items": "Item",
      "active_stock": "Stok aktif",
      "cashier_revenue": "Pendapatan per Juruwang",
      "no_cashier_revenue":
          "Belum ada data pendapatan juruwang pada tempoh ini.",
      "payment_history": "Sejarah Pembayaran",
      "cash": "Tunai",
      "transfer": "Transfer",
      "qris": "Qris",
      "unknown_cashier": "Juruwang Tidak Diketahui",
      "general_customer": "Umum",
      "buyer": "Pembeli",
      "cashier": "Juruwang",
      "item": "Item",
      "not_found": "Transaksi tidak ditemukan",
      "empty_transaction": "Belum ada transaksi",
      "search_empty":
          "Cuba cari dengan pembeli, invois, kaedah pembayaran, juruwang, atau item lain.",
      "empty_admin": "Data transaksi semua juruwang akan dipaparkan di sini.",
      "empty_cashier":
          "Data transaksi {name} akan dipaparkan selepas pembayaran berjaya.",
      "transaction_word": "Transaksi",
      "item_sold_lower": "item terjual",
      "product": "Produk",
    },
    "ar": {
      "transaction": "المعاملات",
      "report": "التقارير",
      "admin_scope": "وضع المدير: عرض معاملات جميع الكاشير",
      "cashier_scope": "وضع الكاشير: عرض معاملات {name}",
      "search_admin":
          "ابحث عن العميل أو الفاتورة أو الطريقة أو الكاشير أو المنتج",
      "search_cashier": "ابحث عن العميل أو الفاتورة أو الطريقة أو المنتج",
      "choose_date": "اختر التاريخ",
      "all_dates": "كل التواريخ",
      "total_store_income": "إجمالي دخل المتجر",
      "my_income": "دخلي",
      "total_transaction": "إجمالي المعاملات",
      "all_cashiers": "كل الكاشير",
      "my_transaction": "معاملاتي",
      "item_sold": "العناصر المباعة",
      "sold": "تم البيع",
      "total_available_item": "إجمالي العناصر المتاحة",
      "items": "عناصر",
      "active_stock": "المخزون النشط",
      "cashier_revenue": "الإيراد لكل كاشير",
      "no_cashier_revenue": "لا توجد بيانات إيراد للكاشير في هذه الفترة.",
      "payment_history": "سجل الدفع",
      "cash": "نقداً",
      "transfer": "تحويل",
      "qris": "QRIS",
      "unknown_cashier": "كاشير غير معروف",
      "general_customer": "عام",
      "buyer": "المشتري",
      "cashier": "الكاشير",
      "item": "عنصر",
      "not_found": "لم يتم العثور على المعاملة",
      "empty_transaction": "لا توجد معاملات بعد",
      "search_empty":
          "حاول البحث باسم العميل أو الفاتورة أو طريقة الدفع أو الكاشير أو عنصر آخر.",
      "empty_admin": "ستظهر معاملات جميع الكاشير هنا.",
      "empty_cashier": "ستظهر معاملات {name} بعد إتمام الدفع.",
      "transaction_word": "معاملة",
      "item_sold_lower": "عناصر مباعة",
      "product": "منتج",
    },
    "ja": {
      "transaction": "取引",
      "report": "レポート",
      "admin_scope": "管理者モード: すべてのレジ担当者の取引を表示",
      "cashier_scope": "レジモード: {name} の取引を表示",
      "search_admin": "購入者、請求書、方法、レジ担当者、商品を検索",
      "search_cashier": "購入者、請求書、方法、商品を検索",
      "choose_date": "日付を選択",
      "all_dates": "すべての日付",
      "total_store_income": "店舗総収入",
      "my_income": "自分の収入",
      "total_transaction": "総取引数",
      "all_cashiers": "すべてのレジ担当者",
      "my_transaction": "自分の取引",
      "item_sold": "販売商品",
      "sold": "販売済み",
      "total_available_item": "利用可能な商品合計",
      "items": "商品",
      "active_stock": "有効在庫",
      "cashier_revenue": "レジ担当者別収入",
      "no_cashier_revenue": "この期間のレジ担当者収入データはありません。",
      "payment_history": "支払い履歴",
      "cash": "現金",
      "transfer": "振込",
      "qris": "QRIS",
      "unknown_cashier": "不明なレジ担当者",
      "general_customer": "一般",
      "buyer": "購入者",
      "cashier": "レジ担当者",
      "item": "商品",
      "not_found": "取引が見つかりません",
      "empty_transaction": "まだ取引がありません",
      "search_empty": "購入者、請求書、支払い方法、レジ担当者、または商品で検索してください。",
      "empty_admin": "すべてのレジ担当者の取引データがここに表示されます。",
      "empty_cashier": "{name} の取引データは支払い完了後に表示されます。",
      "transaction_word": "取引",
      "item_sold_lower": "販売商品",
      "product": "商品",
    },
    "ko": {
      "transaction": "거래",
      "report": "보고서",
      "admin_scope": "관리자 모드: 모든 계산원의 거래 표시",
      "cashier_scope": "계산원 모드: {name}의 거래 표시",
      "search_admin": "구매자, 인보이스, 결제수단, 계산원 또는 상품 검색",
      "search_cashier": "구매자, 인보이스, 결제수단 또는 상품 검색",
      "choose_date": "날짜 선택",
      "all_dates": "전체 날짜",
      "total_store_income": "매장 총수입",
      "my_income": "내 수입",
      "total_transaction": "총 거래",
      "all_cashiers": "전체 계산원",
      "my_transaction": "내 거래",
      "item_sold": "판매 상품",
      "sold": "판매됨",
      "total_available_item": "사용 가능한 총 상품",
      "items": "상품",
      "active_stock": "활성 재고",
      "cashier_revenue": "계산원별 수입",
      "no_cashier_revenue": "이 기간의 계산원 수입 데이터가 없습니다.",
      "payment_history": "결제 내역",
      "cash": "현금",
      "transfer": "송금",
      "qris": "QRIS",
      "unknown_cashier": "알 수 없는 계산원",
      "general_customer": "일반",
      "buyer": "구매자",
      "cashier": "계산원",
      "item": "상품",
      "not_found": "거래를 찾을 수 없습니다",
      "empty_transaction": "아직 거래가 없습니다",
      "search_empty": "구매자, 인보이스, 결제수단, 계산원 또는 다른 상품으로 검색해 보세요.",
      "empty_admin": "모든 계산원의 거래 데이터가 여기에 표시됩니다.",
      "empty_cashier": "{name}의 거래 데이터는 결제 완료 후 표시됩니다.",
      "transaction_word": "거래",
      "item_sold_lower": "판매 상품",
      "product": "상품",
    },
    "zh": {
      "transaction": "交易",
      "report": "报表",
      "admin_scope": "管理员模式：显示所有收银员的交易数据",
      "cashier_scope": "收银员模式：显示 {name} 的交易数据",
      "search_admin": "搜索买家、发票、方式、收银员或商品",
      "search_cashier": "搜索买家、发票、方式或商品",
      "choose_date": "选择日期",
      "all_dates": "全部日期",
      "total_store_income": "门店总收入",
      "my_income": "我的收入",
      "total_transaction": "总交易",
      "all_cashiers": "所有收银员",
      "my_transaction": "我的交易",
      "item_sold": "已售商品",
      "sold": "已售",
      "total_available_item": "可用商品总数",
      "items": "商品",
      "active_stock": "启用库存",
      "cashier_revenue": "按收银员收入",
      "no_cashier_revenue": "该期间暂无收银员收入数据。",
      "payment_history": "付款记录",
      "cash": "现金",
      "transfer": "转账",
      "qris": "QRIS",
      "unknown_cashier": "未知收银员",
      "general_customer": "普通",
      "buyer": "买家",
      "cashier": "收银员",
      "item": "商品",
      "not_found": "未找到交易",
      "empty_transaction": "暂无交易",
      "search_empty": "请尝试按买家、发票、付款方式、收银员或其他商品搜索。",
      "empty_admin": "所有收银员的交易数据将显示在这里。",
      "empty_cashier": "{name} 的交易数据将在付款成功后显示。",
      "transaction_word": "交易",
      "item_sold_lower": "已售商品",
      "product": "商品",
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
    loadDataUtama();
  }

  @override
  void dispose() {
    transactionSearchController.dispose();
    super.dispose();
  }

  Future<void> loadDataUtama() async {
    final prefs = await SharedPreferences.getInstance();

    final transaksi = await LocalTransaksiService.loadTransaksi();
    final produk = await LocalDataService.loadProduk();

    if (!mounted) return;

    setState(() {
      namaAkunAktif =
          prefs.getString("nama_akun_aktif") ??
          prefs.getString("kasir_aktif") ??
          "Pengguna";

      roleAktif = prefs.getString("role_aktif") ?? "kasir";
      bahasaAktif = prefs.getString("bahasa_aktif") ?? "id";

      transaksiData =
          transaksi.map((item) {
            return Map<String, dynamic>.from(item);
          }).toList();

      produkData =
          produk.map((item) {
            return Map<String, dynamic>.from(item);
          }).toList();

      isLoading = false;
    });
  }

  int toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();

    if (value is String) {
      final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
      return int.tryParse(cleanValue) ?? defaultValue;
    }

    return defaultValue;
  }

  bool toBool(dynamic value, {bool defaultValue = true}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is int) return value == 1;

    if (value is String) {
      final lower = value.toLowerCase().trim();

      if (lower == "true" || lower == "1" || lower == "yes") {
        return true;
      }

      if (lower == "false" || lower == "0" || lower == "no") {
        return false;
      }
    }

    return defaultValue;
  }

  String rupiah(int value) {
    return "Rp ${formatRupiah.format(value)}";
  }

  DateTime parseTanggal(dynamic value) {
    if (value == null) return DateTime.now();

    final parsed = DateTime.tryParse(value.toString());

    return parsed ?? DateTime.now();
  }

  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int getStokProduk(Map<String, dynamic> produk) {
    return toInt(
      produk["stok"] ?? produk["stock"] ?? produk["jumlah"],
      defaultValue: 0,
    );
  }

  int get totalItemTersedia {
    return produkData
        .where((produk) {
          return toBool(produk["isActive"], defaultValue: true);
        })
        .fold(0, (sum, produk) {
          return sum + getStokProduk(produk);
        });
  }

  String getMetodePembayaran(Map<String, dynamic> transaksi) {
    return transaksi["metodePembayaran"]?.toString() ?? "Cash";
  }

  String displayMetodePembayaran(String metode) {
    final lower = metode.toLowerCase();

    if (lower.contains("cash") || lower.contains("tunai")) {
      return t("cash");
    }

    if (lower.contains("transfer")) {
      return t("transfer");
    }

    if (lower.contains("qris") || lower.contains("qr")) {
      return t("qris");
    }

    return metode;
  }

  String getNamaKasir(Map<String, dynamic> transaksi) {
    final String kasir = transaksi["kasir"]?.toString().trim() ?? "";

    if (kasir.isEmpty) {
      return t("unknown_cashier");
    }

    return kasir;
  }

  IconData getPaymentIcon(String metode) {
    final lower = metode.toLowerCase();

    if (lower.contains("transfer")) {
      return Icons.account_balance_rounded;
    }

    if (lower.contains("qris") || lower.contains("qr")) {
      return Icons.qr_code_scanner_rounded;
    }

    return Icons.account_balance_wallet_outlined;
  }

  String getInvoiceId(Map<String, dynamic> transaksi) {
    final id = transaksi["id"]?.toString() ?? "";

    if (id.isEmpty) {
      return "INV-${DateTime.now().millisecondsSinceEpoch}";
    }

    return "INV-$id";
  }

  List<Map<String, dynamic>> get transaksiSesuaiHakAkses {
    if (isAdmin) {
      return transaksiData;
    }

    return transaksiData.where((transaksi) {
      return getNamaKasir(transaksi) == namaAkunAktif;
    }).toList();
  }

  List<Map<String, dynamic>> get transaksiTanggalTerpilih {
    return transaksiSesuaiHakAkses.where((transaksi) {
      final tanggal = parseTanggal(transaksi["tanggal"]);
      return isSameDate(tanggal, selectedDate);
    }).toList();
  }

  List<Map<String, dynamic>> get filteredTransactions {
    final query = transactionSearchQuery.trim().toLowerCase();
    final data = transaksiTanggalTerpilih;

    if (query.isEmpty) return data;

    return data.where((transaksi) {
      final invoice = getInvoiceId(transaksi).toLowerCase();
      final customer =
          transaksi["namaPelanggan"]?.toString().toLowerCase() ?? "";
      final metode = getMetodePembayaran(transaksi).toLowerCase();
      final kasir = getNamaKasir(transaksi).toLowerCase();
      final total = rupiah(toInt(transaksi["total"])).toLowerCase();

      final items = ((transaksi["items"] as List?) ?? [])
          .map((item) {
            final map = Map<String, dynamic>.from(item);
            return map["nama"]?.toString().toLowerCase() ?? "";
          })
          .join(" ");

      return invoice.contains(query) ||
          customer.contains(query) ||
          metode.contains(query) ||
          total.contains(query) ||
          items.contains(query) ||
          kasir.contains(query);
    }).toList();
  }

  List<Map<String, dynamic>> get laporanTanggalTerpilih {
    final data = transaksiSesuaiHakAkses;

    if (selectedReportDate == null) {
      return data;
    }

    return data.where((transaksi) {
      final tanggal = parseTanggal(transaksi["tanggal"]);
      return isSameDate(tanggal, selectedReportDate!);
    }).toList();
  }

  int get totalPendapatan {
    return laporanTanggalTerpilih.fold(
      0,
      (sum, transaksi) => sum + toInt(transaksi["total"]),
    );
  }

  int get totalTransaksi {
    return laporanTanggalTerpilih.length;
  }

  int get totalItemTerjual {
    return laporanTanggalTerpilih.fold(
      0,
      (sum, transaksi) => sum + toInt(transaksi["totalItem"]),
    );
  }

  double get transaksiProgress {
    if (transaksiSesuaiHakAkses.isEmpty) return 0.0;

    final value = totalTransaksi / transaksiSesuaiHakAkses.length;
    return value.clamp(0.0, 1.0);
  }

  double get itemTerjualProgress {
    final totalGabungan = totalItemTerjual + totalItemTersedia;

    if (totalGabungan <= 0) return 0.0;

    final value = totalItemTerjual / totalGabungan;
    return value.clamp(0.0, 1.0);
  }

  int jumlahTransaksiMetode(String metode) {
    return laporanTanggalTerpilih.where((transaksi) {
      return getMetodePembayaran(transaksi).toLowerCase() ==
          metode.toLowerCase();
    }).length;
  }

  List<Map<String, dynamic>> get pendapatanPerKasir {
    final Map<String, Map<String, dynamic>> ringkasan = {};

    for (final transaksi in laporanTanggalTerpilih) {
      final String namaKasir = getNamaKasir(transaksi);
      final int total = toInt(transaksi["total"]);
      final int item = toInt(transaksi["totalItem"]);

      if (!ringkasan.containsKey(namaKasir)) {
        ringkasan[namaKasir] = {
          "namaKasir": namaKasir,
          "pendapatan": 0,
          "transaksi": 0,
          "itemTerjual": 0,
        };
      }

      ringkasan[namaKasir]!["pendapatan"] =
          toInt(ringkasan[namaKasir]!["pendapatan"]) + total;

      ringkasan[namaKasir]!["transaksi"] =
          toInt(ringkasan[namaKasir]!["transaksi"]) + 1;

      ringkasan[namaKasir]!["itemTerjual"] =
          toInt(ringkasan[namaKasir]!["itemTerjual"]) + item;
    }

    final result =
        ringkasan.values.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

    result.sort((a, b) {
      return toInt(b["pendapatan"]).compareTo(toInt(a["pendapatan"]));
    });

    return result;
  }

  double get screenWidth => MediaQuery.of(context).size.width;

  bool get isSmallDevice => screenWidth < 380;

  bool get isMediumDevice => screenWidth >= 380 && screenWidth < 430;

  bool get isTablet => screenWidth >= 700;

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
    final factor = responsiveValue(small: 0.92, medium: 0.97, large: 1.00);

    return (value * factor).sp;
  }

  double get horizontalPadding {
    if (isTablet) return 28.w;
    return responsiveValue(small: 14, medium: 16, large: 18).w;
  }

  double get maxContentWidth {
    if (isTablet) return 560.w;
    return double.infinity;
  }

  double get appBarHeight {
    return responsiveValue(small: 56, medium: 58, large: 60).h;
  }

  double get tabHeight {
    return responsiveValue(small: 46, medium: 48, large: 50).h;
  }

  double get searchFieldHeight {
    return responsiveValue(small: 50, medium: 52, large: 54).h;
  }

  double get dateFieldHeight {
    return responsiveValue(small: 46, medium: 48, large: 50).h;
  }

  double get cardRadius {
    return responsiveValue(small: 16, medium: 17, large: 18).r;
  }

  List<BoxShadow> get softSurfaceShadow {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.055),
        blurRadius: 15.r,
        spreadRadius: 0,
        offset: Offset(0, 6.h),
      ),
    ];
  }

  List<BoxShadow> get softSmallShadow {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.045),
        blurRadius: 12.r,
        spreadRadius: 0,
        offset: Offset(0, 4.h),
      ),
    ];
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

  Future<void> pickTransactionDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(fontFamily: appFont),
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
              onPrimary: Colors.white,
              onSurface: textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  Future<void> pickReportDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedReportDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(fontFamily: appFont),
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
              onPrimary: Colors.white,
              onSurface: textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedReportDate = result;
      });
    }
  }

  void handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }

    Navigator.maybePop(context);
  }

  void resetFilterLaporan() {
    setState(() {
      selectedReportDate = null;
    });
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
          bottom: false,
          child: Column(
            children: [
              buildAppBar(),
              Expanded(
                child: RefreshIndicator(
                  color: primaryBlue,
                  onRefresh: loadDataUtama,
                  child:
                      isLoading
                          ? buildLoadingBody()
                          : selectedTab == 0
                          ? buildTransactionBody()
                          : buildLaporanBody(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLoadingBody() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 180.h),
        Center(
          child: CircularProgressIndicator(
            color: primaryBlue,
            strokeWidth: 2.6.w,
          ),
        ),
      ],
    );
  }

  Widget buildAppBar() {
    return Container(
      width: double.infinity,
      height: appBarHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: softSmallShadow,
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
            selectedTab == 0 ? t("transaction") : t("report"),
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

  Widget buildTransactionBody() {
    final visibleTransactions = filteredTransactions;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        20.h,
        horizontalPadding,
        28.h,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            children: [
              buildScopeInfoCard(),
              SizedBox(height: 14.h),
              buildTabSwitcher(),
              SizedBox(height: 18.h),
              buildTransactionSearchField(),
              SizedBox(height: 12.h),
              buildTransactionDateField(),
              SizedBox(height: 20.h),
              if (visibleTransactions.isEmpty)
                buildEmptyTransactionResult()
              else
                ListView.separated(
                  itemCount: visibleTransactions.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (context, index) {
                    return SizedBox(height: 14.h);
                  },
                  itemBuilder: (context, index) {
                    return buildTransactionCard(visibleTransactions[index]);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLaporanBody() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14.h,
        horizontalPadding,
        28.h,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildScopeInfoCard(),
              SizedBox(height: 14.h),
              buildTabSwitcher(),
              SizedBox(height: 14.h),
              buildReportDateField(),
              SizedBox(height: 14.h),
              buildIncomeCard(),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    child: buildMiniSummaryCard(
                      title: t("total_transaction"),
                      value: "$totalTransaksi",
                      caption:
                          selectedReportDate == null
                              ? isAdmin
                                  ? t("all_cashiers")
                                  : t("my_transaction")
                              : shortDateFormat.format(selectedReportDate!),
                      progressWidth: transaksiProgress,
                      icon: Icons.receipt_long_outlined,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: buildMiniSummaryCard(
                      title: t("item_sold"),
                      value: "$totalItemTerjual",
                      caption: t("sold"),
                      progressWidth: itemTerjualProgress,
                      icon: Icons.shopping_bag_outlined,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              buildAvailableItemCard(),
              if (isAdmin) ...[
                SizedBox(height: 18.h),
                buildPendapatanPerKasirSection(),
              ],
              SizedBox(height: 18.h),
              Text(
                t("payment_history"),
                style: appTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: primaryBlue,
                  height: 1.15,
                ),
              ),
              SizedBox(height: 10.h),
              const Divider(height: 1, thickness: 1, color: softDividerColor),
              buildPaymentHistoryItem(
                icon: Icons.payments,
                title: t("cash"),
                subtitle:
                    "${jumlahTransaksiMetode("Cash")} ${t("transaction_word")}",
              ),
              const Divider(height: 1, thickness: 1, color: softDividerColor),
              buildPaymentHistoryItem(
                icon: Icons.send,
                title: t("transfer"),
                subtitle:
                    "${jumlahTransaksiMetode("Transfer")} ${t("transaction_word")}",
              ),
              const Divider(height: 1, thickness: 1, color: softDividerColor),
              buildPaymentHistoryItem(
                icon: Icons.qr_code_scanner_rounded,
                title: t("qris"),
                subtitle:
                    "${jumlahTransaksiMetode("Qris")} ${t("transaction_word")}",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildScopeInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isAdmin ? warningSoft : softBlueBackground,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            isAdmin
                ? Icons.admin_panel_settings_outlined
                : Icons.badge_outlined,
            color: isAdmin ? warningOrange : primaryBlue,
            size: 21.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              isAdmin
                  ? t("admin_scope")
                  : tr("cashier_scope", params: {"name": namaAkunAktif}),
              style: appTextStyle(
                fontSize: 12.8,
                fontWeight: FontWeight.w600,
                color: isAdmin ? warningOrange : primaryBlue,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildIncomeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: softSurfaceShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAdmin ? t("total_store_income") : t("my_income"),
            style: appTextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            rupiah(totalPendapatan),
            style: appTextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMiniSummaryCard({
    required String title,
    required String value,
    required String caption,
    required double progressWidth,
    required IconData icon,
  }) {
    final safeProgress = progressWidth.clamp(0.0, 1.0);

    return Container(
      height: 108.h,
      padding: EdgeInsets.fromLTRB(13.w, 11.h, 13.w, 11.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: softSmallShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 27.w,
                height: 27.w,
                decoration: BoxDecoration(
                  color: softBlueBackground,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(icon, color: primaryBlue, size: 16.sp),
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appTextStyle(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w500,
                    color: textDark,
                    height: 1.05,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 7.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textDark,
              height: 1,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: textGrey,
              height: 1,
            ),
          ),
          SizedBox(height: 9.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(99.r),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 5.h,
                  color: const Color(0xffE5EAF3),
                ),
                FractionallySizedBox(
                  widthFactor: safeProgress,
                  child: Container(height: 5.h, color: primaryBlue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvailableItemCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: softSmallShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: softBlueBackground,
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: primaryBlue,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("total_available_item"),
                  style: appTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: textDark,
                    height: 1.05,
                  ),
                ),
                SizedBox(height: 7.h),
                RichText(
                  text: TextSpan(
                    style: appTextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      height: 1,
                    ),
                    children: [
                      TextSpan(text: "$totalItemTersedia "),
                      TextSpan(
                        text: t("items"),
                        style: appTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: textGrey,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(
            t("active_stock"),
            style: appTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: primaryBlue,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPendapatanPerKasirSection() {
    final data = pendapatanPerKasir;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t("cashier_revenue"),
          style: appTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: primaryBlue,
            height: 1.15,
          ),
        ),
        SizedBox(height: 12.h),
        if (data.isEmpty)
          buildEmptyCashierRevenue()
        else
          ListView.separated(
            itemCount: data.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (context, index) {
              return SizedBox(height: 12.h);
            },
            itemBuilder: (context, index) {
              return buildCashierRevenueCard(data[index]);
            },
          ),
      ],
    );
  }

  Widget buildCashierRevenueCard(Map<String, dynamic> data) {
    final String namaKasir = data["namaKasir"]?.toString() ?? t("cashier");
    final int pendapatan = toInt(data["pendapatan"]);
    final int transaksi = toInt(data["transaksi"]);
    final int itemTerjual = toInt(data["itemTerjual"]);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: softSmallShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              color: softBlueBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              namaKasir.trim().isEmpty ? "K" : namaKasir[0].toUpperCase(),
              style: appTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primaryBlue,
              ),
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaKasir,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appTextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "$transaksi ${t("transaction_word")} • $itemTerjual ${t("item_sold_lower")}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            rupiah(pendapatan),
            textAlign: TextAlign.right,
            style: appTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: successGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyCashierRevenue() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: softSmallShadow,
      ),
      child: Text(
        t("no_cashier_revenue"),
        textAlign: TextAlign.center,
        style: appTextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textGrey,
          height: 1.35,
        ),
      ),
    );
  }

  Widget buildTabSwitcher() {
    return Row(
      children: [
        Expanded(
          child: buildTabButton(
            title: t("transaction"),
            isActive: selectedTab == 0,
            onTap: () {
              setState(() {
                selectedTab = 0;
              });
            },
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: buildTabButton(
            title: t("report"),
            isActive: selectedTab == 1,
            onTap: () {
              setState(() {
                selectedTab = 1;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget buildTabButton({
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
          height: tabHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: softSmallShadow,
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

  Widget buildTransactionSearchField() {
    return Container(
      height: searchFieldHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: softSmallShadow,
      ),
      child: TextField(
        controller: transactionSearchController,
        onChanged: (value) {
          setState(() {
            transactionSearchQuery = value;
          });
        },
        textInputAction: TextInputAction.search,
        style: appTextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textDark,
          height: 1,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          isCollapsed: true,
          contentPadding: EdgeInsets.symmetric(vertical: 17.h),
          hintText: isAdmin ? t("search_admin") : t("search_cashier"),
          hintStyle: appTextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: textLightGrey,
            height: 1,
          ),
          prefixIcon: SizedBox(
            width: 46.w,
            child: Center(
              child: Icon(
                Icons.search_rounded,
                color: primaryBlue,
                size: 23.sp,
              ),
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: 46.w,
            minHeight: searchFieldHeight,
          ),
          suffixIcon:
              transactionSearchQuery.trim().isEmpty
                  ? null
                  : GestureDetector(
                    onTap: () {
                      setState(() {
                        transactionSearchController.clear();
                        transactionSearchQuery = "";
                      });
                    },
                    child: SizedBox(
                      width: 42.w,
                      child: Center(
                        child: Icon(
                          Icons.close_rounded,
                          color: textGrey,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
          suffixIconConstraints: BoxConstraints(
            minWidth: 42.w,
            minHeight: searchFieldHeight,
          ),
        ),
      ),
    );
  }

  Widget buildTransactionDateField() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: pickTransactionDate,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          height: dateFieldHeight,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: softSmallShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: softBlueBackground,
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: primaryBlue,
                  size: 19.sp,
                ),
              ),
              SizedBox(width: 11.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t("choose_date"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: textGrey,
                        height: 1,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      shortDateFormat.format(selectedDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textDark,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: textGrey,
                size: 23.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildReportDateField() {
    return Row(
      children: [
        Expanded(
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            child: InkWell(
              onTap: pickReportDate,
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                height: dateFieldHeight,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: softSmallShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedReportDate == null
                            ? t("all_dates")
                            : shortDateFormat.format(selectedReportDate!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color:
                              selectedReportDate == null ? textGrey : textDark,
                          height: 1,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_month_rounded,
                      color: textDark,
                      size: 19.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (selectedReportDate != null) ...[
          SizedBox(width: 10.w),
          GestureDetector(
            onTap: resetFilterLaporan,
            child: Container(
              width: dateFieldHeight,
              height: dateFieldHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: softSmallShadow,
              ),
              child: Icon(Icons.close_rounded, color: primaryBlue, size: 22.sp),
            ),
          ),
        ],
      ],
    );
  }

  Widget buildPaymentHistoryItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: const BoxDecoration(
              color: lightBlueCircle,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: appTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTransactionCard(Map<String, dynamic> transaksi) {
    final tanggal = parseTanggal(transaksi["tanggal"]);
    final metode = getMetodePembayaran(transaksi);
    final kasir = getNamaKasir(transaksi);

    final items =
        ((transaksi["items"] as List?) ?? []).map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

    final total = toInt(transaksi["total"]);

    final customerName =
        transaksi["namaPelanggan"]?.toString().trim().isEmpty ?? true
            ? t("general_customer")
            : transaksi["namaPelanggan"].toString();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        responsiveValue(small: 14, medium: 15, large: 16).w,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: softSurfaceShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTransactionHeader(
            invoiceId: getInvoiceId(transaksi),
            tanggal: tanggal,
            customerName: customerName,
            metode: metode,
            kasir: kasir,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: const Divider(
              height: 1,
              thickness: 1,
              color: softDividerColor,
            ),
          ),
          Text(
            "${items.length} ${t("item")}:",
            style: appTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textGrey,
              height: 1,
            ),
          ),
          SizedBox(height: 9.h),
          ...items.map((item) {
            final nama = item["nama"]?.toString() ?? t("product");
            final qty = toInt(item["qty"], defaultValue: 1);

            return Padding(
              padding: EdgeInsets.only(bottom: 5.h),
              child: Text(
                "$qty X $nama",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: textDark,
                  height: 1.15,
                ),
              ),
            );
          }),
          SizedBox(height: 5.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              rupiah(total),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appTextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w700,
                color: primaryBlue,
                height: 1,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: const Divider(
              height: 1,
              thickness: 1,
              color: softDividerColor,
            ),
          ),
          Row(
            children: [
              Icon(getPaymentIcon(metode), color: primaryBlue, size: 18.sp),
              SizedBox(width: 7.w),
              Text(
                displayMetodePembayaran(metode),
                style: appTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTransactionHeader({
    required String invoiceId,
    required DateTime tanggal,
    required String customerName,
    required String metode,
    required String kasir,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: responsiveValue(small: 46, medium: 48, large: 50).w,
          height: responsiveValue(small: 46, medium: 48, large: 50).w,
          decoration: const BoxDecoration(
            color: softBlueBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(getPaymentIcon(metode), color: primaryBlue, size: 23.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                invoiceId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textDark,
                  height: 1.15,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "${longDateFormat.format(tanggal)} • ${timeFormat.format(tanggal)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "${t("buyer")}: $customerName",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "${t("cashier")}: $kasir",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appTextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildEmptyTransactionResult() {
    final bool hasSearch = transactionSearchQuery.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: softSmallShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: const BoxDecoration(
              color: softBlueBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasSearch
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              color: primaryBlue,
              size: 29.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            hasSearch ? t("not_found") : t("empty_transaction"),
            textAlign: TextAlign.center,
            style: appTextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: textDark,
              height: 1.2,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            hasSearch
                ? t("search_empty")
                : isAdmin
                ? t("empty_admin")
                : tr("empty_cashier", params: {"name": namaAkunAktif}),
            textAlign: TextAlign.center,
            style: appTextStyle(
              fontSize: 12.8,
              fontWeight: FontWeight.w400,
              color: textGrey,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
