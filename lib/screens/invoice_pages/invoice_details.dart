import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
// تأكد من استيراد ملفاتك الخاصة
// import 'package:pos_system/helper.dart';
// import 'package:pos_system/sqldb.dart';

class InvoiceDetailsPage extends StatefulWidget {
  final Map<String, dynamic> invoice;
  const InvoiceDetailsPage({super.key, required this.invoice});

  @override
  State<InvoiceDetailsPage> createState() => _InvoiceDetailsPageState();
}

class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    readItems();
  }

  Future<void> readItems() async {
    // محاكاة لجلب البيانات، استبدلها بـ Sqldb الخاص بك
    await Future.delayed(const Duration(milliseconds: 500));
    // هنا يتم جلب البيانات الفعلية من قاعدة البيانات
    setState(() {
      // items = ...
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;

    return Scaffold(
      backgroundColor: Colors.grey[200], // خلفية رمادية لإبراز "الورقة"
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        title: Text("فاتورة بيع رقم ${invoice['invoice_number']}"),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 10,
                ),
                child: Center(
                  child: Container(
                    width: 900,
                    height: 800,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          // --- الجزء العلوي: هيدر الفاتورة ---
                          _buildInvoiceHeader(invoice),

                          // --- الجزء الثاني: جدول الأصناف ---
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Table(
                              border: TableBorder.all(
                                color: Colors.grey.shade400,
                                width: 0.5,
                              ),
                              columnWidths: const {
                                0: FlexColumnWidth(0.5), // م
                                1: FlexColumnWidth(3), // اسم الصنف
                                2: FlexColumnWidth(1), // الكمية
                                3: FlexColumnWidth(1), // السعر
                                4: FlexColumnWidth(1.2), // الإجمالي
                              },
                              children: [
                                // رأس الجدول
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                  ),
                                  children: [
                                    _cell("م", isBold: true),
                                    _cell("اسم الصنف", isBold: true),
                                    _cell("الكمية", isBold: true),
                                    _cell("السعر", isBold: true),
                                    _cell("الإجمالي", isBold: true),
                                  ],
                                ),
                                // بيانات الأصناف
                                ...List.generate(items.length, (index) {
                                  final item = items[index];
                                  return TableRow(
                                    children: [
                                      _cell("${index + 1}"),
                                      _cell(
                                        item['product'].toString(),
                                        align: TextAlign.right,
                                      ),
                                      _cell(item['quantity'].toString()),
                                      _cell(item['price'].toString()),
                                      _cell(
                                        item['total'].toString(),
                                        isBold: true,
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                          Spacer(),
                          // --- الجزء الثالث: ملخص الحساب ---
                          _buildSummarySection(invoice),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // ويدجت بيانات العميل والفاتورة بشكل منسق
  Widget _buildInvoiceHeader(Map invoice) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "فاتورة مبيعات",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(thickness: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoText("رقم الفاتورة", invoice['invoice_number'].toString()),
              _infoText("التاريخ", invoice['invoice_date'].toString()),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoText("العميل", invoice['customer'] ?? "نقدي"),
              _infoText(
                "حالة الدفع",
                invoice['remaining'] == 0 ? "خالص" : "متبقي",
                color: invoice['remaining'] == 0 ? Colors.green : Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(Map invoice) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.all(20),
      margin: EdgeInsets.all(20),
      child: SizedBox(
        width: 300,
        child: Container(
          padding: EdgeInsets.all(10),
          color: Colors.grey.shade100,
          child: Column(
            children: [
              _summaryRow("الإجمالي الكلي", "${invoice['total']}"),
              _summaryRow("المدفوع نقداً", "${invoice['paid']}"),
              const Divider(),
              _summaryRow(
                "المتبقي دين",
                "${invoice['remaining']}",
                isBold: true,
                color: Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // مساعد لبناء أسطر المعلومات
  Widget _infoText(String label, String value, {Color? color}) {
    return Row(
      children: [
        Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value, style: TextStyle(color: color ?? Colors.black87)),
      ],
    );
  }

  // مساعد لبناء أسطر الملخص
  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // خلية الجدول مع تحسين التنسيق
  Widget _cell(
    String text, {
    bool isBold = false,
    Color? color,
    TextAlign align = TextAlign.center,
  }) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: color ?? Colors.black,
        ),
      ),
    );
  }
}
