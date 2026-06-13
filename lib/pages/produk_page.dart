import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../models/product_data.dart';
import '../services/local_data_service.dart';

typedef ProdukAction = void Function(Map<String, dynamic> produk);

const String appFont = "Poppins";

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  String _formatNumber(String value) {
    final String cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleanValue.isEmpty) return '';

    final StringBuffer buffer = StringBuffer();
    int counter = 0;

    for (int i = cleanValue.length - 1; i >= 0; i--) {
      buffer.write(cleanValue[i]);
      counter++;

      if (counter == 3 && i != 0) {
        buffer.write('.');
        counter = 0;
      }
    }

    return buffer.toString().split('').reversed.join();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String formattedText = _formatNumber(newValue.text);

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

class ProdukPage extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onTambahProdukTap;
  final ProdukAction? onEditProdukTap;
  final ProdukAction? onHapusProdukTap;
  final bool showHeader;

  const ProdukPage({
    super.key,
    this.onBack,
    this.onTambahProdukTap,
    this.onEditProdukTap,
    this.onHapusProdukTap,
    this.showHeader = true,
  });

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  final NumberFormat formatRupiah = NumberFormat("#,###", "id_ID");
  final TextEditingController searchController = TextEditingController();

  String searchQuery = "";
  List<Map<String, dynamic>> produkList = [];

  @override
  void initState() {
    super.initState();
    loadProdukAwal();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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

  Future<void> loadProdukAwal() async {
    final List<Map<String, dynamic>> dataTersimpan =
        await LocalDataService.loadProduk();

    if (dataTersimpan.isNotEmpty) {
      produkList = dataTersimpan;
    } else {
      produkList = List<Map<String, dynamic>>.from(
        ProductData.produk.map((item) => Map<String, dynamic>.from(item)),
      );
    }

    for (int i = 0; i < produkList.length; i++) {
      produkList[i]["nama"] ??= "Produk";
      produkList[i]["kategori"] ??= "Produk";
      produkList[i]["kode"] ??= "KD${(i + 1).toString().padLeft(3, '0')}";
      produkList[i]["stok"] ??= 25;
      produkList[i]["harga"] ??= 0;
      produkList[i]["gambar"] ??= "";
      produkList[i]["isActive"] ??= true;
    }

    await simpanDanSinkronkanProduk();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> simpanDanSinkronkanProduk() async {
    ProductData.produk
      ..clear()
      ..addAll(produkList.map((item) => Map<String, dynamic>.from(item)));

    await LocalDataService.saveProduk(produkList);
  }

  int toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();

    if (value is String) {
      return int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ??
          defaultValue;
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

  String rupiah(int value) {
    return "Rp ${formatRupiah.format(value)}";
  }

  List<Map<String, dynamic>> get filteredProduk {
    if (searchQuery.trim().isEmpty) {
      return produkList;
    }

    final String query = searchQuery.toLowerCase().trim();

    return produkList.where((produk) {
      final String nama = produk["nama"]?.toString().toLowerCase() ?? "";
      final String kategori =
          produk["kategori"]?.toString().toLowerCase() ?? "";
      final String kode = produk["kode"]?.toString().toLowerCase() ?? "";

      return nama.contains(query) ||
          kategori.contains(query) ||
          kode.contains(query);
    }).toList();
  }

  int get totalProduk => produkList.length;

  int get totalAktif {
    int total = 0;

    for (final produk in produkList) {
      if (toBool(produk["isActive"])) {
        total++;
      }
    }

    return total;
  }

  Future<void> toggleProdukAktif(
    Map<String, dynamic> produk,
    bool value,
  ) async {
    setState(() {
      produk["isActive"] = value;
    });

    await simpanDanSinkronkanProduk();
  }

  Future<void> bukaTambahProduk() async {
    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(builder: (_) => const TambahProdukPage()),
        );

    if (!mounted) return;
    if (result == null) return;

    final Map<String, dynamic> produkBaru = Map<String, dynamic>.from(result);

    produkBaru["nama"] ??= "Produk Baru";
    produkBaru["kategori"] ??= "Produk";
    produkBaru["kode"] ??=
        "KD${(produkList.length + 1).toString().padLeft(3, '0')}";
    produkBaru["stok"] ??= 0;
    produkBaru["harga"] ??= 0;
    produkBaru["gambar"] ??= "";
    produkBaru["isActive"] ??= true;

    setState(() {
      searchQuery = "";
      searchController.clear();
      produkList.insert(0, produkBaru);
    });

    await simpanDanSinkronkanProduk();

    showSuccess("Produk berhasil ditambahkan");
  }

  Future<void> bukaEditProduk(Map<String, dynamic> produk) async {
    final int indexProduk = produkList.indexOf(produk);

    if (indexProduk < 0) {
      showSuccess("Produk tidak ditemukan");
      return;
    }

    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(
            builder:
                (_) =>
                    EditProdukPage(produk: Map<String, dynamic>.from(produk)),
          ),
        );

    if (!mounted) return;
    if (result == null) return;

    final Map<String, dynamic> produkEdit = Map<String, dynamic>.from(result);

    produkEdit["nama"] ??= produk["nama"] ?? "Produk";
    produkEdit["kategori"] ??= produk["kategori"] ?? "Produk";
    produkEdit["kode"] ??= produk["kode"] ?? "";
    produkEdit["stok"] ??= produk["stok"] ?? 0;
    produkEdit["harga"] ??= produk["harga"] ?? 0;
    produkEdit["gambar"] ??= produk["gambar"] ?? "";
    produkEdit["isActive"] ??= produk["isActive"] ?? true;

    setState(() {
      produkList[indexProduk] = produkEdit;
    });

    await simpanDanSinkronkanProduk();

    showSuccess("Produk berhasil diperbarui");
  }

  Future<void> konfirmasiHapusProduk(Map<String, dynamic> produk) async {
    final String namaProduk = produk["nama"]?.toString() ?? "produk ini";

    final bool? isHapus = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 26.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(22.w, 26.h, 22.w, 22.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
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
                  width: 78.w,
                  height: 78.w,
                  decoration: BoxDecoration(
                    color: const Color(0xffFEE2E2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xffEF4444).withOpacity(0.14),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.delete_forever_rounded,
                    color: const Color(0xffDC2626),
                    size: 42.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  "Yakin ingin menghapus produk?",
                  textAlign: TextAlign.center,
                  style: textStyle(
                    color: const Color(0xff111827),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 9.h),
                Text(
                  "Produk $namaProduk akan dihapus dari daftar produk.",
                  textAlign: TextAlign.center,
                  style: textStyle(
                    color: const Color(0xff6B7280),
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
                            backgroundColor: const Color(0xffF3F4F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            "Batal",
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
                            backgroundColor: const Color(0xffDC2626),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            "Hapus",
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

    if (isHapus == true) {
      await hapusProduk(produk);
    }
  }

  Future<void> hapusProduk(Map<String, dynamic> produk) async {
    setState(() {
      produkList.remove(produk);
    });

    await simpanDanSinkronkanProduk();

    showSuccess("Produk berhasil dihapus");
  }

  void showSuccess(String message) {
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
        duration: const Duration(milliseconds: 1000),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: appFont),
        primaryTextTheme: Theme.of(
          context,
        ).primaryTextTheme.apply(fontFamily: appFont),
      ),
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
                  buildProdukSection(),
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
                      color: const Color(0xff003A99),
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ),
            Text(
              "Produk",
              textAlign: TextAlign.center,
              style: textStyle(
                color: const Color(0xff111827),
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

  Widget buildSummarySection() {
    return Row(
      children: [
        buildSummaryCard(
          icon: Icons.inventory_2_outlined,
          title: "Produk",
          value: "$totalProduk",
        ),
        SizedBox(width: 12.w),
        buildSummaryCard(
          icon: Icons.visibility_outlined,
          title: "Tampil",
          value: "$totalAktif",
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
                color: const Color(0xffEAF0FF),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: const Color(0xff2F6BFF), size: 22.sp),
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
                      color: const Color(0xff6B7280),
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
                      color: const Color(0xff111827),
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
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              style: textStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xff111827),
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "Cari produk",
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
          onTap: bukaTambahProduk,
          child: Container(
            width: 52.w,
            height: 52.h,
            decoration: BoxDecoration(
              color: const Color(0xff2F6BFF),
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xff2F6BFF).withOpacity(0.22),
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

  Widget buildProdukSection() {
    final List<Map<String, dynamic>> data = filteredProduk;

    if (data.isEmpty) {
      return buildEmptyProduk();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "DAFTAR PRODUK",
          style: textStyle(
            color: const Color(0xff6B7280),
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
            return buildProdukCard(data[index]);
          },
        ),
      ],
    );
  }

  Widget buildProdukCard(Map<String, dynamic> produk) {
    final String nama = produk["nama"]?.toString() ?? "Produk";
    final String kategori = produk["kategori"]?.toString() ?? "Produk";
    final String kode = produk["kode"]?.toString() ?? "KD001";
    final int harga = toInt(produk["harga"]);
    final int stok = toInt(produk["stok"], defaultValue: 25);
    final String gambar = produk["gambar"]?.toString() ?? "";
    final bool isActive = toBool(produk["isActive"]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSmallCard = constraints.maxWidth < 340.w;

        final double imageWidth = isSmallCard ? 78.w : 92.w;
        final double cardHeight = isSmallCard ? 104.h : 112.h;
        final double actionSize = isSmallCard ? 34.w : 38.w;
        final double productNameSize = isSmallCard ? 14.sp : 16.sp;
        final double metaSize = isSmallCard ? 11.sp : 12.5.sp;
        final double priceSize = isSmallCard ? 15.sp : 17.sp;

        return Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: cardHeight),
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
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              buildProdukImageBox(
                image: gambar,
                kategori: kategori,
                width: imageWidth,
                height: cardHeight,
                isSmallCard: isSmallCard,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: buildProdukInfo(
                    nama: nama,
                    kode: kode,
                    stok: stok,
                    harga: harga,
                    productNameSize: productNameSize,
                    metaSize: metaSize,
                    priceSize: priceSize,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Padding(
                padding: EdgeInsets.only(right: 10.w),
                child:
                    isSmallCard
                        ? buildCompactActionColumn(
                          produk: produk,
                          isActive: isActive,
                          actionSize: actionSize,
                        )
                        : buildActionRow(
                          produk: produk,
                          isActive: isActive,
                          actionSize: actionSize,
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildProdukInfo({
    required String nama,
    required String kode,
    required int stok,
    required int harga,
    required double productNameSize,
    required double metaSize,
    required double priceSize,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: appFont,
            color: const Color(0xff2D3142),
            fontSize: productNameSize,
            fontWeight: FontWeight.w600,
            height: 1.12,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          "$kode - Stok $stok",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: appFont,
            color: const Color(0xff6B7280),
            fontSize: metaSize,
            fontWeight: FontWeight.w400,
            height: 1.15,
          ),
        ),
        SizedBox(height: 7.h),
        Text(
          rupiah(harga),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: appFont,
            color: const Color(0xff2F6BFF),
            fontSize: priceSize,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ],
    );
  }

  Widget buildProdukImageBox({
    required String image,
    required String kategori,
    required double width,
    required double height,
    required bool isSmallCard,
  }) {
    final double labelHeight = isSmallCard ? 24.h : 26.h;
    final double imageAreaHeight = height - labelHeight;
    final double iconSize = isSmallCard ? 30.sp : 34.sp;

    return SizedBox(
      width: width,
      height: height,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: imageAreaHeight,
            color: const Color(0xffF8FAFC),
            alignment: Alignment.center,
            child:
                image.isEmpty
                    ? Icon(
                      Icons.image_outlined,
                      size: iconSize,
                      color: const Color(0xff2F6BFF),
                    )
                    : buildImageFromBase64(
                      image,
                      width: width,
                      height: imageAreaHeight,
                    ),
          ),
          Container(
            width: double.infinity,
            height: labelHeight,
            color: const Color(0xffC8D1EA),
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                kategori,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: appFont,
                  color: const Color(0xff4B5563),
                  fontSize: isSmallCard ? 10.5.sp : 11.5.sp,
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildImageFromBase64(
    String image, {
    required double width,
    required double height,
  }) {
    try {
      return Image.memory(
        base64Decode(image),
        width: width,
        height: height,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      );
    } catch (_) {
      return Icon(
        Icons.image_not_supported_outlined,
        size: 34.sp,
        color: const Color(0xff2F6BFF),
      );
    }
  }

  Widget buildActionRow({
    required Map<String, dynamic> produk,
    required bool isActive,
    required double actionSize,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildActionButton(
          icon: Icons.edit_outlined,
          backgroundColor: const Color(0xffEAF0FF),
          iconColor: const Color(0xff2F6BFF),
          size: actionSize,
          onTap: () {
            bukaEditProduk(produk);
          },
        ),
        SizedBox(width: 8.w),
        buildActionButton(
          icon: Icons.delete_outline_rounded,
          backgroundColor: const Color(0xffFEE2E2),
          iconColor: const Color(0xffEF4444),
          size: actionSize,
          onTap: () {
            konfirmasiHapusProduk(produk);
          },
        ),
        SizedBox(width: 8.w),
        buildStatusSwitch(
          value: isActive,
          onChanged: (value) {
            toggleProdukAktif(produk, value);
          },
        ),
      ],
    );
  }

  Widget buildCompactActionColumn({
    required Map<String, dynamic> produk,
    required bool isActive,
    required double actionSize,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildActionButton(
              icon: Icons.edit_outlined,
              backgroundColor: const Color(0xffEAF0FF),
              iconColor: const Color(0xff2F6BFF),
              size: actionSize,
              onTap: () {
                bukaEditProduk(produk);
              },
            ),
            SizedBox(width: 6.w),
            buildActionButton(
              icon: Icons.delete_outline_rounded,
              backgroundColor: const Color(0xffFEE2E2),
              iconColor: const Color(0xffEF4444),
              size: actionSize,
              onTap: () {
                konfirmasiHapusProduk(produk);
              },
            ),
          ],
        ),
        SizedBox(height: 7.h),
        buildStatusSwitch(
          value: isActive,
          onChanged: (value) {
            toggleProdukAktif(produk, value);
          },
        ),
      ],
    );
  }

  Widget buildActionButton({
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required double size,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: iconColor, size: size * 0.53),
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
          color: value ? const Color(0xff2F6BFF) : const Color(0xffCBD5E1),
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

  Widget buildEmptyProduk() {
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
              Icons.inventory_2_outlined,
              color: const Color(0xff2F6BFF),
              size: 38.sp,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            "Produk tidak ditemukan",
            textAlign: TextAlign.center,
            style: textStyle(
              color: const Color(0xff111827),
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          SizedBox(height: 7.h),
          Text(
            "Coba gunakan kata kunci lain untuk mencari produk.",
            textAlign: TextAlign.center,
            style: textStyle(
              color: const Color(0xff6B7280),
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

class TambahProdukPage extends StatelessWidget {
  const TambahProdukPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProdukFormPage(
      title: "Tambah Produk",
      buttonText: "Simpan Produk",
      produk: null,
    );
  }
}

class EditProdukPage extends StatelessWidget {
  final Map<String, dynamic> produk;

  const EditProdukPage({super.key, required this.produk});

  @override
  Widget build(BuildContext context) {
    return ProdukFormPage(
      title: "Edit Produk",
      buttonText: "Simpan Perubahan",
      produk: produk,
    );
  }
}

class ProdukFormPage extends StatefulWidget {
  final String title;
  final String buttonText;
  final Map<String, dynamic>? produk;

  const ProdukFormPage({
    super.key,
    required this.title,
    required this.buttonText,
    required this.produk,
  });

  @override
  State<ProdukFormPage> createState() => _ProdukFormPageState();
}

class _ProdukFormPageState extends State<ProdukFormPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController kodeController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  File? fotoProduk;
  String gambarBase64 = "";
  List<String> kategoriList = [];
  String? selectedKategori;
  bool isActive = true;

  bool get isEdit => widget.produk != null;

  String formatRibuan(dynamic value) {
    final int angka = parseAngka(value?.toString() ?? "");

    if (angka <= 0) return "";

    return NumberFormat("#,###", "id_ID").format(angka);
  }

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final Map<String, dynamic> produk = widget.produk!;

      namaController.text = produk["nama"]?.toString() ?? "";
      kodeController.text = produk["kode"]?.toString() ?? "";
      stokController.text = produk["stok"]?.toString() ?? "";
      hargaController.text = formatRibuan(produk["harga"]);
      gambarBase64 = produk["gambar"]?.toString() ?? "";
      selectedKategori = produk["kategori"]?.toString();
      isActive = toBool(produk["isActive"]);
    } else {
      kodeController.text = generateKodeProduk();
    }

    loadKategoriUntukForm();
  }

  Future<void> loadKategoriUntukForm() async {
    final List<Map<String, dynamic>> kategoriTersimpan =
        await LocalDataService.loadKategori();

    final Set<String> dataKategori = {};

    for (final kategori in kategoriTersimpan) {
      final String nama = kategori["nama"]?.toString().trim() ?? "";
      final bool aktif = toBool(kategori["isActive"], defaultValue: true);

      if (nama.isNotEmpty && aktif) {
        dataKategori.add(nama);
      }
    }

    if (dataKategori.isEmpty) {
      for (final produk in ProductData.produk) {
        final String kategori = produk["kategori"]?.toString().trim() ?? "";

        if (kategori.isNotEmpty) {
          dataKategori.add(kategori);
        }
      }
    }

    if (dataKategori.isEmpty) {
      dataKategori.add("Produk");
    }

    final List<String> result = dataKategori.toList();
    result.sort();

    if (isEdit) {
      final String kategoriEdit = selectedKategori?.trim() ?? "";

      if (kategoriEdit.isNotEmpty && !result.contains(kategoriEdit)) {
        result.add(kategoriEdit);
        result.sort();
      }
    }

    selectedKategori ??= result.first;

    if (!result.contains(selectedKategori)) {
      selectedKategori = result.first;
    }

    if (!mounted) return;

    setState(() {
      kategoriList = result;
    });
  }

  @override
  void dispose() {
    namaController.dispose();
    kodeController.dispose();
    stokController.dispose();
    hargaController.dispose();
    super.dispose();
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

  int parseAngka(String value) {
    return int.tryParse(value.replaceAll(".", "").replaceAll(",", "").trim()) ??
        0;
  }

  String generateKodeProduk() {
    final int nomor = ProductData.produk.length + 1;
    return "PRD-${nomor.toString().padLeft(3, '0')}";
  }

  void kembali() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void showInfo(String message) {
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
        duration: const Duration(milliseconds: 1000),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> pilihFotoProduk() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          fotoProduk = File(image.path);
          gambarBase64 = "";
        });
      }
    } catch (_) {
      showInfo("Gagal mengambil foto produk");
    }
  }

  void hapusFotoProduk() {
    setState(() {
      fotoProduk = null;
      gambarBase64 = "";
    });
  }

  String convertFotoToBase64() {
    if (fotoProduk == null) {
      return gambarBase64;
    }

    try {
      final List<int> bytes = fotoProduk!.readAsBytesSync();
      return base64Encode(bytes);
    } catch (_) {
      return gambarBase64;
    }
  }

  void simpanProduk() {
    final String nama = namaController.text.trim();
    final String kode = kodeController.text.trim();
    final String stok = stokController.text.trim();
    final String harga = hargaController.text.trim();
    final String gambarProduk = convertFotoToBase64();

    if (nama.isEmpty) {
      showInfo("Nama produk wajib diisi");
      return;
    }

    if (selectedKategori == null || selectedKategori!.trim().isEmpty) {
      showInfo("Kategori wajib dipilih");
      return;
    }

    if (kode.isEmpty) {
      showInfo("Kode produk wajib diisi");
      return;
    }

    if (stok.isEmpty) {
      showInfo("Stok produk wajib diisi");
      return;
    }

    if (harga.isEmpty) {
      showInfo("Harga produk wajib diisi");
      return;
    }

    final Map<String, dynamic> produkFinal = {
      "nama": nama,
      "kategori": selectedKategori,
      "kode": kode,
      "stok": parseAngka(stok),
      "harga": parseAngka(harga),
      "gambar": gambarProduk,
      "isActive": isActive,
    };

    Navigator.pop(context, produkFinal);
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
        backgroundColor: const Color(0xffF4F5F7),
        body: SafeArea(
          child: Column(
            children: [
              buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 22.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildFotoProduk(),
                      SizedBox(height: 16.h),
                      buildInformasiProduk(),
                      SizedBox(height: 16.h),
                      buildDetailProduk(),
                      SizedBox(height: 16.h),
                      buildStatusProduk(),
                      SizedBox(height: 30.h),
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
                onTap: kembali,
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
              widget.title,
              textAlign: TextAlign.center,
              style: textStyle(
                color: const Color(0xff111827),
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

  Widget buildFotoProduk() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle("FOTO PRODUK"),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: pilihFotoProduk,
            child: Container(
              width: double.infinity,
              height: 190.h,
              decoration: BoxDecoration(
                color: const Color(0xffF9FAFB),
                borderRadius: BorderRadius.circular(15.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.035),
                    blurRadius: 8.r,
                    offset: Offset(0, 3.h),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: buildFotoContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFotoContent() {
    if (fotoProduk != null) {
      return buildSelectedImage(
        child: Image.file(
          fotoProduk!,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      );
    }

    if (gambarBase64.isNotEmpty) {
      try {
        return buildSelectedImage(
          child: Image.memory(
            base64Decode(gambarBase64),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
        );
      } catch (_) {
        return buildUploadPlaceholder();
      }
    }

    return buildUploadPlaceholder();
  }

  Widget buildSelectedImage({required Widget child}) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          top: 10.h,
          right: 10.w,
          child: GestureDetector(
            onTap: hapusFotoProduk,
            child: Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
          ),
        ),
        Positioned(
          left: 12.w,
          bottom: 12.h,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.55),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_rounded, color: Colors.white, size: 15.sp),
                SizedBox(width: 6.w),
                Text(
                  "Ganti Foto",
                  style: textStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          color: const Color(0xff2F6BFF),
          size: 42.sp,
        ),
        SizedBox(height: 12.h),
        Text(
          "Unggah Foto Produk",
          style: textStyle(
            color: const Color(0xff2F6BFF),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          "Rekomendasi ukuran 800x800px",
          style: textStyle(
            color: const Color(0xff6B7280),
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget buildInformasiProduk() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle("INFORMASI PRODUK"),
          SizedBox(height: 16.h),
          buildLabel("Nama Produk"),
          SizedBox(height: 8.h),
          buildTextField(
            controller: namaController,
            hintText: "Masukkan nama produk",
            keyboardType: TextInputType.text,
          ),
          SizedBox(height: 16.h),
          buildLabel("Kategori"),
          SizedBox(height: 8.h),
          buildDropdownKategori(),
        ],
      ),
    );
  }

  Widget buildDetailProduk() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle("DETAIL PRODUK"),
          SizedBox(height: 16.h),
          buildLabel("Kode Produk"),
          SizedBox(height: 8.h),
          buildTextField(
            controller: kodeController,
            hintText: "Contoh: PRD-001",
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel("Stok"),
                    SizedBox(height: 8.h),
                    buildTextField(
                      controller: stokController,
                      hintText: "0",
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel("Harga"),
                    SizedBox(height: 8.h),
                    buildTextField(
                      controller: hargaController,
                      hintText: "0",
                      keyboardType: TextInputType.number,
                      prefixText: "Rp ",
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildStatusProduk() {
    return buildCard(
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: const Color(0xffEAF0FF),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.visibility_outlined,
              color: const Color(0xff2F6BFF),
              size: 23.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tampilkan Produk",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle(
                    color: const Color(0xff111827),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isActive
                      ? "Produk akan tampil di halaman kasir"
                      : "Produk akan disembunyikan",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle(
                    color: const Color(0xff6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          buildStatusSwitch(
            value: isActive,
            onChanged: (value) {
              setState(() {
                isActive = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildCard({required Widget child}) {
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
      style: textStyle(
        color: const Color(0xff2F6BFF),
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.55,
        height: 1.1,
      ),
    );
  }

  Widget buildLabel(String title) {
    return Text(
      title,
      style: textStyle(
        color: const Color(0xff4B5563),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    String? prefixText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      height: 50.h,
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
        style: textStyle(
          color: const Color(0xff111827),
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.2,
        ),
        decoration: InputDecoration(
          prefixText: prefixText,
          prefixStyle: textStyle(
            color: const Color(0xff111827),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          hintText: hintText,
          hintStyle: textStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: const Color(0xffF9FAFB),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 13.h,
          ),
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

  Widget buildDropdownKategori() {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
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
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedKategori,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: const Color(0xff6B7280),
            size: 24.sp,
          ),
          hint: Text(
            "Pilih kategori",
            style: textStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          style: textStyle(
            color: const Color(0xff111827),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          items:
              kategoriList.map((kategori) {
                return DropdownMenuItem<String>(
                  value: kategori,
                  child: Text(
                    kategori,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
          onChanged: (value) {
            setState(() {
              selectedKategori = value;
            });
          },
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
        width: 46.w,
        height: 24.h,
        padding: EdgeInsets.all(2.5.w),
        decoration: BoxDecoration(
          color: value ? const Color(0xff2F6BFF) : const Color(0xffCBD5E1),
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

  Widget buildBottomButton() {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 18.h),
        decoration: BoxDecoration(
          color: const Color(0xffF4F5F7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 10.r,
              offset: Offset(0, -3.h),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54.h,
          child: ElevatedButton(
            onPressed: simpanProduk,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff2F6BFF),
              foregroundColor: Colors.white,
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
            child: Text(
              widget.buttonText,
              style: textStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
