import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:pos_system/data/phones_repository.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/print/printReceipt.dart';
import 'package:pos_system/print/settings_manager.dart';

import 'package:pos_system/sqldb.dart';

class FixPage extends StatefulWidget {
  const FixPage({super.key});

  @override
  State<FixPage> createState() => _FixPageState();
}

class _FixPageState extends State<FixPage> {
  String currentFilter = "الكل";
  String searchText = "";

  final String nowtime =
      "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}";
  List<Map> malfunctions = [];
  bool isLoading = true;

  Future<void> readData() async {
    final response = await Sqldb().read("fix_phone");

    if (!mounted) return;

    setState(() {
      malfunctions = List<Map>.from(response);
      isLoading = false;
    });
  }

  List<Map> get filteredMalfunctions {
    List<Map> list = malfunctions;

    // فلترة بالحالة
    if (currentFilter != "الكل") {
      list = list.where((item) => item['status'] == currentFilter).toList();
    }

    // فلترة بالبحث (اسم أو رقم)
    if (searchText.isNotEmpty) {
      list = list.where((item) {
        final owner = item['owner'].toString().toLowerCase();
        final phone = item['ownerPhone'].toString().toLowerCase();
        final invoiceId = item['id']?.toString().toLowerCase() ?? '';
        final invoiceWithR = "r$invoiceId";

        final search = searchText.toLowerCase();

        return owner.contains(search) ||
            phone.contains(search) ||
            invoiceWithR.contains(search);
      }).toList();
    }

    return list;
  }

  // إحصائيات احترافية
  double get totalRemainingMoney {
    return filteredMalfunctions.fold(
      0,
      (sum, item) => sum + (double.tryParse(item['remaining'].toString()) ?? 0),
    );
  }

  int get pendingDevicesCount {
    return malfunctions.where((item) => item['status'] != "تم التسليم").length;
  }

  Future<void> _reprint(BuildContext context, Map item) async {
    await ReceiptPrinter.printMaintenanceReceipt(
      orderId: item['id'],
      selectedBrand: item['selectedBrand'],
      selectedModel: item['selectedModel'],
      selectedProblem: item['selectedProblem'],
      owner: item['owner'],
      ownerPhone: item['ownerPhone'],
      nowtime: item['receiveDate'],
      expectedDate: item['expectedDate'] ?? "غير محدد",
      price: double.tryParse(item['price'].toString()) ?? 0,
      deposit: double.tryParse(item['deposit'].toString()) ?? 0,
      remaining: double.tryParse(item['remaining'].toString()) ?? 0,
      notes: item['notes'] ?? "-",
      terms: SettingsManager.terms,
    );
  }

