import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalTransaksiService {
  static const String transaksiKey = "data_transaksi";

  static Future<List<Map<String, dynamic>>> loadTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(transaksiKey);

    if (data == null || data.isEmpty) return [];

    final List decoded = jsonDecode(data);

    return decoded.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static Future<void> saveTransaksi(
    List<Map<String, dynamic>> transaksi,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(transaksiKey, jsonEncode(transaksi));
  }

  static Future<void> tambahTransaksi(
    Map<String, dynamic> transaksiBaru,
  ) async {
    final List<Map<String, dynamic>> transaksi = await loadTransaksi();

    transaksi.insert(0, transaksiBaru);

    await saveTransaksi(transaksi);
  }
}
