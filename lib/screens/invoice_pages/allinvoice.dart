import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/invoice_pages/addinvoice.dart';
import 'package:pos_system/screens/invoice_pages/invoice_details.dart';
import 'package:pos_system/services/products_printReceipt.dart';
import 'package:pos_system/sqldb.dart';

/// =======================================================
/// ================== ALL INVOICES PAGE ==================
/// =======================================================

class AllInvoicesPage extends StatefulWidget {
  const AllInvoicesPage({super.key});

  @override
  State<AllInvoicesPage> createState() => _AllInvoicesPageState();
}

class _AllInvoicesPageState extends State<AllInvoicesPage> {
  Future<void> printInvoice(Map<String, dynamic> invoice) async {
    final db = await Sqldb().db;

    // 🔹 قراءة الأصناف
    final items = await db.query(
      "invoice_items",
      where: "invoice_id = ?",
      whereArgs: [invoice['id']],
    );

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("لا توجد أصناف لهذه الفاتورة")),
      );
      return;
    }

    await InvoicePrinter.printInvoice(
      invoiceId: invoice['id'],
      invoiceDate: invoice['invoice_date'],
      customerName: invoice['customer'],
      items: items,
      total: double.parse(invoice['total'].toString()),
      paid: double.parse(invoice['paid'].toString()),
      remaining: double.parse(invoice['remaining'].toString()),
    );
  }

  List<Map<String, dynamic>> allInvoices = [];
  List<Map<String, dynamic>> filteredInvoices = [];

  bool isLoading = true;
  bool showRemainingOnly = false;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    readInvoices();
  }

  Future<void> readInvoices() async {
    final response = await Sqldb().read("invoices");

    allInvoices = List<Map<String, dynamic>>.from(response);

    // 🔥 الفرز الصحيح
    allInvoices.sort((a, b) => b['id'].compareTo(a['id']));

    filteredInvoices = List.from(allInvoices);

    setState(() {
      isLoading = false;
    });
  }

  // ================= البحث + الفلترة =================
  void applyFilters() {
    final query = searchController.text.toLowerCase();

    setState(() {
      filteredInvoices = allInvoices.where((invoice) {
        final customer = invoice['customer']?.toString().toLowerCase() ?? '';
        final invoiceNumber =
            invoice['invoice_number']?.toString().toLowerCase() ?? '';
        final remaining =
            double.tryParse(invoice['remaining']?.toString() ?? '0') ?? 0;

        final matchSearch =
            customer.contains(query) || invoiceNumber.contains(query);

        final matchRemaining = showRemainingOnly ? remaining > 0 : true;

        return matchSearch && matchRemaining;
      }).toList();
    });
  }

  void showPayBottomSheet(Map<String, dynamic> invoice) {
    TextEditingController payController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  "دفع جزء من الفاتورة",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Text("رقم الفاتورة: ${invoice['invoice_number']}"),
                Text("المتبقي: ${invoice['remaining']}"),

                const SizedBox(height: 12),

                TextField(
                  controller: payController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "المبلغ المدفوع",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  onPressed: () async {
                    final pay = double.tryParse(payController.text) ?? 0;

                    if (pay <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("أدخل مبلغ صحيح")),
                      );
                      return;
                    }

                    await applyPayment(invoice, pay);
                    Navigator.pop(context);
                  },
                  child: const Text("تأكيد الدفع"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> applyPayment(Map<String, dynamic> invoice, double pay) async {
    final oldPaid = invoice['paid'] ?? 0;
    final oldRemaining = invoice['remaining'] ?? 0;

    if (pay > oldRemaining) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("المبلغ أكبر من المتبقي")));
      return;
    }

    final newPaid = oldPaid + pay;
    final newRemaining = oldRemaining - pay;

    // ✅ تحديث الفاتورة
    await Sqldb().update(
      "invoices",
      {"paid": newPaid, "remaining": newRemaining},
      where: "id = ?",
      whereArgs: [invoice['id']],
    );

    // ✅ تحديث دين العميل (لو مش نقدي)
    if (invoice['customer'] != "نقدي") {
      final customers = await Sqldb().read("customers");

      final customer = customers.firstWhere(
        (c) => c['name'] == invoice['customer'],
        orElse: () => {},
      );

      if (customer.isEmpty) return;

      if (customer != null) {
        final oldRest =
            double.tryParse(customer['rest']?.toString() ?? '0') ?? 0;

        final newRest = (oldRest - pay);
        await Sqldb().update(
          "customers",
          {"rest": newRest < 0 ? 0 : newRest},
          where: "id = ?",
          whereArgs: [customer['id']],
        );
      }
    }

    // إعادة تحميل الفواتير
    await readInvoices();
    applyFilters();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم الدفع بنجاح"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.accent,
          icon: const Icon(Icons.add),
          label: const Text("فاتورة جديدة"),
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddInvoice()),
            );

            if (result == true) {
              isLoading = true;
              setState(() {});
              await readInvoices();
            }
          },
        ),
        appBar: AppBar(
          backgroundColor: AppColors.accent,
          title: const Text("جميع الفواتير"),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Container(
              width: 700,
              child: Column(
                children: [
                  // ================= البحث =================
                  TextField(
                    controller: searchController,
                    onChanged: (_) => applyFilters(),
                    decoration: InputDecoration(
                      hintText: "بحث باسم العميل أو رقم الفاتورة",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ================= الفلتر =================
                  CheckboxListTile(
                    value: showRemainingOnly,
                    onChanged: (value) {
                      showRemainingOnly = value!;
                      applyFilters();
                    },
                    title: const Text("إظهار الفواتير المتبقي عليها فلوس فقط"),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),

                  const SizedBox(height: 8),

                  // ================= القائمة =================
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : filteredInvoices.isEmpty
                        ? const Center(child: Text("لا توجد فواتير"))
                        : ListView.builder(
                            itemCount: filteredInvoices.length,
                            itemBuilder: (context, index) {
                              final invoice = filteredInvoices[index];
                              return invoiceCard(invoice);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= Invoice Card =================
  Widget invoiceCard(Map<String, dynamic> invoice) {
    final remaining = double.tryParse(invoice['remaining'].toString()) ?? 0;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "رقم الفاتورة: ${invoice['invoice_number']}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            infoRow("التاريخ", invoice['invoice_date']),
            infoRow("العميل", invoice['customer']),
            infoRow("الإجمالي", invoice['total']),
            infoRow("المدفوع", invoice['paid']),
            infoRow(
              "المتبقي",
              invoice['remaining'],
              valueColor: remaining > 0 ? Colors.red : Colors.green,
            ),
            if ((invoice['remaining'] ?? 0) > 0)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  showPayBottomSheet(invoice);
                },
                child: const Text("دفع الآن"),
              ),

            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.print, color: Colors.black),
                onPressed: () {
                  printInvoice(invoice);
                },
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InvoiceDetailsPage(invoice: invoice),
                    ),
                  );
                },
                child: const Text("عرض التفاصيل"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String title, dynamic value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value.toString(),
            style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
          ),
          Text(title),
        ],
      ),
    );
  }
}