  Future<void> deleteRepairItem(int id) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Icon(
              Icons.warning_amber_rounded,
              size: 50,
              color: Colors.red,
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "تأكيد الحذف",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                SizedBox(height: 10),
                Text(
                  "هل أنت متأكد من حذف هذا الجهاز نهائياً؟",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("إلغاء"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "حذف الجهاز",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      await Sqldb().delete("fix_phone", where: "id = ?", whereArgs: [id]);

      readData();
    }
  }

  @override
  void initState() {
    super.initState();
    readData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : malfunctions.isEmpty
              ? const Center(child: Text("لا توجد أعطال مسجلة"))
              : Column(
                  children: [
                    // ===== Search & Filter Section =====
                    SizedBox(
                      width: 400,
                      child: Column(
                        children: [
                          TextField(
                            decoration: InputDecoration(
                              hintText:
                                  "بحث في الاعطال برقم الفاتوره او الهاتف او الاسم",
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                searchText = value.trim();
                              });
                            },
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _filterButton("الكل"),
                              const SizedBox(width: 8),
                              _filterButton("قيد الصيانة"),
                              const SizedBox(width: 8),
                              _filterButton("تم التسليم"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ===== الجدول =====
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Table(
                            border: TableBorder.all(
                              color: Colors.grey.shade300,
                            ),
                            // تم تقليص العروض لجعلها متناسبة مع الشاشة (Responsive)
                            columnWidths: const {
                              0: FixedColumnWidth(70), // كود
                              1: FixedColumnWidth(160), // العميل
                              2: FixedColumnWidth(120), // الهاتف
                              3: FixedColumnWidth(200), // الجهاز
                              4: FixedColumnWidth(180), // العطل
                              5: FixedColumnWidth(110), // استلام
                              6: FixedColumnWidth(110), // تسليم
                              7: FixedColumnWidth(80), // تكلفة
                              8: FixedColumnWidth(80), // متبقي
                              9: FixedColumnWidth(
                                260,
                              ), // زيادة العرض لاستيعاب الأزرار الأربعة
                            },
                            defaultVerticalAlignment:
                                TableCellVerticalAlignment.middle,
                            children: [
                              // --- الهيدر ---
                              TableRow(
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                ),
                                children: [
                                  _headerCell("كود"),
                                  _headerCell("العميل"),
                                  _headerCell("الهاتف"),
                                  _headerCell("الجهاز"),
                                  _headerCell("العطل"),
                                  _headerCell("الاستلام"),
                                  _headerCell("التسليم"),
                                  _headerCell("التكلفة"),
                                  _headerCell("المتبقي"),
                                  _headerCell("الإجراء"),
                                ],
                              ),
                              // --- البيانات ---
                              ...filteredMalfunctions.asMap().entries.map((
                                entry,
                              ) {
                                return _buildTableRow(entry.value, entry.key);
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ===== شريط الإحصائيات الصغير تحت =====
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _smallStatItem(
                            "أجهزة قيد الصيانة:",
                            "$pendingDevicesCount",
                            Colors.orange,
                          ),
                          _smallStatItem(
                            "إجمالي المبالغ المتبقية:",
                            "${totalRemainingMoney.toStringAsFixed(2)} ج.م",
                            Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _smallStatItem(String label, String value, Color color) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _headerCell(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15, // تقليل حجم الخط قليلاً ليتناسب مع الحجم الجديد
          color: Colors.white, // النص أبيض ليظهر بوضوح فوق لون الهيدر
        ),
      ),
    );
  }

  TableRow _buildTableRow(Map item, int index) {
    final bool isDelivered = item['status'] == "تم التسليم";
    // تلوين الصفوف بشكل تبادلي (Zebra Stripes) لجعل الجدول مكتملاً بصرياً
    final Color rowColor = isDelivered
        ? Colors.green.withOpacity(0.05)
        : (index % 2 == 0
              ? Colors.white
              : Colors.grey.shade100.withOpacity(0.3));

    return TableRow(
      decoration: BoxDecoration(color: rowColor),
      children: [
        _dataCell("R${item['id']}"),
        _dataCell("${item['owner']}"),
        _dataCell("${item['ownerPhone']}"),
        _dataCell("${item['selectedBrand']} ${item['selectedModel']}"),
        _dataCell("${item['selectedProblem']}"),
        _dataCell("${item['receiveDate']}"),
        _dataCell("${item['expectedDate']}"),
        _dataCell("${item['price'] ?? 0}"),
        _dataCell(
          "${item['remaining']}",
          color: (double.tryParse(item['remaining'].toString()) ?? 0) > 0
              ? Colors.red
              : Colors.green,
        ),
        // خلية الإجراء (الزر)
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min, // لضمان عدم تمدد الصف بشكل يسبب خطأ
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.print, color: Colors.grey, size: 22),
                onPressed: () => _reprint(context, item),
                tooltip: "إعادة طباعة",
              ),
              IconButton(
                icon: Icon(
                  Icons.edit,
                  color: isDelivered ? Colors.grey : Colors.blue,
                  size: 22,
                ),
                onPressed: isDelivered ? null : () => _showEditDialog(item),
                tooltip: "تعديل البيانات",
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 22),
                onPressed: () => deleteRepairItem(item['id']),
                tooltip: "حذف الجهاز",
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDelivered ? Colors.green : Colors.orange,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: isDelivered ? null : () => _deliverItem(item),
                child: Text(
                  isDelivered ? "تم التسليم" : "تسليم الآن",
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dataCell(String text, {Color? color, VoidCallback? onLongPress}) {
    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: text == "تم التسليم" || text == "قيد الصيانة"
              ? TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: text == "تم التسليم" ? Colors.green : Colors.orange,
                )
              : TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color ?? Colors.black87,
                ),
        ),
      ),
    );
  }

  // دالة التسليم المنفصلة
  Future<void> _deliverItem(Map item) async {
    final double remainingVal =
        double.tryParse(item['remaining']?.toString() ?? '0') ?? 0;

    final String? deliveryType = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Icon(
          Icons.delivery_dining_outlined,
          size: 50,
          color: AppColors.accent,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "تأكيد عملية التسليم",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 15),
            Text(
              "الجهاز: ${item['selectedBrand']} ${item['selectedModel']}",
              textAlign: TextAlign.center,
            ),
            Text(
              "المبلغ المستحق: $remainingVal ج.م",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              "اختر نوع التسليم المطلوب:",
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 45),
                ),
                onPressed: () => Navigator.pop(context, "with_collection"),
                child: const Text(
                  "تسليم مع التحصيل (نقدي)",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 45),
                ),
                onPressed: () => Navigator.pop(context, "without_collection"),
                child: const Text(
                  "تسليم بدون تحصيل (آجل)",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
        ],
      ),
    );

    if (deliveryType != null) {
      // إذا تم اختيار "مع التحصيل"، نسجل حركة سداد في حساب العميل
      if (deliveryType == "with_collection" &&
          remainingVal > 0 &&
          item['customer_id'] != null) {
        await Sqldb().addTransaction(
          customerId: item['customer_id'],
          actionType: "سداد صيانة (نقدي)",
          amount: -remainingVal,
          notes:
              "تحصيل متبقي صيانة ${item['selectedBrand']} ${item['selectedModel']} - فاتورة R${item['id']}",
        );
      }

      await Sqldb().update(
        "fix_phone",
        {"status": "تم التسليم", "expectedDate": nowtime, "remaining": 0.0},
        where: "id = ?",
        whereArgs: [item['id']],
      );

      await readData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تم التسليم وتحديث حساب العميل بنجاح")),
        );
      }
    }
  }

  // نافذة التعديل
  void _showEditDialog(Map item) async {
    final PhonesRepository phonesRepo = PhonesRepository();
    await phonesRepo.load();

    final nameController = TextEditingController(text: item['owner']);
    final phoneController = TextEditingController(text: item['ownerPhone']);
    final priceController = TextEditingController(
      text: item['price'].toString(),
    );
    final depositController = TextEditingController(
      text: item['deposit'].toString(),
    );
    final notesController = TextEditingController(text: item['notes'] ?? "");

    String? editBrand = item['selectedBrand'];
    String? editModel = item['selectedModel'];
    String? editProblem = item['selectedProblem'];
    List<String> currentModels = phonesRepo.modelsFor(editBrand ?? "");

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text(
                "تعديل بيانات الصيانة",
                textAlign: TextAlign.center,
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "اسم العميل",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: "رقم الهاتف",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownSearch<String>(
                        items: (f, p) => phonesRepo.brands,
                        selectedItem: editBrand,
                        decoratorProps: const DropDownDecoratorProps(
                          decoration: InputDecoration(
                            labelText: "الماركة",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        onChanged: (v) {
                          setModalState(() {
                            editBrand = v;
                            editModel = null;
                            currentModels = phonesRepo.modelsFor(v ?? "");
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownSearch<String>(
                        items: (f, p) => currentModels,
                        selectedItem: editModel,
                        enabled: editBrand != null,
                        decoratorProps: const DropDownDecoratorProps(
                          decoration: InputDecoration(
                            labelText: "الموديل",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        onChanged: (v) => setModalState(() => editModel = v),
                      ),
                      const SizedBox(height: 10),
                      DropdownSearch<String>(
                        items: (f, p) => phonesRepo.problems,
                        selectedItem: editProblem,
                        decoratorProps: const DropDownDecoratorProps(
                          decoration: InputDecoration(
                            labelText: "العطل",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        onChanged: (v) => setModalState(() => editProblem = v),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "التكلفة الكلية",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: depositController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "العربون",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "ملاحظات",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("إلغاء"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                  ),
                  onPressed: () async {
                    final double newPrice =
                        double.tryParse(priceController.text) ?? 0;
                    final double newDeposit =
                        double.tryParse(depositController.text) ?? 0;
                    final double newRemaining = newPrice - newDeposit;

                    // تحديث قاعدة البيانات
                    await Sqldb().update(
                      "fix_phone",
                      {
                        "owner": nameController.text,
                        "ownerPhone": phoneController.text,
                        "selectedBrand": editBrand,
                        "selectedModel": editModel,
                        "selectedProblem": editProblem,
                        "price": newPrice,
                        "deposit": newDeposit,
                        "remaining": newRemaining,
                        "notes": notesController.text,
                      },
                      where: "id = ?",
                      whereArgs: [item['id']],
                    );

                    // إذا كان هناك حساب مرتب بالعميل، يفضل تحديثه يدوياً أو تنبيه المستخدم
                    // هنا سنكتفي بتحديث بيانات الفاتورة فقط لضمان البساطة

                    Navigator.pop(context);
                    readData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تم تحديث البيانات بنجاح")),
                    );
                  },
                  child: const Text(
                    "حفظ التعديلات",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _filterButton(String title) {
    final isActive = currentFilter == title;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? AppColors.accent : Colors.grey.shade300,
      ),
      onPressed: () {
        setState(() {
          currentFilter = title;
        });
      },
      child: Text(
        title,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
