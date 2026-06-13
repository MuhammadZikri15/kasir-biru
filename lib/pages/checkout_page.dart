import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_data_service.dart';
import 'pembayaran_page.dart';

const String appFont = "Poppins";

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CheckoutPage({super.key, required this.cart});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final formatRupiah = NumberFormat("#,###", "id_ID");

  static const Color primaryBlue = Color(0xff2F6BFF);
  static const Color backgroundGrey = Color(0xffF4F5F7);
  static const Color textDark = Color(0xff111827);
  static const Color textGrey = Color(0xff6B7280);
  static const Color textMedium = Color(0xff4B5563);
  static const Color softGrey = Color(0xffF9FAFB);
  static const Color imageGrey = Color(0xffF1F2F4);

  String bahasaAktif = "id";

  static const Map<String, Map<String, String>> translations = {
    "id": {
      "cart_title": "Keranjang Belanja",
      "item": "Item",
      "items": "Item",
      "product": "Produk",
      "note": "+ Catatan......",
      "empty_cart": "Keranjang masih kosong",
      "empty_cart_subtitle":
          "Tambahkan produk terlebih dahulu dari halaman kasir.",
      "subtotal": "SUBTOTAL",
      "tax": "PAJAK 11%",
      "total_payment": "TOTAL PEMBAYARAN",
      "process_payment": "Proses Pembayaran",
      "payment_success": "Pembayaran berhasil. Stok produk sudah diperbarui.",
      "product_not_found": "Produk {product} tidak ditemukan di data stok.",
      "stock_not_enough": "Stok {product} tidak cukup. Stok tersedia: {stock}",
    },
    "en": {
      "cart_title": "Shopping Cart",
      "item": "Item",
      "items": "Items",
      "product": "Product",
      "note": "+ Note......",
      "empty_cart": "Your cart is still empty",
      "empty_cart_subtitle": "Add products first from the cashier page.",
      "subtotal": "SUBTOTAL",
      "tax": "TAX 11%",
      "total_payment": "TOTAL PAYMENT",
      "process_payment": "Process Payment",
      "payment_success": "Payment successful. Product stock has been updated.",
      "product_not_found": "Product {product} was not found in stock data.",
      "stock_not_enough":
          "{product} stock is not enough. Available stock: {stock}",
    },
    "ms": {
      "cart_title": "Troli Belanja",
      "item": "Item",
      "items": "Item",
      "product": "Produk",
      "note": "+ Catatan......",
      "empty_cart": "Troli masih kosong",
      "empty_cart_subtitle":
          "Tambahkan produk terlebih dahulu dari halaman juruwang.",
      "subtotal": "SUBTOTAL",
      "tax": "CUKAI 11%",
      "total_payment": "JUMLAH BAYARAN",
      "process_payment": "Proses Pembayaran",
      "payment_success": "Pembayaran berjaya. Stok produk telah dikemas kini.",
      "product_not_found": "Produk {product} tidak ditemukan dalam data stok.",
      "stock_not_enough":
          "Stok {product} tidak mencukupi. Stok tersedia: {stock}",
    },
    "ar": {
      "cart_title": "سلة المشتريات",
      "item": "عنصر",
      "items": "عناصر",
      "product": "منتج",
      "note": "+ ملاحظة......",
      "empty_cart": "السلة لا تزال فارغة",
      "empty_cart_subtitle": "أضف المنتجات أولاً من صفحة الكاشير.",
      "subtotal": "المجموع الفرعي",
      "tax": "الضريبة 11%",
      "total_payment": "إجمالي الدفع",
      "process_payment": "معالجة الدفع",
      "payment_success": "تم الدفع بنجاح. تم تحديث مخزون المنتج.",
      "product_not_found": "المنتج {product} غير موجود في بيانات المخزون.",
      "stock_not_enough": "مخزون {product} غير كافٍ. المخزون المتاح: {stock}",
    },
    "ja": {
      "cart_title": "ショッピングカート",
      "item": "商品",
      "items": "商品",
      "product": "商品",
      "note": "+ メモ......",
      "empty_cart": "カートはまだ空です",
      "empty_cart_subtitle": "レジページから商品を先に追加してください。",
      "subtotal": "小計",
      "tax": "税 11%",
      "total_payment": "合計支払い",
      "process_payment": "支払い処理",
      "payment_success": "支払いが完了しました。商品在庫が更新されました。",
      "product_not_found": "商品 {product} は在庫データに見つかりません。",
      "stock_not_enough": "{product} の在庫が不足しています。在庫数: {stock}",
    },
    "ko": {
      "cart_title": "장바구니",
      "item": "상품",
      "items": "상품",
      "product": "상품",
      "note": "+ 메모......",
      "empty_cart": "장바구니가 비어 있습니다",
      "empty_cart_subtitle": "계산대 페이지에서 상품을 먼저 추가하세요.",
      "subtotal": "소계",
      "tax": "세금 11%",
      "total_payment": "총 결제 금액",
      "process_payment": "결제 진행",
      "payment_success": "결제가 완료되었습니다. 상품 재고가 업데이트되었습니다.",
      "product_not_found": "상품 {product}을(를) 재고 데이터에서 찾을 수 없습니다.",
      "stock_not_enough": "{product} 재고가 부족합니다. 사용 가능 재고: {stock}",
    },
    "zh": {
      "cart_title": "购物车",
      "item": "商品",
      "items": "商品",
      "product": "商品",
      "note": "+ 备注......",
      "empty_cart": "购物车还是空的",
      "empty_cart_subtitle": "请先从收银页面添加商品。",
      "subtotal": "小计",
      "tax": "税 11%",
      "total_payment": "总付款",
      "process_payment": "处理付款",
      "payment_success": "付款成功。商品库存已更新。",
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

  String _normalizeText(dynamic value) {
    return (value ?? "").toString().trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
  }

  String rupiah(int value) {
    return "Rp ${formatRupiah.format(value)}";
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

  int _cariIndexProduk({
    required List<Map<String, dynamic>> produkList,
    required Map<String, dynamic> itemCart,
  }) {
    return produkList.indexWhere((produk) {
      return _samaDenganProdukCart(produk: produk, itemCart: itemCart);
    });
  }

  Future<void> _validasiStokSebelumPembayaran() async {
    final List<Map<String, dynamic>> produkList =
        await LocalDataService.loadProduk();

    for (final item in widget.cart) {
      final int qty = _toInt(item["qty"], defaultValue: 1);
      final String namaProduk = _namaProdukDariCart(item);

      final int indexProduk = _cariIndexProduk(
        produkList: produkList,
        itemCart: item,
      );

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
    }
  }

  Future<void> _kurangiStokSetelahPembayaran() async {
    final List<Map<String, dynamic>> produkList =
        await LocalDataService.loadProduk();

    for (final item in widget.cart) {
      final int qty = _toInt(item["qty"], defaultValue: 1);
      final String namaProduk = _namaProdukDariCart(item);

      final int indexProduk = _cariIndexProduk(
        produkList: produkList,
        itemCart: item,
      );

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

  void _tampilkanPesan(String pesan, {bool isError = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan, style: const TextStyle(fontFamily: appFont)),
        backgroundColor: isError ? Colors.red : primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  int get subtotal {
    int total = 0;

    for (final item in widget.cart) {
      final int harga = _toInt(item["harga"]);
      final int qty = _toInt(item["qty"], defaultValue: 1);
      total += harga * qty;
    }

    return total;
  }

  int get pajak {
    return (subtotal * 0.11).round();
  }

  int get totalPembayaran {
    final int total = subtotal + pajak;
    return total < 0 ? 0 : total;
  }

  int get totalItem {
    int total = 0;

    for (final item in widget.cart) {
      total += _toInt(item["qty"], defaultValue: 1);
    }

    return total;
  }

  void tambahQty(int index) {
    setState(() {
      widget.cart[index]["qty"] =
          _toInt(widget.cart[index]["qty"], defaultValue: 1) + 1;
    });
  }

  void kurangQty(int index) {
    setState(() {
      final int currentQty = _toInt(widget.cart[index]["qty"], defaultValue: 1);

      if (currentQty > 1) {
        widget.cart[index]["qty"] = currentQty - 1;
      } else {
        widget.cart.removeAt(index);
      }
    });

    if (widget.cart.isEmpty && mounted) {
      setState(() {});
    }
  }

  void hapusItem(int index) {
    setState(() {
      widget.cart.removeAt(index);
    });
  }

  void updateCatatan(int index, String value) {
    widget.cart[index]["catatan"] = value;
  }

  Future<void> prosesPembayaran() async {
    if (widget.cart.isEmpty) return;

    try {
      await _validasiStokSebelumPembayaran();
    } catch (e) {
      _tampilkanPesan(e.toString().replaceFirst("Exception: ", ""));
      return;
    }

    final bool? pembayaranBerhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder:
            (_) => PembayaranPage(total: totalPembayaran, cart: widget.cart),
      ),
    );

    if (!mounted) return;

    if (pembayaranBerhasil == true) {
      try {
        await _kurangiStokSetelahPembayaran();

        if (!mounted) return;

        setState(() {
          widget.cart.clear();
        });

        _tampilkanPesan(t("payment_success"), isError: false);
      } catch (e) {
        _tampilkanPesan(e.toString().replaceFirst("Exception: ", ""));
      }
    }
  }

  Widget buildProductImage(String image) {
    if (image.trim().isEmpty) {
      return Icon(Icons.image_outlined, size: 42.sp, color: primaryBlue);
    }

    if (image.startsWith("http")) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.image_not_supported_outlined,
            size: 40.sp,
            color: primaryBlue,
          );
        },
      );
    }

    try {
      final Uint8List bytes = base64Decode(image);

      return Image.memory(
        bytes,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.image_not_supported_outlined,
            size: 40.sp,
            color: primaryBlue,
          );
        },
      );
    } catch (_) {
      return Icon(
        Icons.image_not_supported_outlined,
        size: 40.sp,
        color: primaryBlue,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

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
                child:
                    widget.cart.isEmpty
                        ? buildEmptyCart()
                        : ListView.separated(
                          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h),
                          itemCount: widget.cart.length,
                          separatorBuilder: (context, index) {
                            return SizedBox(height: 14.h);
                          },
                          itemBuilder: (context, index) {
                            final item = widget.cart[index];

                            final String nama =
                                item["nama"]?.toString() ?? t("product");
                            final int harga = _toInt(item["harga"]);
                            final int qty = _toInt(
                              item["qty"],
                              defaultValue: 1,
                            );
                            final String image =
                                item["image"]?.toString() ??
                                item["gambar"]?.toString() ??
                                "";
                            final String kategori =
                                item["kategori"]?.toString() ?? t("product");
                            final int totalHargaItem = harga * qty;

                            return buildCartItem(
                              index: index,
                              nama: nama,
                              kategori: kategori,
                              harga: harga,
                              qty: qty,
                              totalHargaItem: totalHargaItem,
                              image: image,
                              isTablet: isTablet,
                            );
                          },
                        ),
              ),
              if (widget.cart.isNotEmpty) buildPaymentSummary(),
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
                onPressed: () => Navigator.pop(context, widget.cart),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 42.w, minHeight: 42.w),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: const Color(0xff003A99),
                  size: 24.sp,
                ),
              ),
            ),
            Center(
              child: Text(
                t("cart_title"),
                textAlign: TextAlign.center,
                style: appTextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                  height: 1.15,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: buildHeaderItemBadge(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeaderItemBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFF),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_mall_outlined, color: primaryBlue, size: 15.sp),
          SizedBox(width: 5.w),
          Text(
            "$totalItem ${totalItem > 1 ? t("items") : t("item")}",
            style: appTextStyle(
              color: primaryBlue,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyCart() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92.w,
              height: 92.w,
              decoration: BoxDecoration(
                color: const Color(0xffEAF0FF),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryBlue.withOpacity(0.10),
                    blurRadius: 14.r,
                    offset: Offset(0, 5.h),
                  ),
                ],
              ),
              child: Icon(
                Icons.local_mall_rounded,
                color: primaryBlue,
                size: 44.sp,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              t("empty_cart"),
              textAlign: TextAlign.center,
              style: appTextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              t("empty_cart_subtitle"),
              textAlign: TextAlign.center,
              style: appTextStyle(
                color: textGrey,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCartItem({
    required int index,
    required String nama,
    required String kategori,
    required int harga,
    required int qty,
    required int totalHargaItem,
    required String image,
    required bool isTablet,
  }) {
    final double imageSize = isTablet ? 116.w : 88.w;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                buildImageBox(image, width: imageSize, height: imageSize),
                SizedBox(width: 14.w),
                Expanded(
                  child: buildItemInfoTop(
                    index: index,
                    nama: nama,
                    kategori: kategori,
                    harga: harga,
                    qty: qty,
                    totalHargaItem: totalHargaItem,
                  ),
                ),
                SizedBox(width: 10.w),
                Padding(
                  padding: EdgeInsets.only(top: 34.h),
                  child: buildQtyControl(index: index, qty: qty),
                ),
              ],
            ),
          ),
          Positioned(top: 6.h, right: 6.w, child: buildRemoveXButton(index)),
        ],
      ),
    );
  }

  Widget buildRemoveXButton(int index) {
    return GestureDetector(
      onTap: () => hapusItem(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Icon(
          Icons.close_rounded,
          color: Colors.grey.shade500,
          size: 22.sp,
        ),
      ),
    );
  }

  Widget buildImageBox(
    String image, {
    required double width,
    required double height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: imageGrey,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(child: buildProductImage(image)),
    );
  }

  Widget buildItemInfoTop({
    required int index,
    required String nama,
    required String kategori,
    required int harga,
    required int qty,
    required int totalHargaItem,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appTextStyle(
            color: textDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "$kategori • ${t("item")}: $qty",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appTextStyle(
            color: textMedium,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.15,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          rupiah(totalHargaItem),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appTextStyle(
            color: primaryBlue,
            fontSize: 17.5,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        SizedBox(height: 6.h),
        buildCatatanField(index),
      ],
    );
  }

  Widget buildQtyControl({required int index, required int qty}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildQtyButton(
          icon: Icons.remove_rounded,
          onTap: () => kurangQty(index),
        ),
        SizedBox(width: 8.w),
        Text(
          "$qty",
          style: appTextStyle(
            color: textDark,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        SizedBox(width: 8.w),
        buildQtyButton(icon: Icons.add_rounded, onTap: () => tambahQty(index)),
      ],
    );
  }

  Widget buildQtyButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.14),
              blurRadius: 8.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Icon(icon, color: primaryBlue, size: 22.sp),
      ),
    );
  }

  Widget buildCatatanField(int index) {
    final String keyName = widget.cart[index]["nama"]?.toString() ?? "$index";

    return SizedBox(
      height: 28.h,
      child: TextFormField(
        key: ValueKey("catatan_$keyName"),
        initialValue: widget.cart[index]["catatan"]?.toString() ?? "",
        onChanged: (value) => updateCatatan(index, value),
        style: appTextStyle(
          color: textDark,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.1,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: primaryBlue, width: 1.2),
          ),
          hintText: t("note"),
          hintStyle: appTextStyle(
            color: Colors.grey.shade500,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          contentPadding: EdgeInsets.only(bottom: 8.h),
        ),
      ),
    );
  }

  Widget buildPaymentSummary() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              buildSmallSummaryCard(
                title: t("subtotal"),
                value: rupiah(subtotal),
              ),
              SizedBox(width: 12.w),
              buildSmallSummaryCard(title: t("tax"), value: rupiah(pajak)),
            ],
          ),
          SizedBox(height: 12.h),
          buildTotalPaymentCard(),
          SizedBox(height: 14.h),
          SizedBox(
            width: double.infinity,
            height: 54.h,
            child: ElevatedButton(
              onPressed: prosesPembayaran,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28.r),
                ),
              ),
              child: Text(
                t("process_payment"),
                style: appTextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSmallSummaryCard({required String title, required String value}) {
    return Expanded(
      child: Container(
        height: 70.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: softGrey,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appTextStyle(
                color: textMedium,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2,
                height: 1.1,
              ),
            ),
            SizedBox(height: 7.h),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appTextStyle(
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTotalPaymentCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.18),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t("total_payment"),
                  textAlign: TextAlign.left,
                  style: appTextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  rupiah(totalPembayaran),
                  textAlign: TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appTextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.account_balance_wallet_outlined,
            color: Colors.white,
            size: 32.sp,
          ),
        ],
      ),
    );
  }
}
