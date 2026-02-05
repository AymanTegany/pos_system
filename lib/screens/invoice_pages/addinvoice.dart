import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/product.dart';
import 'package:pos_system/services/products_printReceipt.dart';
import 'package:pos_system/sqldb.dart';
import 'package:dropdown_search/dropdown_search.dart';

class AddInvoice extends StatefulWidget {
  const AddInvoice({super.key});

  @override
  State<AddInvoice> createState() => _AddInvoiceState();
}

class _AddInvoiceState extends State<AddInvoice> {
  Map? selectedCustomer;
  bool On_account = false;
  TextEditingController paid = TextEditingController();
  TextEditingController person = TextEditingController();
  final FocusNode personFocusNode = FocusNode();

  TextEditingController customer = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController address = TextEditingController();
  // اجمالي الصفوف
  double get totalInvoice {
    double total = 0;
    for (final row in rows) {
      total += row.total;
    }
    return total;
  }

  TableRow buildInvoiceRow(InvoiceRow row) {
    return TableRow(
      children: [
        // ===== المنتج =====
        Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: 50,
            child: RawAutocomplete<String>(
              textEditingController: row.productController,
              focusNode: row.productFocusNode,

              //  مصدر الاقتراحات
              optionsBuilder: (TextEditingValue value) {
                if (value.text.isEmpty) {
                  return const Iterable<String>.empty();
                }

                final input = value.text.trim();

                return products
                    .where((p) {
                      final name = p['ProductName']?.toString() ?? '';
                      final code = p['code']?.toString() ?? '';

                      return name.contains(input) || code.startsWith(input);
                    })
                    .map((p) => p['ProductName'].toString());
              },

              //  شكل حقل الإدخال
              fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    hintText: "المنتج او كوده",
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                );
              },

              optionsViewBuilder: (context, onSelected, options) {
                return Container(
                  height: 200,
                  child: Material(
                    color: Colors.amberAccent.shade100,
                    elevation: 4,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          title: Text(option),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                );
              },

              onSelected: (selected) {
                row.productController.text = selected;

                final product = products.firstWhere(
                  (p) => p['ProductName'] == selected,
                  orElse: () => {},
                );

                row.priceController.text = product['price']?.toString() ?? "0";

                setState(() {});
              },
            ),
          ),
        ),

