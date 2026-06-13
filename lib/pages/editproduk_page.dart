import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product_data.dart';

class EditProdukPage extends StatefulWidget {
  final Map<String, dynamic> produk;

  const EditProdukPage({super.key, required this.produk});

  @override
  State<EditProdukPage> createState() => _EditProdukPageState();
}

class _EditProdukPageState extends State<EditProdukPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController kodeController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  File? fotoProdukBaru;
  String gambarLamaBase64 = "";
  String gambarLamaPath = "";

  List<String> kategoriList = [];
  String? selectedKategori;
  bool isActive = true;

  @override
  void initState() {
    super.initState();

    kategoriList = getKategoriList();

    namaController.text = widget.produk["nama"]?.toString() ?? "";
    kodeController.text = widget.produk["kode"]?.toString() ?? "";
    stokController.text = widget.produk["stok"]?.toString() ?? "";
    hargaController.text = widget.produk["harga"]?.toString() ?? "";

    selectedKategori = widget.produk["kategori"]?.toString();
    isActive = toBool(widget.produk["isActive"]);

    gambarLamaBase64 =
        widget.produk["gambar"]?.toString() ??
        widget.produk["image"]?.toString() ??
        widget.produk["foto"]?.toString() ??
        "";

    gambarLamaPath = widget.produk["fotoPath"]?.toString() ?? "";

    if (selectedKategori == null || selectedKategori!.trim().isEmpty) {
      if (kategoriList.isNotEmpty) {
        selectedKategori = kategoriList.first;
      }
    }

    if (selectedKategori != null && !kategoriList.contains(selectedKategori)) {
      kategoriList.add(selectedKategori!);
      kategoriList.sort();
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    kodeController.dispose();
    stokController.dispose();
    hargaController.dispose();
    super.dispose();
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

  List<String> getKategoriList() {
    final Set<String> dataKategori = {};

    for (final produk in ProductData.produk) {
      final String kategori = produk["kategori"]?.toString().trim() ?? "";

      if (kategori.isNotEmpty) {
        dataKategori.add(kategori);
      }
    }

    if (dataKategori.isEmpty) {
      return ["Produk"];
    }

    final List<String> result = dataKategori.toList();
    result.sort();

    return result;
  }

  int parseAngka(String value) {
    return int.tryParse(value.replaceAll(".", "").replaceAll(",", "").trim()) ??
        0;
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
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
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
        imageQuality: 95,
      );

      if (!mounted) return;

      if (image == null) return;

      final CroppedFile? croppedImage = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 800,
        maxHeight: 800,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: "Sesuaikan Foto Produk",
            toolbarColor: const Color(0xff2F6BFF),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.white,
            activeControlsWidgetColor: const Color(0xff2F6BFF),
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: "Sesuaikan Foto Produk",
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
            doneButtonTitle: "Selesai",
            cancelButtonTitle: "Batal",
          ),
        ],
      );

      if (!mounted) return;

      if (croppedImage != null) {
        setState(() {
          fotoProdukBaru = File(croppedImage.path);
          gambarLamaBase64 = "";
          gambarLamaPath = "";
        });
      }
    } catch (_) {
      showInfo("Gagal mengambil foto produk");
    }
  }

  void hapusFotoProduk() {
    setState(() {
      fotoProdukBaru = null;
      gambarLamaBase64 = "";
      gambarLamaPath = "";
    });
  }

  String convertFotoToBase64() {
    if (fotoProdukBaru != null) {
      try {
        final List<int> bytes = fotoProdukBaru!.readAsBytesSync();
        return base64Encode(bytes);
      } catch (_) {
        return gambarLamaBase64;
      }
    }

    if (gambarLamaBase64.trim().isNotEmpty) {
      return gambarLamaBase64;
    }

    if (gambarLamaPath.trim().isNotEmpty) {
      try {
        final File file = File(gambarLamaPath);
        if (file.existsSync()) {
          final List<int> bytes = file.readAsBytesSync();
          return base64Encode(bytes);
        }
      } catch (_) {
        return "";
      }
    }

    return "";
  }

  String getFotoPathUntukSimpan() {
    if (fotoProdukBaru != null) {
      return fotoProdukBaru!.path;
    }

    return gambarLamaPath;
  }

  void simpanEditProduk() {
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

    final int stokProduk = parseAngka(stok);
    final int hargaProduk = parseAngka(harga);

    if (stokProduk < 0) {
      showInfo("Stok produk tidak valid");
      return;
    }

    if (hargaProduk <= 0) {
      showInfo("Harga produk harus lebih dari 0");
      return;
    }

    final Map<String, dynamic> produkEdit = {
      "nama": nama,
      "kategori": selectedKategori,
      "kode": kode,
      "stok": stokProduk,
      "harga": hargaProduk,
      "fotoPath": getFotoPathUntukSimpan(),
      "gambar": gambarProduk,
      "image": gambarProduk,
      "foto": gambarProduk,
      "isActive": isActive,
    };

    Navigator.pop(context, produkEdit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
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
              "Edit Produk",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xff111827),
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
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
                border: Border.all(color: const Color(0xffD7DCEA), width: 1.1),
              ),
              clipBehavior: Clip.antiAlias,
              child: buildFotoPreview(),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFotoPreview() {
    if (fotoProdukBaru != null) {
      return Stack(
        children: [
          Positioned.fill(
            child: Image.file(
              fotoProdukBaru!,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
          buildTombolHapusFoto(),
          buildLabelGantiFoto(),
        ],
      );
    }

    if (gambarLamaBase64.trim().isNotEmpty) {
      try {
        return Stack(
          children: [
            Positioned.fill(
              child: Image.memory(
                base64Decode(gambarLamaBase64),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              ),
            ),
            buildTombolHapusFoto(),
            buildLabelGantiFoto(),
          ],
        );
      } catch (_) {
        return buildFotoKosong();
      }
    }

    if (gambarLamaPath.trim().isNotEmpty) {
      try {
        final File file = File(gambarLamaPath);

        if (file.existsSync()) {
          return Stack(
            children: [
              Positioned.fill(
                child: Image.file(
                  file,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              buildTombolHapusFoto(),
              buildLabelGantiFoto(),
            ],
          );
        }
      } catch (_) {
        return buildFotoKosong();
      }
    }

    return buildFotoKosong();
  }

  Widget buildFotoKosong() {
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
          style: TextStyle(
            color: const Color(0xff2F6BFF),
            fontSize: 16.sp,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          "Rekomendasi ukuran 800x800px",
          style: TextStyle(
            color: const Color(0xff6B7280),
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget buildTombolHapusFoto() {
    return Positioned(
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
          child: Icon(Icons.close_rounded, color: Colors.white, size: 20.sp),
        ),
      ),
    );
  }

  Widget buildLabelGantiFoto() {
    return Positioned(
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
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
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
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                  style: TextStyle(
                    color: const Color(0xff111827),
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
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
                  style: TextStyle(
                    color: const Color(0xff6B7280),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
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
        border: Border.all(color: const Color(0xffD7DCEA), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: const Color(0xff2F6BFF),
        fontSize: 11.sp,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.6,
        height: 1.1,
      ),
    );
  }

  Widget buildLabel(String title) {
    return Text(
      title,
      style: TextStyle(
        color: const Color(0xff4B5563),
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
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
    return SizedBox(
      height: 50.h,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        style: TextStyle(
          color: const Color(0xff111827),
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        decoration: InputDecoration(
          prefixText: prefixText,
          prefixStyle: TextStyle(
            color: const Color(0xff111827),
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14.sp,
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
            borderSide: const BorderSide(color: Color(0xffD7DCEA), width: 1.1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13.r),
            borderSide: const BorderSide(color: Color(0xffD7DCEA), width: 1.1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13.r),
            borderSide: const BorderSide(color: Color(0xff2F6BFF), width: 1.3),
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
        border: Border.all(color: const Color(0xffD7DCEA), width: 1.1),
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
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
          style: TextStyle(
            color: const Color(0xff111827),
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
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
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8.r,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54.h,
          child: ElevatedButton(
            onPressed: simpanEditProduk,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff2F6BFF),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
            child: Text(
              "Simpan Perubahan",
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
