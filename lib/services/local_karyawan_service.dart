import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalKaryawanService {
  static const String karyawanKey = "data_karyawan";

  static const String emailAdminLama = "admin@kasirk.com";
  static const String emailAdminBaru = "admin@gmail.com";

  static final List<Map<String, dynamic>> _defaultKaryawan = [
    {
      "id": "ADM001",
      "kode": "ADM-001",
      "nama": "Admin Toko",
      "email": emailAdminBaru,
      "password": "admin123",
      "tugas": "Administrator",
      "role": "admin",
      "isActive": true,
    },
    {
      "id": "KSR001",
      "kode": "KSR-001",
      "nama": "Kasir Andi",
      "email": "kasir1@gmail.com",
      "password": "123456",
      "tugas": "Kasir",
      "role": "kasir",
      "isActive": true,
    },
    {
      "id": "KSR002",
      "kode": "KSR-002",
      "nama": "Kasir Siti",
      "email": "kasir2@gmail.com",
      "password": "123456",
      "tugas": "Kasir",
      "role": "kasir",
      "isActive": true,
    },
    {
      "id": "KSR003",
      "kode": "KSR-003",
      "nama": "Kasir Budi",
      "email": "kasir3@gmail.com",
      "password": "123456",
      "tugas": "Kasir",
      "role": "kasir",
      "isActive": true,
    },
  ];

  static Future<List<Map<String, dynamic>>> loadKaryawan() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(karyawanKey);

    if (data == null || data.trim().isEmpty) {
      final List<Map<String, dynamic>> defaultData =
          _defaultKaryawan.map((item) {
            return Map<String, dynamic>.from(item);
          }).toList();

      await saveKaryawan(defaultData);
      return defaultData;
    }

    try {
      final dynamic decoded = jsonDecode(data);

      if (decoded is! List) {
        final List<Map<String, dynamic>> defaultData =
            _defaultKaryawan.map((item) {
              return Map<String, dynamic>.from(item);
            }).toList();

        await saveKaryawan(defaultData);
        return defaultData;
      }

      final List<Map<String, dynamic>> karyawan =
          decoded
              .map<Map<String, dynamic>>((item) {
                if (item is Map) {
                  return Map<String, dynamic>.from(item);
                }

                return <String, dynamic>{};
              })
              .where((item) => item.isNotEmpty)
              .toList();

      final bool adaPerubahan = _migrasiEmailAdmin(karyawan);

      if (adaPerubahan) {
        await saveKaryawan(karyawan);
      }

      return karyawan;
    } catch (_) {
      final List<Map<String, dynamic>> defaultData =
          _defaultKaryawan.map((item) {
            return Map<String, dynamic>.from(item);
          }).toList();

      await saveKaryawan(defaultData);
      return defaultData;
    }
  }

  static bool _migrasiEmailAdmin(List<Map<String, dynamic>> karyawan) {
    bool adaPerubahan = false;

    for (final item in karyawan) {
      final String id = item["id"]?.toString().trim() ?? "";
      final String kode = item["kode"]?.toString().trim() ?? "";
      final String role = item["role"]?.toString().trim().toLowerCase() ?? "";
      final String email = item["email"]?.toString().trim().toLowerCase() ?? "";

      final bool isAdminUtama =
          id == "ADM001" || kode == "ADM-001" || role == "admin";

      if (isAdminUtama && email == emailAdminLama.toLowerCase()) {
        item["email"] = emailAdminBaru;
        adaPerubahan = true;
      }

      if (isAdminUtama) {
        item["password"] ??= "admin123";
        item["role"] = "admin";
        item["tugas"] ??= "Administrator";
        item["isActive"] ??= true;
      }
    }

    return adaPerubahan;
  }

  static Future<void> saveKaryawan(List<Map<String, dynamic>> karyawan) async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> dataBersih =
        karyawan.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

    await prefs.setString(karyawanKey, jsonEncode(dataBersih));
  }

  static Future<void> tambahKaryawan(Map<String, dynamic> karyawanBaru) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    karyawan.insert(0, Map<String, dynamic>.from(karyawanBaru));

    await saveKaryawan(karyawan);
  }

  static Future<void> updateKaryawan(
    String id,
    Map<String, dynamic> dataBaru,
  ) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    final int index = karyawan.indexWhere((item) {
      return item["id"]?.toString() == id;
    });

    if (index == -1) return;

    karyawan[index] = Map<String, dynamic>.from(dataBaru);

    await saveKaryawan(karyawan);
  }

  static Future<void> hapusKaryawan(String id) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    karyawan.removeWhere((item) {
      return item["id"]?.toString() == id;
    });

    await saveKaryawan(karyawan);
  }

  static Future<bool> emailSudahDigunakan(
    String email, {
    String? kecualiId,
  }) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    final String emailInput = email.trim().toLowerCase();

    return karyawan.any((item) {
      final String itemEmail =
          item["email"]?.toString().trim().toLowerCase() ?? "";
      final String itemId = item["id"]?.toString() ?? "";

      if (kecualiId != null && itemId == kecualiId) {
        return false;
      }

      return itemEmail == emailInput;
    });
  }

  static Future<Map<String, dynamic>?> cariAkunUntukLogin({
    required String email,
    required String password,
  }) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    final String emailInput = email.trim().toLowerCase();

    for (final item in karyawan) {
      final String itemEmail =
          item["email"]?.toString().trim().toLowerCase() ?? "";
      final String itemPassword = item["password"]?.toString() ?? "";
      final bool akunAktif = item["isActive"] == true;

      if (itemEmail == emailInput && itemPassword == password && akunAktif) {
        return item;
      }
    }

    return null;
  }

  static Future<String> buatKodeBaru(String role) async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    final String prefix = role == "admin" ? "ADM" : "KSR";

    int angkaTerbesar = 0;

    for (final item in karyawan) {
      final String kode = item["kode"]?.toString() ?? "";

      if (!kode.startsWith(prefix)) continue;

      final match = RegExp(r'(\d+)$').firstMatch(kode);

      if (match != null) {
        final int angka = int.tryParse(match.group(1) ?? "0") ?? 0;

        if (angka > angkaTerbesar) {
          angkaTerbesar = angka;
        }
      }
    }

    final int angkaBaru = angkaTerbesar + 1;

    return "$prefix-${angkaBaru.toString().padLeft(3, "0")}";
  }

  static Future<int> jumlahAdminAktif() async {
    final List<Map<String, dynamic>> karyawan = await loadKaryawan();

    return karyawan.where((item) {
      final String role =
          item["role"]?.toString().trim().toLowerCase() ?? "kasir";
      final bool aktif = item["isActive"] == true;

      return role == "admin" && aktif;
    }).length;
  }
}
