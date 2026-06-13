import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String keyLanguage = "app_language";

  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyLanguage, languageCode);
  }

  static Future<String> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyLanguage) ?? "id";
  }

  static String text(String key, String languageCode) {
    final Map<String, Map<String, String>> translations = {
      "id": {
        "welcome": "Selamat Datang,",
        "search_product": "Cari produk",
        "cashier": "Kasir",
        "product": "Produk",
        "report": "Laporan",
        "calculator": "Kalkulator",
        "setting": "Pengaturan",
        "all": "Semua",
        "stock": "Stok",
        "out_of_stock": "Stok habis",
        "product_not_available": "Produk belum tersedia",
        "add_product_admin": "Tambahkan produk di menu Produk.",
        "no_active_product": "Belum ada produk aktif yang dapat dijual.",
      },
      "en": {
        "welcome": "Welcome,",
        "search_product": "Search product",
        "cashier": "Cashier",
        "product": "Products",
        "report": "Reports",
        "calculator": "Calculator",
        "setting": "Settings",
        "all": "All",
        "stock": "Stock",
        "out_of_stock": "Out of stock",
        "product_not_available": "No products available",
        "add_product_admin": "Add products from the Products menu.",
        "no_active_product": "There are no active products available for sale.",
      },
    };

    return translations[languageCode]?[key] ?? translations["id"]?[key] ?? key;
  }
}
