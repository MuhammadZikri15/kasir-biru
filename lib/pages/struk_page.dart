import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String appFont = "Poppins";

class StrukPage extends StatefulWidget {
  final String idTransaksi;
  final DateTime waktuTransaksi;
  final String namaKasir;

  final int subtotal;
  final int pajak;
  final int total;
  final int uangDiterima;
  final int kembalian;
  final List<Map<String, dynamic>> cart;
  final String metodePembayaran;
  final String namaPelanggan;
  final String nomorMember;

  const StrukPage({
    super.key,
    required this.idTransaksi,
    required this.waktuTransaksi,
    required this.namaKasir,
    required this.subtotal,
    required this.pajak,
    required this.total,
    required this.uangDiterima,
    required this.kembalian,
    required this.cart,
    required this.metodePembayaran,
    this.namaPelanggan = "",
    this.nomorMember = "",
  });

  @override
  State<StrukPage> createState() => _StrukPageState();
}

class _StrukPageState extends State<StrukPage> {
  final GlobalKey _strukKey = GlobalKey();

  String bahasaAktif = "id";

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F5F7);
  static const Color textDark = Color(0xff111827);
  static const Color textBlueDark = Color(0xff001D4A);
  static const Color textGrey = Color(0xff6B7280);
  static const Color hintGrey = Color(0xff9CA3AF);
  static const Color successGreen = Color(0xff22C55E);
  static const Color softDivider = Color(0xffEEF0F5);

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "transaction_success": "Transaksi Berhasil",
      "receipt_title": "STRUK PEMBELIAN",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, Jakarta Barat",
      "date": "Tanggal",
      "transaction_id": "ID Transaksi",
      "cashier": "Kasir",
      "unknown_cashier": "Kasir Tidak Diketahui",
      "customer": "Pelanggan",
      "member": "Member",
      "member_number": "No Member",
      "payment": "Pembayaran",
      "method": "Metode",
      "shopping_detail": "Detail Belanja",
      "product": "Produk",
      "note": "Catatan",
      "total_item": "Total Item",
      "subtotal": "Subtotal",
      "tax": "Pajak",
      "discount": "Diskon",
      "total": "Total",
      "paid": "Dibayar",
      "change": "Kembali",
      "thank_you": "Terima Kasih Telah Berbelanja!",
      "send_wa": "Kirim WA",
      "print": "Cetak",
      "done": "Selesai",
      "send_receipt_wa": "Kirim Struk ke WhatsApp",
      "wa_subtitle": "Masukkan nomor WhatsApp tujuan. Bisa diawali 08 atau 62.",
      "wa_hint": "Contoh: 081234567890",
      "send_to_wa": "Kirim ke WhatsApp",
      "wa_invalid": "Nomor WhatsApp belum valid",
      "wa_failed": "Gagal membuka WhatsApp",
      "receipt_saved": "Struk berhasil disimpan sebagai gambar:",
      "receipt_save_failed": "Gagal menyimpan struk",
      "receipt_not_ready": "Area struk belum siap dibuat gambar",
      "image_convert_failed": "Gagal mengubah struk menjadi gambar",
    },
    "en": {
      "transaction_success": "Transaction Successful",
      "receipt_title": "PURCHASE RECEIPT",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, West Jakarta",
      "date": "Date",
      "transaction_id": "Transaction ID",
      "cashier": "Cashier",
      "unknown_cashier": "Unknown Cashier",
      "customer": "Customer",
      "member": "Member",
      "member_number": "Member No",
      "payment": "Payment",
      "method": "Method",
      "shopping_detail": "Shopping Details",
      "product": "Product",
      "note": "Note",
      "total_item": "Total Items",
      "subtotal": "Subtotal",
      "tax": "Tax",
      "discount": "Discount",
      "total": "Total",
      "paid": "Paid",
      "change": "Change",
      "thank_you": "Thank you for shopping!",
      "send_wa": "Send WA",
      "print": "Print",
      "done": "Done",
      "send_receipt_wa": "Send Receipt to WhatsApp",
      "wa_subtitle":
          "Enter the destination WhatsApp number. It can start with 08 or 62.",
      "wa_hint": "Example: 081234567890",
      "send_to_wa": "Send to WhatsApp",
      "wa_invalid": "WhatsApp number is not valid",
      "wa_failed": "Failed to open WhatsApp",
      "receipt_saved": "Receipt saved as image:",
      "receipt_save_failed": "Failed to save receipt",
      "receipt_not_ready": "Receipt area is not ready to be captured",
      "image_convert_failed": "Failed to convert receipt into image",
    },
    "ms": {
      "transaction_success": "Transaksi Berjaya",
      "receipt_title": "RESIT PEMBELIAN",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, Jakarta Barat",
      "date": "Tarikh",
      "transaction_id": "ID Transaksi",
      "cashier": "Juruwang",
      "unknown_cashier": "Juruwang Tidak Diketahui",
      "customer": "Pelanggan",
      "member": "Ahli",
      "member_number": "No Ahli",
      "payment": "Pembayaran",
      "method": "Kaedah",
      "shopping_detail": "Butiran Belanja",
      "product": "Produk",
      "note": "Catatan",
      "total_item": "Jumlah Item",
      "subtotal": "Subtotal",
      "tax": "Cukai",
      "discount": "Diskaun",
      "total": "Jumlah",
      "paid": "Dibayar",
      "change": "Baki",
      "thank_you": "Terima kasih kerana membeli-belah!",
      "send_wa": "Kirim WA",
      "print": "Cetak",
      "done": "Selesai",
      "send_receipt_wa": "Kirim Resit ke WhatsApp",
      "wa_subtitle":
          "Masukkan nombor WhatsApp tujuan. Boleh diawali 08 atau 62.",
      "wa_hint": "Contoh: 081234567890",
      "send_to_wa": "Kirim ke WhatsApp",
      "wa_invalid": "Nombor WhatsApp belum sah",
      "wa_failed": "Gagal membuka WhatsApp",
      "receipt_saved": "Resit berjaya disimpan sebagai gambar:",
      "receipt_save_failed": "Gagal menyimpan resit",
      "receipt_not_ready":
          "Kawasan resit belum bersedia untuk dijadikan gambar",
      "image_convert_failed": "Gagal menukar resit menjadi gambar",
    },
    "ar": {
      "transaction_success": "تمت المعاملة بنجاح",
      "receipt_title": "إيصال الشراء",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, جاكرتا الغربية",
      "date": "التاريخ",
      "transaction_id": "رقم المعاملة",
      "cashier": "الكاشير",
      "unknown_cashier": "كاشير غير معروف",
      "customer": "العميل",
      "member": "عضو",
      "member_number": "رقم العضوية",
      "payment": "الدفع",
      "method": "الطريقة",
      "shopping_detail": "تفاصيل الشراء",
      "product": "منتج",
      "note": "ملاحظة",
      "total_item": "إجمالي العناصر",
      "subtotal": "المجموع الفرعي",
      "tax": "الضريبة",
      "discount": "الخصم",
      "total": "الإجمالي",
      "paid": "المدفوع",
      "change": "الباقي",
      "thank_you": "شكراً لتسوقك!",
      "send_wa": "إرسال واتساب",
      "print": "طباعة",
      "done": "تم",
      "send_receipt_wa": "إرسال الإيصال إلى WhatsApp",
      "wa_subtitle": "أدخل رقم WhatsApp الوجهة. يمكن أن يبدأ بـ 08 أو 62.",
      "wa_hint": "مثال: 081234567890",
      "send_to_wa": "إرسال إلى WhatsApp",
      "wa_invalid": "رقم WhatsApp غير صالح",
      "wa_failed": "فشل فتح WhatsApp",
      "receipt_saved": "تم حفظ الإيصال كصورة:",
      "receipt_save_failed": "فشل حفظ الإيصال",
      "receipt_not_ready": "منطقة الإيصال غير جاهزة للتصوير",
      "image_convert_failed": "فشل تحويل الإيصال إلى صورة",
    },
    "ja": {
      "transaction_success": "取引成功",
      "receipt_title": "購入レシート",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, 西ジャカルタ",
      "date": "日付",
      "transaction_id": "取引ID",
      "cashier": "レジ担当者",
      "unknown_cashier": "不明なレジ担当者",
      "customer": "顧客",
      "member": "会員",
      "member_number": "会員番号",
      "payment": "支払い",
      "method": "方法",
      "shopping_detail": "購入詳細",
      "product": "商品",
      "note": "メモ",
      "total_item": "合計商品数",
      "subtotal": "小計",
      "tax": "税",
      "discount": "割引",
      "total": "合計",
      "paid": "支払額",
      "change": "お釣り",
      "thank_you": "ご購入ありがとうございました！",
      "send_wa": "WA送信",
      "print": "印刷",
      "done": "完了",
      "send_receipt_wa": "レシートをWhatsAppに送信",
      "wa_subtitle": "送信先のWhatsApp番号を入力してください。08または62で開始できます。",
      "wa_hint": "例: 081234567890",
      "send_to_wa": "WhatsAppに送信",
      "wa_invalid": "WhatsApp番号が無効です",
      "wa_failed": "WhatsAppを開けませんでした",
      "receipt_saved": "レシートを画像として保存しました:",
      "receipt_save_failed": "レシートの保存に失敗しました",
      "receipt_not_ready": "レシート領域はまだ画像化できません",
      "image_convert_failed": "レシートを画像に変換できませんでした",
    },
    "ko": {
      "transaction_success": "거래 성공",
      "receipt_title": "구매 영수증",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, 서자카르타",
      "date": "날짜",
      "transaction_id": "거래 ID",
      "cashier": "계산원",
      "unknown_cashier": "알 수 없는 계산원",
      "customer": "고객",
      "member": "회원",
      "member_number": "회원 번호",
      "payment": "결제",
      "method": "방법",
      "shopping_detail": "구매 상세",
      "product": "상품",
      "note": "메모",
      "total_item": "총 상품",
      "subtotal": "소계",
      "tax": "세금",
      "discount": "할인",
      "total": "총액",
      "paid": "받은 금액",
      "change": "거스름돈",
      "thank_you": "구매해 주셔서 감사합니다!",
      "send_wa": "WA 보내기",
      "print": "인쇄",
      "done": "완료",
      "send_receipt_wa": "WhatsApp으로 영수증 보내기",
      "wa_subtitle": "대상 WhatsApp 번호를 입력하세요. 08 또는 62로 시작할 수 있습니다.",
      "wa_hint": "예: 081234567890",
      "send_to_wa": "WhatsApp으로 보내기",
      "wa_invalid": "WhatsApp 번호가 유효하지 않습니다",
      "wa_failed": "WhatsApp을 열 수 없습니다",
      "receipt_saved": "영수증이 이미지로 저장되었습니다:",
      "receipt_save_failed": "영수증 저장 실패",
      "receipt_not_ready": "영수증 영역을 아직 이미지로 만들 수 없습니다",
      "image_convert_failed": "영수증을 이미지로 변환하지 못했습니다",
    },
    "zh": {
      "transaction_success": "交易成功",
      "receipt_title": "购物小票",
      "store_name": "Kasirku",
      "store_address": "Jl. Jeruk Tiga No 230, 西雅加达",
      "date": "日期",
      "transaction_id": "交易ID",
      "cashier": "收银员",
      "unknown_cashier": "未知收银员",
      "customer": "客户",
      "member": "会员",
      "member_number": "会员号码",
      "payment": "付款",
      "method": "方式",
      "shopping_detail": "购物明细",
      "product": "商品",
      "note": "备注",
      "total_item": "商品总数",
      "subtotal": "小计",
      "tax": "税",
      "discount": "折扣",
      "total": "总计",
      "paid": "已付",
      "change": "找零",
      "thank_you": "感谢您的购物！",
      "send_wa": "发送WA",
      "print": "打印",
      "done": "完成",
      "send_receipt_wa": "发送小票到 WhatsApp",
      "wa_subtitle": "请输入目标 WhatsApp 号码。可以以 08 或 62 开头。",
      "wa_hint": "例如: 081234567890",
      "send_to_wa": "发送到 WhatsApp",
      "wa_invalid": "WhatsApp 号码无效",
      "wa_failed": "无法打开 WhatsApp",
      "receipt_saved": "小票已保存为图片:",
      "receipt_save_failed": "保存小票失败",
      "receipt_not_ready": "小票区域尚未准备好生成图片",
      "image_convert_failed": "无法将小票转换为图片",
    },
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
    double letterSpacing = 0,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: appFont,
      color: color,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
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

  String rupiah(int value) {
    final formatRupiah = NumberFormat("#,###", "id_ID");
    return "Rp ${formatRupiah.format(value)}";
  }

  int get totalItem {
    int totalQty = 0;

    for (final item in widget.cart) {
      totalQty += _toInt(item["qty"], defaultValue: 1);
    }

    return totalQty;
  }

  String get invoiceId => "INV-${widget.idTransaksi}";

  String get tanggalTransaksi {
    final formatTanggal = DateFormat("dd/MM/yy, HH:mm", "id_ID");
    return formatTanggal.format(widget.waktuTransaksi);
  }

  String get kasirTampil {
    return widget.namaKasir.trim().isEmpty
        ? t("unknown_cashier")
        : widget.namaKasir;
  }

  String displayMetodePembayaran(String metode) {
    final lower = metode.toLowerCase();

    if (lower.contains("cash") || lower.contains("tunai")) {
      return t("cash") == "cash" ? "Cash" : t("cash");
    }

    if (lower.contains("transfer")) {
      return t("transfer") == "transfer" ? "Transfer" : t("transfer");
    }

    if (lower.contains("qris") || lower.contains("qr")) {
      return "QRIS";
    }

    return metode;
  }

  String formatNomorWhatsApp(String nomor) {
    String cleaned = nomor.replaceAll(RegExp(r"[^0-9]"), "");

    if (cleaned.startsWith("0")) {
      cleaned = "62${cleaned.substring(1)}";
    } else if (cleaned.startsWith("8")) {
      cleaned = "62$cleaned";
    }

    return cleaned;
  }

  String buatTeksStruk() {
    final buffer = StringBuffer();

    buffer.writeln("🧾 *${t("receipt_title")}*");
    buffer.writeln("*${t("store_name")}*");
    buffer.writeln(t("store_address"));
    buffer.writeln("${t("date")}: $tanggalTransaksi");
    buffer.writeln("${t("transaction_id")}: $invoiceId");
    buffer.writeln("${t("cashier")}: $kasirTampil");
    buffer.writeln("");

    if (widget.namaPelanggan.trim().isNotEmpty) {
      buffer.writeln("${t("customer")}: ${widget.namaPelanggan}");
    }

    if (widget.nomorMember.trim().isNotEmpty) {
      buffer.writeln("${t("member_number")}: ${widget.nomorMember}");
    }

    buffer.writeln(
      "${t("payment")}: ${displayMetodePembayaran(widget.metodePembayaran)}",
    );
    buffer.writeln("");
    buffer.writeln("*${t("shopping_detail")}:*");

    for (final item in widget.cart) {
      final String nama = item["nama"]?.toString() ?? t("product");
      final int qty = _toInt(item["qty"], defaultValue: 1);
      final int harga = _toInt(item["harga"]);
      final int totalItemHarga = harga * qty;
      final String catatan = item["catatan"]?.toString().trim() ?? "";

      buffer.writeln("- $nama");
      buffer.writeln("  $qty x ${rupiah(harga)} = ${rupiah(totalItemHarga)}");

      if (catatan.isNotEmpty) {
        buffer.writeln("  ${t("note")}: $catatan");
      }
    }

    buffer.writeln("");
    buffer.writeln("${t("total_item")}: $totalItem");
    buffer.writeln("${t("subtotal")}: ${rupiah(widget.subtotal)}");
    buffer.writeln("${t("tax")}: ${rupiah(widget.pajak)}");
    buffer.writeln("${t("discount")}: ${rupiah(0)}");
    buffer.writeln("*${t("total")}: ${rupiah(widget.total)}*");
    buffer.writeln("${t("paid")}: ${rupiah(widget.uangDiterima)}");
    buffer.writeln("${t("change")}: ${rupiah(widget.kembalian)}");
    buffer.writeln("");
    buffer.writeln(t("thank_you"));

    return buffer.toString();
  }

  Future<Directory> _getTargetDownloadDirectory() async {
    if (Platform.isAndroid) {
      final Directory downloadDir = Directory("/storage/emulated/0/Download");

      if (await downloadDir.exists()) {
        return downloadDir;
      }

      final Directory? externalDir = await getExternalStorageDirectory();

      if (externalDir != null) {
        return externalDir;
      }
    }

    return getApplicationDocumentsDirectory();
  }

  Future<void> downloadStrukSebagaiGambar(BuildContext context) async {
    try {
      await Future.delayed(const Duration(milliseconds: 120));

      final boundary =
          _strukKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception(t("receipt_not_ready"));
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception(t("image_convert_failed"));
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final String fileName = "struk_$invoiceId.png";

      File file;

      try {
        final Directory targetDir = await _getTargetDownloadDirectory();
        file = File("${targetDir.path}/$fileName");
        await file.writeAsBytes(pngBytes);
      } catch (_) {
        final Directory fallbackDir = await getApplicationDocumentsDirectory();
        file = File("${fallbackDir.path}/$fileName");
        await file.writeAsBytes(pngBytes);
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${t("receipt_saved")}\n${file.path}",
            style: appTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${t("receipt_save_failed")}: $e",
            style: appTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> kirimKeWhatsApp(BuildContext context, String nomor) async {
    final nomorWa = formatNomorWhatsApp(nomor);

    if (nomorWa.isEmpty || nomorWa.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t("wa_invalid"),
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
      return;
    }

    final pesan = buatTeksStruk();

    final Uri uri = Uri.parse(
      "https://wa.me/$nomorWa?text=${Uri.encodeComponent(pesan)}",
    );

    final bool berhasil = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t("wa_failed"),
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
  }

  void bukaInputWhatsApp(BuildContext context) {
    final TextEditingController waController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (bottomSheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom + 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: const Color(0xffD1D5DB),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                t("send_receipt_wa"),
                style: appTextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                t("wa_subtitle"),
                style: appTextStyle(
                  color: textGrey,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 18.h),
              Container(
                height: 56.h,
                decoration: BoxDecoration(
                  color: const Color(0xffF9FAFB),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.045),
                      blurRadius: 10.r,
                      spreadRadius: 0,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: TextField(
                  controller: waController,
                  keyboardType: TextInputType.phone,
                  autofocus: true,
                  style: appTextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: t("wa_hint"),
                    hintStyle: appTextStyle(
                      color: hintGrey,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    prefixIcon: Icon(
                      Icons.phone_outlined,
                      color: hintGrey,
                      size: 22.sp,
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 17.h),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              GestureDetector(
                onTap: () {
                  final nomor = waController.text;
                  Navigator.pop(bottomSheetContext);
                  kirimKeWhatsApp(context, nomor);
                },
                child: Container(
                  width: double.infinity,
                  height: 54.h,
                  decoration: BoxDecoration(
                    color: successGreen,
                    borderRadius: BorderRadius.circular(27.r),
                    boxShadow: [
                      BoxShadow(
                        color: successGreen.withOpacity(0.22),
                        blurRadius: 12.r,
                        spreadRadius: 0,
                        offset: Offset(0, 5.h),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FontAwesomeIcons.whatsapp,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        t("send_to_wa"),
                        style: appTextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      waController.dispose();
    });
  }

  void tutupTransaksi(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final int diskon = 0;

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
              buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  child: Column(
                    children: [
                      RepaintBoundary(
                        key: _strukKey,
                        child: buildReceiptCard(diskon),
                      ),
                      SizedBox(height: 24.h),
                      Row(
                        children: [
                          Expanded(
                            child: ActionButton(
                              icon: FontAwesomeIcons.whatsapp,
                              label: t("send_wa"),
                              color: const Color(0xffDCFCE7),
                              textColor: const Color(0xff16A34A),
                              onTap: () => bukaInputWhatsApp(context),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: ActionButton(
                              icon: Icons.print_rounded,
                              label: t("print"),
                              color: const Color(0xffE0E7FF),
                              textColor: const Color(0xff3730A3),
                              onTap: () => downloadStrukSebagaiGambar(context),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      buildCloseButton(context),
                      SizedBox(height: 20.h),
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

  Widget buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12.r,
            spreadRadius: 0,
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
                onPressed: () => tutupTransaksi(context),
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
                t("transaction_success"),
                textAlign: TextAlign.center,
                style: appTextStyle(
                  color: textBlueDark,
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

  Widget buildReceiptCard(int diskon) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.065),
            blurRadius: 22.r,
            spreadRadius: 0,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            t("store_name"),
            textAlign: TextAlign.center,
            style: appTextStyle(
              color: textDark,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            t("store_address"),
            textAlign: TextAlign.center,
            style: appTextStyle(
              color: textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            tanggalTransaksi,
            textAlign: TextAlign.center,
            style: appTextStyle(
              color: textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 16.h),
          buildDivider(),
          SizedBox(height: 14.h),
          ReceiptRow(label: t("transaction_id"), value: invoiceId),
          ReceiptRow(label: t("cashier"), value: kasirTampil),
          if (widget.namaPelanggan.trim().isNotEmpty)
            ReceiptRow(label: t("customer"), value: widget.namaPelanggan),
          if (widget.nomorMember.trim().isNotEmpty)
            ReceiptRow(label: t("member"), value: widget.nomorMember),
          ReceiptRow(
            label: t("method"),
            value: displayMetodePembayaran(widget.metodePembayaran),
          ),
          SizedBox(height: 8.h),
          buildDivider(),
          SizedBox(height: 14.h),
          ListView.builder(
            itemCount: widget.cart.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final item = widget.cart[index];

              final String nama = item["nama"]?.toString() ?? t("product");
              final int qty = _toInt(item["qty"], defaultValue: 1);
              final int harga = _toInt(item["harga"]);
              final int totalItemHarga = harga * qty;
              final String catatan = item["catatan"]?.toString().trim() ?? "";

              return ReceiptItem(
                name: nama,
                qty: qty,
                price: rupiah(harga),
                totalPrice: rupiah(totalItemHarga),
                catatan: catatan,
                noteLabel: t("note"),
              );
            },
          ),
          SizedBox(height: 4.h),
          buildDivider(),
          SizedBox(height: 14.h),
          ReceiptRow(
            label: t("total_item"),
            value: "$totalItem",
            labelStyle: appTextStyle(
              color: textDark,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            valueStyle: appTextStyle(
              color: textDark,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          ReceiptRow(label: t("subtotal"), value: rupiah(widget.subtotal)),
          ReceiptRow(label: t("tax"), value: rupiah(widget.pajak)),
          ReceiptRow(label: t("discount"), value: rupiah(diskon)),
          SizedBox(height: 4.h),
          ReceiptRow(
            label: t("total"),
            value: rupiah(widget.total),
            labelStyle: appTextStyle(
              color: textDark,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            valueStyle: appTextStyle(
              color: textDark,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          ReceiptRow(label: t("paid"), value: rupiah(widget.uangDiterima)),
          ReceiptRow(label: t("change"), value: rupiah(widget.kembalian)),
          SizedBox(height: 10.h),
          buildDivider(),
          SizedBox(height: 16.h),
          Text(
            t("thank_you"),
            textAlign: TextAlign.center,
            style: appTextStyle(
              color: textGrey,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDivider() {
    return Divider(color: softDivider, thickness: 1, height: 1.h);
  }

  Widget buildCloseButton(BuildContext context) {
    return GestureDetector(
      onTap: () => tutupTransaksi(context),
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: primaryBlue,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.24),
              blurRadius: 12.r,
              spreadRadius: 0,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          t("done"),
          style: appTextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  const ReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.labelStyle,
    this.valueStyle,
  });

  TextStyle receiptTextStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: appFont,
      color: color,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      height: 1.2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  labelStyle ??
                  receiptTextStyle(
                    color: const Color(0xff6B7280),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                valueStyle ??
                receiptTextStyle(
                  color: const Color(0xff111827),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class ReceiptItem extends StatelessWidget {
  final String name;
  final int qty;
  final String price;
  final String totalPrice;
  final String catatan;
  final String noteLabel;

  const ReceiptItem({
    super.key,
    required this.name,
    required this.qty,
    required this.price,
    required this.totalPrice,
    this.catatan = "",
    this.noteLabel = "Catatan",
  });

  TextStyle receiptTextStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: appFont,
      color: color,
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      height: 1.2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasCatatan = catatan.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: 13.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment:
            hasCatatan ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: receiptTextStyle(
                    color: const Color(0xff111827),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "$qty X $price",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: receiptTextStyle(
                    color: const Color(0xff9CA3AF),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (hasCatatan) ...[
                  SizedBox(height: 4.h),
                  Text(
                    "$noteLabel: ${catatan.trim()}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: receiptTextStyle(
                      color: const Color(0xff6B7280),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            totalPrice,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: receiptTextStyle(
              color: const Color(0xff111827),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  TextStyle buttonTextStyle() {
    return TextStyle(
      fontFamily: appFont,
      color: textColor,
      fontWeight: FontWeight.w600,
      fontSize: 15.sp,
      height: 1.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWhatsApp = icon == FontAwesomeIcons.whatsapp;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: textColor.withOpacity(0.12),
              blurRadius: 10.r,
              spreadRadius: 0,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: isWhatsApp ? 20.sp : 22.sp),
            SizedBox(width: 8.w),
            Text(label, style: buttonTextStyle()),
          ],
        ),
      ),
    );
  }
}