        // ===== الكمية =====
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: row.quantityController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
        ),

        // ===== السعر =====
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: row.priceController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
        ),

        // ===== الإجمالي + حذف =====
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                row.total.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: rows.length == 1
                    ? null
                    : () {
                        setState(() {
                          row.dispose(); // مهم
                          rows.remove(row);
                        });
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }

  double get remaining {
    final p = double.tryParse(paid.text) ?? 0;
    final r = totalInvoice - p;
    return r < 0 ? 0 : r;
  }

  final List<InvoiceRow> rows = [];

  // ReadData prodoucts from database
  List products = [];
  Future<void> readData() async {
    final response = await Sqldb().read("products");
    setState(() {
      products = List.from(response);
    });
  }

  // ReadData persons from database
  List customers = [];
  Future<void> readCustomers() async {
    final response = await Sqldb().read("customers");
    setState(() {
      customers = List.from(response);
    });
  }

  @override
  void initState() {
    super.initState();
    readData();
    readCustomers();
    rows.add(InvoiceRow());
  }

  @override
  void dispose() {
    for (final row in rows) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        title: Text("انشاء فاتورة "),
      ),
      backgroundColor: Colors.grey.shade200,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Container(
            width: 700,
            margin: EdgeInsets.all(10),
            color: Colors.grey.shade100,
            child: Column(
              children: [
                // ================= الجزء العلوي (الجدول) =================
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          margin: EdgeInsets.all(15),

                          width: 650,
                          color: Colors.grey.shade200,
                          child: Table(
                            border: TableBorder.all(color: Colors.grey),
                            columnWidths: const {
                              0: FlexColumnWidth(1),
                              1: FlexColumnWidth(1),
                              2: FlexColumnWidth(1),
                              3: FlexColumnWidth(1),
                            },
                            children: [
                              // ===== Header =====
                              const TableRow(
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                ),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      "الصنف",
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      "الكمية",
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      "السعر",
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      "الإجمالي",
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),

                              // ===== Rows =====
                              ...rows
                                  .map((row) => buildInvoiceRow(row))
                                  .toList(),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        IconButton(
                          icon: const Icon(Icons.add_box_sharp),
                          onPressed: () {
                            setState(() {
                              rows.add(InvoiceRow());
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // ================= الجزء الثابت تحت =================
                Container(
                  margin: EdgeInsets.all(15),

                  width: 600,
                  padding: const EdgeInsets.symmetric(vertical: 12),

                  child: Column(
                    children: [
                      // الإجمالي
                      Container(
                        height: 40,
                        color: AppColors.accent,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            const Text(
                              "الإجمالي",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              totalInvoice.toStringAsFixed(2),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),
                      // شرط إظهار التعامل "على الحساب"
                      On_account
                          ? Container(
                              width: 500, // عرض الكارت الخارجي
                              child: Column(
                                children: [
                                  // ================== كارت بيانات الحساب ==================
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                      horizontal: 20,
                                    ),
                                    constraints: const BoxConstraints(
                                      maxWidth: 600, // أقصى عرض للكارت
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // ============ صف اختيار العميل ============
                                        Row(
                                          children: [
                                            // أيقونة العميل
                                            const Icon(Icons.person),
                                            const SizedBox(width: 10),

                                            // حقل البحث مع الإكمال التلقائي
                                            Expanded(
                                              child: RawAutocomplete<String>(
                                                textEditingController: person,
                                                focusNode: personFocusNode,

                                                // فلترة العملاء أثناء الكتابة
                                                optionsBuilder: (value) {
                                                  if (value.text.isEmpty) {
                                                    return const Iterable<
                                                      String
                                                    >.empty();
                                                  }
                                                  return customers
                                                      .map(
                                                        (c) => c['name']
                                                            .toString(),
                                                      )
                                                      .where(
                                                        (name) => name
                                                            .toLowerCase()
                                                            .contains(
                                                              value.text
                                                                  .toLowerCase(),
                                                            ),
                                                      );
                                                },

                                                // شكل حقل الإدخال
                                                fieldViewBuilder:
                                                    (
                                                      context,
                                                      controller,
                                                      focusNode,
                                                      onSubmit,
                                                    ) {
                                                      return TextField(
                                                        controller: controller,
                                                        focusNode: focusNode,
                                                        decoration:
                                                            const InputDecoration(
                                                              hintText:
                                                                  "العميل",
                                                              border:
                                                                  OutlineInputBorder(),
                                                              isDense: true,
                                                            ),
                                                      );
                                                    },

                                                // شكل قائمة النتائج
                                                optionsViewBuilder:
                                                    (
                                                      context,
                                                      onSelected,
                                                      options,
                                                    ) {
                                                      return Material(
                                                        elevation: 4,
                                                        child: SizedBox(
                                                          height: 200,
                                                          child: ListView.builder(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            itemCount:
                                                                options.length,
                                                            itemBuilder: (context, index) {
                                                              final option =
                                                                  options
                                                                      .elementAt(
                                                                        index,
                                                                      );
                                                              return ListTile(
                                                                title: Text(
                                                                  option,
                                                                ),
                                                                onTap: () =>
                                                                    onSelected(
                                                                      option,
                                                                    ),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      );
                                                    },

                                                // عند اختيار عميل
                                                onSelected: (selected) {
                                                  person.text = selected;
                                                  selectedCustomer = customers
                                                      .firstWhere(
                                                        (c) =>
                                                            c['name'] ==
                                                            selected,
                                                        orElse: () => null,
                                                      );
                                                  setState(() {});
                                                },
                                              ),
                                            ),

                                            const SizedBox(width: 10),

                                            // زر إضافة عميل جديد
                                            TextButton(
                                              onPressed: () async {
                                                showModalBottomSheet(
                                                  context: context,
                                                  builder: (context) => Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10.0,
                                                        ),
                                                    child: Container(
                                                      width: 400,
                                                      height: 400,
                                                      child: Column(
                                                        children: [
                                                          const Text(
                                                            "بينات العميل ",
                                                            style: TextStyle(
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 12,
                                                          ),
                                                          TextField(
                                                            controller:
                                                                customer,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "اسم العميل",
                                                                  border:
                                                                      OutlineInputBorder(),
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 12,
                                                          ),
                                                          TextField(
                                                            controller: phone,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "رقم الهاتف",
                                                                  border:
                                                                      OutlineInputBorder(),
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 12,
                                                          ),
                                                          TextField(
                                                            controller: address,
                                                            decoration: InputDecoration(
                                                              labelText:
                                                                  "العنوان (اختياري)",
                                                              border:
                                                                  OutlineInputBorder(),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                          ElevatedButton(
                                                            onPressed: () async {
                                                              if (customer
                                                                      .text
                                                                      .isNotEmpty &&
                                                                  phone
                                                                      .text
                                                                      .isNotEmpty) {
                                                                final response = await Sqldb().insert(
                                                                  "customers",
                                                                  {
                                                                    "name":
                                                                        customer
                                                                            .text,
                                                                    "phone": phone
                                                                        .text,
                                                                    "address":
                                                                        address
                                                                            .text,
                                                                  },
                                                                );
                                                                if (response >
                                                                    0) {
                                                                  Navigator.pop(
                                                                    context,
                                                                  );

                                                                  ScaffoldMessenger.of(
                                                                    this.context,
                                                                  ).showSnackBar(
                                                                    SnackBar(
                                                                      content: Text(
                                                                        "تم اضافة عميل جديد بنجاح",
                                                                      ),
                                                                      backgroundColor:
                                                                          Colors
                                                                              .green,
                                                                    ),
                                                                  );
                                                                  readCustomers();
                                                                }
                                                              }
                                                            },
                                                            child: Text(
                                                              "حفظ العميل",
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },

                                              child: const Text("عميل جديد؟"),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 30),

                                        // ============ صف المدفوع والمتبقي ============
                                        Row(
                                          children: [
                                            // عنوان المدفوع
                                            const Text(
                                              "المدفوع",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(width: 10),

                                            // حقل إدخال المبلغ المدفوع
                                            Container(
                                              width: 100,
                                              child: Expanded(
                                                child: TextField(
                                                  controller: paid,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  onChanged: (_) =>
                                                      setState(() {}),
                                                  decoration:
                                                      const InputDecoration(
                                                        isDense: true,
                                                        border:
                                                            OutlineInputBorder(),
                                                      ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 100),
                                            // ============ عرض المبلغ المتبقي ============
                                            Container(
                                              height: 40,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                children: [
                                                  const Text(
                                                    "المتبقي: ",
                                                    style: TextStyle(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),

                                                  // قيمة المتبقي مع تغيير اللون
                                                  Text(
                                                    remaining.toStringAsFixed(
                                                      2,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: remaining == 0
                                                          ? Colors.green
                                                          : Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 10),
                                ],
                              ),
                            )
                          // ============ زر تفعيل التعامل على الحساب ============
                          : Align(
                              alignment: AlignmentGeometry.topRight,
                              child: Container(
                                height: 20,
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      On_account = true;
                                    });
                                  },
                                  child: const Text("علي حساب ؟"),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),

                SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // زر الحفظ فقط
                    ElevatedButton(
                      onPressed: () => _processInvoice(shouldPrint: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        minimumSize: const Size(180, 50),
                      ),
                      child: const Text("حفظ الفاتورة"),
                    ),
                    const SizedBox(width: 20),
                    // زر الحفظ والطباعة
                    ElevatedButton(
                      onPressed: () => _processInvoice(shouldPrint: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(180, 50),
                      ),
                      child: const Text("حفظ + طباعة"),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _processInvoice({required bool shouldPrint}) async {
    // 1. التحقق من صحة البيانات (Validation)
    bool hasValidRow = rows.any((row) {
      final qty = double.tryParse(row.quantityController.text);
      final price = double.tryParse(row.priceController.text);
      return row.productController.text.isNotEmpty &&
          qty != null &&
          price != null &&
          qty > 0 &&
          price > 0;
    });

    if (!hasValidRow) {
      _showSnackBar("أدخل منتج واحد على الأقل ببيانات صحيحة", Colors.red);
      return;
    }

    if (On_account && selectedCustomer == null) {
      _showSnackBar("اختر العميل للبيع على الحساب", Colors.red);
      return;
    }

    // 2. تجهيز البيانات الأساسية
    final invoiceDate =
        "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}";
    final paidAmount = double.tryParse(paid.text) ?? 0;

    // 3. حفظ الفاتورة في قاعدة البيانات
    final invoiceId = await Sqldb().insert("invoices", {
      "invoice_date": invoiceDate,
      "total": totalInvoice,
      "paid": On_account ? paidAmount : totalInvoice,
      "remaining": On_account ? remaining : 0,
      "customer": On_account ? person.text : "نقدي",
      "invoice_number": "", // سنحدثه بالـ ID بعد قليل
    });

    // تحديث رقم الفاتورة ليطابق الـ ID
    await Sqldb().update(
      "invoices",
      {"invoice_number": invoiceId.toString()},
      where: "id = ?",
      whereArgs: [invoiceId],
    );

    // 4. حفظ الأصناف وتحديث كشف حساب العميل
    for (final row in rows) {
      if (row.productController.text.isEmpty) continue;
      await Sqldb().insert("invoice_items", {
        "invoice_id": invoiceId,
        "product": row.productController.text,
        "quantity": double.tryParse(row.quantityController.text) ?? 0,
        "price": double.tryParse(row.priceController.text) ?? 0,
        "total": row.total,
      });
    }

    // تسجيل العملية في كشف الحساب (Log) إذا كان البيع "آجل"
    if (On_account && selectedCustomer != null) {
      // تسجيل إجمالي الفاتورة كمديونية
      await Sqldb().addTransaction(
        customerId: selectedCustomer!['id'],
        actionType: "فاتورة مبيعات",
        amount: totalInvoice,
        notes: "فاتورة رقم $invoiceId",
      );

      // تسجيل المبلغ المدفوع (إن وُجد) كخصم من المديونية
      if (paidAmount > 0) {
        await Sqldb().addTransaction(
          customerId: selectedCustomer!['id'],
          actionType: "سداد من فاتورة",
          amount: -paidAmount,
          notes: "دفعة نقدية من فاتورة رقم $invoiceId",
        );
      }
    }

    // 5. الطباعة (إذا طُلب ذلك)
    if (shouldPrint) {
      await InvoicePrinter.printInvoice(
        invoiceId: invoiceId,
        invoiceDate: invoiceDate,
        customerName: On_account ? person.text : "نقدي",
        items: rows.where((r) => r.productController.text.isNotEmpty).map((
          row,
        ) {
          return {
            "product": row.productController.text,
            "quantity": row.quantityController.text,
            "price": row.priceController.text,
            "total": row.total.toStringAsFixed(2),
          };
        }).toList(),
        total: totalInvoice,
        paid: On_account ? paidAmount : totalInvoice,
        remaining: On_account ? remaining : 0,
      );
    }

    // 6. النجاح والعودة
    _showSnackBar(
      shouldPrint ? "تم الحفظ والطباعة بنجاح" : "تم حفظ الفاتورة بنجاح",
      Colors.green,
    );
    Navigator.pop(context, true);
  }

  // دالة مساعدة لعرض التنبيهات
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }
}

class InvoiceRow {
  final TextEditingController productController = TextEditingController();
  final TextEditingController quantityController = TextEditingController(
    text: "",
  );
  final TextEditingController priceController = TextEditingController();
  final FocusNode productFocusNode = FocusNode();

  double get total {
    final q = double.tryParse(quantityController.text) ?? 0;
    final p = double.tryParse(priceController.text) ?? 0;
    return q * p;
  }

  void dispose() {
    productController.dispose();
    quantityController.dispose();
    priceController.dispose();
    productFocusNode.dispose();
  }
}
