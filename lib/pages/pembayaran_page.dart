import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_data_service.dart';
import '../services/local_transaksi_service.dart';
import 'struk_page.dart';

const String appFont = "Poppins";

class PembayaranPage extends StatefulWidget {
  final int total;
  final List<Map<String, dynamic>> cart;

  const PembayaranPage({super.key, required this.total, required this.cart});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  final formatRupiah = NumberFormat("#,###", "id_ID");

  int selectedPaymentIndex = 0;
  int selectedCashIndex = -1;

  final TextEditingController namaController = TextEditingController();
  final TextEditingController memberController = TextEditingController();
  final TextEditingController uangDiterimaController = TextEditingController();

  int uangDiterima = 0;
  bool isFormattingUang = false;
  bool isSaving = false;

  String bahasaAktif = "id";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F5F7);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color hintGrey = Color(0xff9CA3AF);

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "payment_process": "Proses Pembayaran",
      "order_summary": "Ringkasan Pesanan",
      "total_item": "Total Item",
      "subtotal": "Subtotal",
      "tax": "Pajak (10%)",
      "total": "Total",
      "customer_info": "Informasi Pelanggan",
      "customer_name": "Nama Pelanggan",
      "member_number": "Nomor Member",
      "payment_method": "Metode Pembayaran",
      "cash": "Cash",
      "transfer": "Transfer",
      "qris": "Qris",
      "received_money": "Nominal Uang Diterima",
      "exact_money": "Uang Pas",
      "manual_money_hint": "Ketik manual uang yang diterima",
      "change_total": "Total Pengembalian",
      "paid": "Sudah Bayar",
      "cart_empty": "Keranjang masih kosong",
      "money_less": "Uang diterima kurang dari total pembayaran",
      "unknown_cashier": "Kasir Tidak Diketahui",
      "product": "Produk",
      "product_not_found": "Produk {product} tidak ditemukan di data stok.",
      "stock_not_enough": "Stok {product} tidak cukup. Stok tersedia: {stock}",
    },
    "en": {
      "payment_process": "Payment Process",
      "order_summary": "Order Summary",
      "total_item": "Total Items",
      "subtotal": "Subtotal",
      "tax": "Tax (10%)",
      "total": "Total",
      "customer_info": "Customer Information",
      "customer_name": "Customer Name",
      "member_number": "Member Number",
      "payment_method": "Payment Method",
      "cash": "Cash",
      "transfer": "Transfer",
      "qris": "QRIS",
      "received_money": "Received Amount",
      "exact_money": "Exact Amount",
      "manual_money_hint": "Type received amount manually",
      "change_total": "Total Change",
      "paid": "Paid",
      "cart_empty": "Cart is still empty",
      "money_less": "Received amount is less than total payment",
      "unknown_cashier": "Unknown Cashier",
      "product": "Product",
      "product_not_found": "Product {product} was not found in stock data.",
      "stock_not_enough":
          "{product} stock is not enough. Available stock: {stock}",
    },
    "ms": {
      "payment_process": "Proses Pembayaran",
      "order_summary": "Ringkasan Pesanan",
      "total_item": "Jumlah Item",
      "subtotal": "Subtotal",
      "tax": "Cukai (10%)",
      "total": "Jumlah",
      "customer_info": "Maklumat Pelanggan",
      "customer_name": "Nama Pelanggan",
      "member_number": "Nombor Ahli",
      "payment_method": "Kaedah Pembayaran",
      "cash": "Tunai",
      "transfer": "Transfer",
      "qris": "Qris",
      "received_money": "Nominal Wang Diterima",
      "exact_money": "Wang Pas",
      "manual_money_hint": "Taip manual wang yang diterima",
      "change_total": "Jumlah Baki",
      "paid": "Sudah Bayar",
      "cart_empty": "Troli masih kosong",
      "money_less": "Wang diterima kurang daripada jumlah bayaran",
      "unknown_cashier": "Juruwang Tidak Diketahui",
      "product": "Produk",
      "product_not_found": "Produk {product} tidak ditemukan dalam data stok.",
      "stock_not_enough":
          "Stok {product} tidak mencukupi. Stok tersedia: {stock}",
    },
    "ar": {
      "payment_process": "معالجة الدفع",
      "order_summary": "ملخص الطلب",
      "total_item": "إجمالي العناصر",
      "subtotal": "المجموع الفرعي",
      "tax": "الضريبة (10%)",
      "total": "الإجمالي",
      "customer_info": "معلومات العميل",
      "customer_name": "اسم العميل",
      "member_number": "رقم العضوية",
      "payment_method": "طريقة الدفع",
      "cash": "نقداً",
      "transfer": "تحويل",
      "qris": "QRIS",
      "received_money": "المبلغ المستلم",
      "exact_money": "المبلغ بالضبط",
      "manual_money_hint": "اكتب المبلغ المستلم يدوياً",
      "change_total": "إجمالي الباقي",
      "paid": "تم الدفع",
      "cart_empty": "السلة لا تزال فارغة",
      "money_less": "المبلغ المستلم أقل من إجمالي الدفع",
      "unknown_cashier": "كاشير غير معروف",
      "product": "منتج",
      "product_not_found": "المنتج {product} غير موجود في بيانات المخزون.",
      "stock_not_enough": "مخزون {product} غير كافٍ. المخزون المتاح: {stock}",
    },
    "ja": {
      "payment_process": "支払い処理",
      "order_summary": "注文概要",
      "total_item": "合計商品数",
      "subtotal": "小計",
      "tax": "税 (10%)",
      "total": "合計",
      "customer_info": "顧客情報",
      "customer_name": "顧客名",
      "member_number": "会員番号",
      "payment_method": "支払い方法",
      "cash": "現金",
      "transfer": "振込",
      "qris": "QRIS",
      "received_money": "受け取った金額",
      "exact_money": "ちょうどの金額",
      "manual_money_hint": "受け取った金額を手入力",
      "change_total": "お釣り合計",
      "paid": "支払い済み",
      "cart_empty": "カートはまだ空です",
      "money_less": "受け取った金額が合計支払い額より少ないです",
      "unknown_cashier": "不明なレジ担当者",
      "product": "商品",
      "product_not_found": "商品 {product} は在庫データに見つかりません。",
      "stock_not_enough": "{product} の在庫が不足しています。在庫数: {stock}",
    },
    "ko": {
      "payment_process": "결제 진행",
      "order_summary": "주문 요약",
      "total_item": "총 상품",
      "subtotal": "소계",
      "tax": "세금 (10%)",
      "total": "총액",
      "customer_info": "고객 정보",
      "customer_name": "고객 이름",
      "member_number": "회원 번호",
      "payment_method": "결제 수단",
      "cash": "현금",
      "transfer": "송금",
      "qris": "QRIS",
      "received_money": "받은 금액",
      "exact_money": "정확한 금액",
      "manual_money_hint": "받은 금액을 직접 입력",
      "change_total": "거스름돈 합계",
      "paid": "결제 완료",
      "cart_empty": "장바구니가 비어 있습니다",
      "money_less": "받은 금액이 총 결제 금액보다 적습니다",
      "unknown_cashier": "알 수 없는 계산원",
      "product": "상품",
      "product_not_found": "상품 {product}을(를) 재고 데이터에서 찾을 수 없습니다.",
      "stock_not_enough": "{product} 재고가 부족합니다. 사용 가능 재고: {stock}",
    },
    "zh": {
      "payment_process": "处理付款",
      "order_summary": "订单摘要",
      "total_item": "商品总数",
      "subtotal": "小计",
      "tax": "税 (10%)",
      "total": "总计",
      "customer_info": "客户信息",
      "customer_name": "客户姓名",
      "member_number": "会员号码",
      "payment_method": "付款方式",
      "cash": "现金",
      "transfer": "转账",
      "qris": "QRIS",
      "received_money": "收到金额",
      "exact_money": "正好金额",
      "manual_money_hint": "手动输入收到的金额",
      "change_total": "找零总额",
      "paid": "已付款",
      "cart_empty": "购物车还是空的",
      "money_less": "收到的金额少于总付款",
      "unknown_cashier": "未知收银员",
      "product": "商品",
      "product_not_found": "商品 {product} 未在库存数据中找到。",
      "stock_not_enough": "{product} 库存不足。可用库存：{stock}",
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

  int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();

    if (value is String) {
      final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
      return int.tryParse(cleanValue) ?? defaultValue;
    }

    return defaultValue;
  }

  int get totalItem {
    return widget.cart.fold(
      0,
      (sum, item) => sum + _toInt(item["qty"], defaultValue: 1),
    );
  }

  int get subtotal => widget.total;

  int get pajak {
    return (subtotal * 0.10).round();
  }

  int get totalBayar {
    return subtotal + pajak;
  }

  int get totalKembalian {
    final hasil = uangDiterima - totalBayar;
    return hasil < 0 ? 0 : hasil;
  }

  String rupiah(int value) {
    return "Rp ${formatRupiah.format(value)}";
  }

  int parseRupiahInput(String value) {
    final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleanValue) ?? 0;
  }

  String formatInputRupiah(int value) {
    if (value <= 0) return "";
    return "Rp ${formatRupiah.format(value)}";
  }

  void formatUangDiterimaManual(String value) {
    if (isFormattingUang) return;

    final nominal = parseRupiahInput(value);

    setState(() {
      selectedCashIndex = -1;
      uangDiterima = nominal;
    });

    final formattedText = formatInputRupiah(nominal);

    isFormattingUang = true;

    uangDiterimaController.value = TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );

    isFormattingUang = false;
  }

  void pilihNominalCepat(int index, int nominal) {
    setState(() {
      selectedCashIndex = index;
      uangDiterima = nominal;
      uangDiterimaController.text = rupiah(nominal);
      uangDiterimaController.selection = TextSelection.fromPosition(
        TextPosition(offset: uangDiterimaController.text.length),
      );
    });
  }

  void pilihUangPas() {
    setState(() {
      selectedCashIndex = 2;
      uangDiterima = totalBayar;
      uangDiterimaController.text = rupiah(totalBayar);
      uangDiterimaController.selection = TextSelection.fromPosition(
        TextPosition(offset: uangDiterimaController.text.length),
      );
    });
  }

  String get metodePembayaran {
    if (selectedPaymentIndex == 1) return "Transfer";
    if (selectedPaymentIndex == 2) return "Qris";
    return "Cash";
  }

  String labelMetodePembayaran(int index) {
    if (index == 1) return t("transfer");
    if (index == 2) return t("qris");
    return t("cash");
  }

  String _normalizeText(dynamic value) {
    return (value ?? "").toString().trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
  }

  String _namaProdukDariCart(Map<String, dynamic> item) {
    return item["nama"]?.toString() ??
        item["nama_produk"]?.toString() ??
        item["name"]?.toString() ??
        t("product");
  }

  int _ambilStokProduk(Map<String, dynamic> produk) {
    if (produk.containsKey("stok")) {
      return _toInt(produk["stok"]);
    }

    if (produk.containsKey("stock")) {
      return _toInt(produk["stock"]);
    }

    if (produk.containsKey("jumlah_stok")) {
      return _toInt(produk["jumlah_stok"]);
    }

    return 0;
  }

  void _ubahStokProduk(Map<String, dynamic> produk, int stokBaru) {
    if (produk.containsKey("stok")) {
      produk["stok"] = stokBaru;
      return;
    }

    if (produk.containsKey("stock")) {
      produk["stock"] = stokBaru;
      return;
    }

    if (produk.containsKey("jumlah_stok")) {
      produk["jumlah_stok"] = stokBaru;
      return;
    }

    produk["stok"] = stokBaru;
  }

  bool _samaDenganProdukCart({
    required Map<String, dynamic> produk,
    required Map<String, dynamic> itemCart,
  }) {
    const List<String> keyId = [
      "id",
      "id_produk",
      "produk_id",
      "kode_produk",
      "kode",
      "barcode",
    ];

    for (final key in keyId) {
      final String nilaiCart = (itemCart[key] ?? "").toString().trim();
      final String nilaiProduk = (produk[key] ?? "").toString().trim();

      if (nilaiCart.isNotEmpty &&
          nilaiProduk.isNotEmpty &&
          nilaiCart == nilaiProduk) {
        return true;
      }
    }

    final String namaCart = _normalizeText(
      itemCart["nama"] ?? itemCart["nama_produk"] ?? itemCart["name"],
    );

    final String namaProduk = _normalizeText(
      produk["nama"] ?? produk["nama_produk"] ?? produk["name"],
    );

    if (namaCart.isNotEmpty &&
        namaProduk.isNotEmpty &&
        namaCart == namaProduk) {
      return true;
    }

    return false;
  }

  Future<void> _kurangiStokProdukSetelahBayar() async {
    final List<Map<String, dynamic>> produkList =
        await LocalDataService.loadProduk();

    for (final item in widget.cart) {
      final int qty = _toInt(item["qty"], defaultValue: 1);
      final String namaProduk = _namaProdukDariCart(item);

      final int indexProduk = produkList.indexWhere((produk) {
        return _samaDenganProdukCart(produk: produk, itemCart: item);
      });

      if (indexProduk == -1) {
        throw Exception(
          tr("product_not_found", params: {"product": namaProduk}),
        );
      }

      final int stokSekarang = _ambilStokProduk(produkList[indexProduk]);

      if (stokSekarang < qty) {
        throw Exception(
          tr(
            "stock_not_enough",
            params: {"product": namaProduk, "stock": "$stokSekarang"},
          ),
        );
      }

      final int stokBaru = stokSekarang - qty;
      _ubahStokProduk(produkList[indexProduk], stokBaru);
    }

    await LocalDataService.saveProduk(produkList);
  }

  Future<void> prosesSudahBayar() async {
    if (isSaving) return;

    if (widget.cart.isEmpty) {
      showErrorSnackBar(t("cart_empty"));
      return;
    }

    if (uangDiterima < totalBayar) {
      showErrorSnackBar(t("money_less"));
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String namaKasirAktif =
          prefs.getString("nama_akun_aktif") ??
          prefs.getString("kasir_aktif") ??
          t("unknown_cashier");

      final String idTransaksi =
          DateTime.now().millisecondsSinceEpoch.toString();
      final DateTime waktuTransaksi = DateTime.now();

      final List<Map<String, dynamic>> cartSnapshot =
          widget.cart.map((item) {
            final int harga = _toInt(item["harga"]);
            final int qty = _toInt(item["qty"], defaultValue: 1);

            return {
              "id": item["id"],
              "id_produk": item["id_produk"],
              "produk_id": item["produk_id"],
              "kode_produk": item["kode_produk"],
              "kode": item["kode"],
              "barcode": item["barcode"],
              "nama": item["nama"]?.toString() ?? t("product"),
              "kategori": item["kategori"]?.toString() ?? t("product"),
              "harga": harga,
              "qty": qty,
              "totalHarga": harga * qty,
              "catatan": item["catatan"]?.toString() ?? "",
              "image":
                  item["image"]?.toString() ?? item["gambar"]?.toString() ?? "",
            };
          }).toList();

      await _kurangiStokProdukSetelahBayar();

      final Map<String, dynamic> transaksiBaru = {
        "id": idTransaksi,
        "tanggal": waktuTransaksi.toIso8601String(),
        "kasir": namaKasirAktif,
        "namaPelanggan": namaController.text.trim(),
        "nomorMember": memberController.text.trim(),
        "metodePembayaran": metodePembayaran,
        "subtotal": subtotal,
        "pajak": pajak,
        "total": totalBayar,
        "uangDiterima": uangDiterima,
        "kembalian": totalKembalian,
        "totalItem": totalItem,
        "items": cartSnapshot,
      };

      await LocalTransaksiService.tambahTransaksi(transaksiBaru);

      widget.cart.clear();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => StrukPage(
                idTransaksi: idTransaksi,
                waktuTransaksi: waktuTransaksi,
                namaKasir: namaKasirAktif,
                subtotal: subtotal,
                pajak: pajak,
                total: totalBayar,
                uangDiterima: uangDiterima,
                kembalian: totalKembalian,
                cart: cartSnapshot,
                metodePembayaran: metodePembayaran,
                namaPelanggan: namaController.text,
                nomorMember: memberController.text,
              ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showErrorSnackBar(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  void showErrorSnackBar(String message) {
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
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    memberController.dispose();
    uangDiterimaController.dispose();
    super.dispose();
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
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildOrderSummaryCard(),
                      SizedBox(height: 24.h),
                      buildCustomerInfoCard(),
                      SizedBox(height: 24.h),
                      buildPaymentMethodSection(),
                      SizedBox(height: 22.h),
                      buildCashInputSection(),
                      SizedBox(height: 14.h),
                      buildChangeCard(),
                      SizedBox(height: 36.h),
                      buildPaidButton(),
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
                t("payment_process"),
                textAlign: TextAlign.center,
                style: appTextStyle(
                  color: const Color(0xff1F2937),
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

  Widget buildOrderSummaryCard() {
    return buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(t("order_summary")),
          SizedBox(height: 16.h),
          SummaryRow(label: t("total_item"), value: "$totalItem"),
          SizedBox(height: 10.h),
          SummaryRow(label: t("subtotal"), value: rupiah(subtotal)),
          SizedBox(height: 10.h),
          SummaryRow(label: t("tax"), value: rupiah(pajak)),
          SizedBox(height: 16.h),
          Divider(height: 1.h, thickness: 1, color: const Color(0xffEEF0F5)),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t("total"),
                style: appTextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                rupiah(totalBayar),
                style: appTextStyle(
                  color: primaryBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildCustomerInfoCard() {
    return buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(t("customer_info")),
          SizedBox(height: 16.h),
          CustomInputField(
            controller: namaController,
            hintText: t("customer_name"),
            icon: Icons.person_outline,
          ),
          SizedBox(height: 12.h),
          CustomInputField(
            controller: memberController,
            hintText: t("member_number"),
            icon: Icons.local_offer_outlined,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(t("payment_method")),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: PaymentMethodItem(
                icon: Icons.account_balance_wallet_outlined,
                label: labelMetodePembayaran(0),
                isSelected: selectedPaymentIndex == 0,
                onTap: () => setState(() => selectedPaymentIndex = 0),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: PaymentMethodItem(
                icon: Icons.account_balance_outlined,
                label: labelMetodePembayaran(1),
                isSelected: selectedPaymentIndex == 1,
                onTap: () {
                  setState(() {
                    selectedPaymentIndex = 1;
                    uangDiterima = totalBayar;
                    uangDiterimaController.text = rupiah(totalBayar);
                  });
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: PaymentMethodItem(
                icon: Icons.qr_code_scanner_rounded,
                label: labelMetodePembayaran(2),
                isSelected: selectedPaymentIndex == 2,
                onTap: () {
                  setState(() {
                    selectedPaymentIndex = 2;
                    uangDiterima = totalBayar;
                    uangDiterimaController.text = rupiah(totalBayar);
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildCashInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t("received_money"),
          style: appTextStyle(
            color: textDark,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickCashButton(
                label: "Rp 100.000",
                isSelected: selectedCashIndex == 0,
                onTap: () => pilihNominalCepat(0, 100000),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: QuickCashButton(
                label: "Rp 50.000",
                isSelected: selectedCashIndex == 1,
                onTap: () => pilihNominalCepat(1, 50000),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: QuickCashButton(
                label: t("exact_money"),
                isSelected: selectedCashIndex == 2,
                onTap: pilihUangPas,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        buildMoneyInputField(),
      ],
    );
  }

  Widget buildMoneyInputField() {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: TextField(
        controller: uangDiterimaController,
        keyboardType: TextInputType.number,
        onChanged: formatUangDiterimaManual,
        style: appTextStyle(
          color: textDark,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: t("manual_money_hint"),
          hintStyle: appTextStyle(
            color: hintGrey,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            Icons.payments_outlined,
            color: hintGrey,
            size: 22.sp,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 17.h),
        ),
      ),
    );
  }

  Widget buildChangeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xffEAF0FF),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.10),
            blurRadius: 12.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: const BoxDecoration(
              color: primaryBlue,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calculate_outlined,
              color: Colors.white,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("change_total"),
                  style: appTextStyle(
                    color: const Color(0xff1F2937),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  rupiah(totalKembalian),
                  style: appTextStyle(
                    color: primaryBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPaidButton() {
    return GestureDetector(
      onTap: prosesSudahBayar,
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: isSaving ? Colors.grey : primaryBlue,
          borderRadius: BorderRadius.circular(28.r),
        ),
        alignment: Alignment.center,
        child:
            isSaving
                ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.4,
                  ),
                )
                : Text(
                  t("paid"),
                  style: appTextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
      ),
    );
  }

  Widget buildWhiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
      child: child,
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: appTextStyle(
        color: primaryBlue,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const SummaryRow({super.key, required this.label, required this.value});

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: appFont,
              color: const Color(0xff374151),
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          value,
          style: TextStyle(
            fontFamily: appFont,
            color: const Color(0xff111827),
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class CustomInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType keyboardType;

  const CustomInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType = TextInputType.text,
  });

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: const Color(0xffF9FAFB),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(
          fontFamily: appFont,
          color: const Color(0xff111827),
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: appFont,
            color: const Color(0xff9CA3AF),
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(icon, color: const Color(0xff9CA3AF), size: 22.sp),
          contentPadding: EdgeInsets.symmetric(vertical: 17.h),
        ),
      ),
    );
  }
}

class PaymentMethodItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const PaymentMethodItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    final Color activeBlue = const Color(0xff2F6BFF);
    final Color inactiveIcon = const Color(0xff001D4A);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 94.h,
        padding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? activeBlue : Colors.transparent,
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  isSelected
                      ? activeBlue.withOpacity(0.18)
                      : Colors.black.withOpacity(0.045),
              blurRadius: isSelected ? 12.r : 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? const Color(0xffEAF0FF)
                        : const Color(0xffF8FAFC),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? activeBlue : inactiveIcon,
                size: 22.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: appFont,
                color: isSelected ? activeBlue : const Color(0xff111827),
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuickCashButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const QuickCashButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  static const String appFont = "Poppins";

  @override
  Widget build(BuildContext context) {
    final Color activeBlue = const Color(0xff2F6BFF);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 46.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeBlue : Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: [
            BoxShadow(
              color:
                  isSelected
                      ? activeBlue.withOpacity(0.18)
                      : Colors.black.withOpacity(0.045),
              blurRadius: 9.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: appFont,
            color: isSelected ? Colors.white : const Color(0xff1F2937),
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
