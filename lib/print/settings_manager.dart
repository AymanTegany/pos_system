import 'package:shared_preferences/shared_preferences.dart';

class SettingsManager {
  static String shopName = "سمارت لخدمات الموبايل";
  static String shopAddress = "الشرقية - فاقوس - الروضة بجوار كوبري الحاجر";
  static String shopPhone = "01111567511";
  static String terms =
      "• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم";
  static double printerWidth = 80.0;
  static String printerName = "الطابعة الافتراضية";
  static String printerId = ""; // معرف الطابعة الفريد
  static String currency = "ج.م";

  // تحميل الإعدادات من ذاكرة الجهاز
  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    shopName = prefs.getString('shopName') ?? shopName;
    shopAddress = prefs.getString('shopAddress') ?? shopAddress;
    shopPhone = prefs.getString('shopPhone') ?? shopPhone;
    terms = prefs.getString('terms') ?? terms;
    printerWidth = prefs.getDouble('printerWidth') ?? printerWidth;
    printerName = prefs.getString('printerName') ?? printerName;
    printerId = prefs.getString('printerId') ?? "";
    currency = prefs.getString('currency') ?? currency;
  }

  // حفظ الإعدادات في ذاكرة الجهاز
  static Future<void> saveSettings({
    required String name,
    required String address,
    required String phone,
    required String shopTerms,
    required double width,
    required String pName,
    required String pId,
    required String curr,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopName', name);
    await prefs.setString('shopAddress', address);
    await prefs.setString('shopPhone', phone);
    await prefs.setString('terms', shopTerms);
    await prefs.setDouble('printerWidth', width);
    await prefs.setString('printerName', pName);
    await prefs.setString('printerId', pId);
    await prefs.setString('currency', curr);

    // تحديث القيم في الذاكرة الحالية (RAM)
    shopName = name;
    shopAddress = address;
    shopPhone = phone;
    terms = shopTerms;
    printerWidth = width;
    printerName = pName;
    printerId = pId;
    currency = curr;
  }
}
