import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'settings_manager.dart';
import 'package:pos_system/print/printReceipt.dart';

class ReceiptSettingsPage extends StatefulWidget {
  const ReceiptSettingsPage({super.key});

  @override
  State<ReceiptSettingsPage> createState() => _ReceiptSettingsPageState();
}

class _ReceiptSettingsPageState extends State<ReceiptSettingsPage> {
  final name = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final terms = TextEditingController();

  double width = 80;
  List<Printer> printers = [];
  Printer? selectedPrinter;
  pw.Font? cachedFont;
  bool isLoading = true;

  Timer? _debounce;

  void _onChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();

    name.text = SettingsManager.shopName;
    address.text = SettingsManager.shopAddress;
    phone.text = SettingsManager.shopPhone;
    terms.text = SettingsManager.terms;
    width = SettingsManager.printerWidth;
    _initData();
  }

  Future<void> _initData() async {
    try {
      final fontData = await rootBundle.load(
        "fonts/Cairo-VariableFont_slnt,wght.ttf",
      );
      cachedFont = pw.Font.ttf(fontData);

      final list = await Printing.listPrinters();

      if (SettingsManager.printerId.isNotEmpty) {
        try {
          selectedPrinter = list.firstWhere(
            (p) => p.url == SettingsManager.printerId,
          );
        } catch (e) {
          selectedPrinter = null;
        }
      }

      setState(() {
        printers = list;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    name.dispose();
    address.dispose();
    phone.dispose();
    terms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إعدادات الفاتورة"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                // ================= LEFT (Settings) =================
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.grey.shade100,
                    padding: const EdgeInsets.all(20),
                    child: ListView(
                      children: [
                        const Text(
                          "بيانات المحل",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),

                        _buildField("اسم المحل", name),
                        _buildField("العنوان", address),
                        _buildField("رقم الهاتف", phone),

                        const SizedBox(height: 20),

                        const Text(
                          "الشروط",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        TextField(
                          controller: terms,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _onChanged(),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          "عرض الطابعة",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        DropdownButtonFormField<double>(
                          value: width,
                          items: const [
                            DropdownMenuItem(value: 58, child: Text("58 mm")),
                            DropdownMenuItem(value: 70, child: Text("70 mm")),
                            DropdownMenuItem(value: 75, child: Text("75 mm")),
                            DropdownMenuItem(value: 80, child: Text("80 mm")),
                          ],
                          onChanged: (v) {
                            setState(() {
                              width = v!;
                            });
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          "اختيار الطابعة",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        DropdownButtonFormField<Printer>(
                          value: selectedPrinter,
                          items: printers.map((p) {
                            return DropdownMenuItem(
                              value: p,
                              child: Text(p.name),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setState(() {
                              selectedPrinter = v;
                            });
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "اختر طابعة",
                          ),
                        ),

                        const SizedBox(height: 30),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () async {
                            await SettingsManager.saveSettings(
                              name: name.text,
                              address: address.text,
                              phone: phone.text,
                              shopTerms: terms.text,
                              width: width,
                              pName: selectedPrinter?.name ?? "",
                              pId: selectedPrinter?.url ?? "",
                              curr: SettingsManager.currency,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("تم حفظ الإعدادات")),
                            );
                          },
                          child: const Text("💾 حفظ الإعدادات"),
                        ),
                      ],
                    ),
                  ),
                ),

                // ================= RIGHT (Preview) =================
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.white,
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: SizedBox(
                      width: 400, // مقاس ثابت للعرض في الشاشة
                      child: PdfPreview(
                        canChangeOrientation: false,
                        canChangePageFormat: false,
                        canDebug: false,
                        build: (format) async {
                          final pdf = await _generatePdf();
                          return pdf.save();
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ================= UI =================
  Widget _buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => _onChanged(),
      ),
    );
  }

  // ================= PDF =================
  Future<pw.Document> _generatePdf() async {
    // استدعاء الكود الموحد من ReceiptPrinter
    return ReceiptPrinter.buildMaintenanceDocument(
      orderId: 101,
      selectedBrand: "Samsung",
      selectedModel: "A50",
      selectedProblem: "تغيير شاشة",
      owner: "محمد أحمد",
      ownerPhone: "0123456789",
      nowtime: "2023-10-27 10:00",
      expectedDate: "2023-10-28 18:00",
      price: 500.0,
      deposit: 100.0,
      remaining: 400.0,
      notes: "مثال لملاحظات الفاتورة",
      terms: terms.text, // يأخذ من الحقل الحالي للمعاينة
      shopNameOverride: name.text, // يأخذ من الحقل الحالي للمعاينة
      shopAddressOverride: address.text, // يأخذ من الحقل الحالي للمعاينة
      shopPhoneOverride: phone.text, // يأخذ من الحقل الحالي للمعاينة
      printerWidthOverride: width, // يأخذ من العرض المختار حالياً
    );
  }
}
