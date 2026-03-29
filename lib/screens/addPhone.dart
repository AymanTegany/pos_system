import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:pos_system/data/phones_repository.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/print/printReceipt.dart';
import 'package:pos_system/print/receipt_settings_page.dart';
import 'package:pos_system/print/settings_manager.dart';
import 'package:pos_system/screens/home.dart';
import 'package:pos_system/services/LabelPrinter.dart';

import 'package:pos_system/sqldb.dart';

class Addphone extends StatefulWidget {
  const Addphone({super.key});

  @override
  State<Addphone> createState() => _AddphoneState();
}

class _AddphoneState extends State<Addphone> {
  final PhonesRepository phonesRepo = PhonesRepository();

  int? customerId;

  Map? selectedCustomer;
  TextEditingController person = TextEditingController();

  // ReadData persons from database
  List customers = [];
  Future<void> readCustomers() async {
    final response = await Sqldb().read("customers");
    setState(() {
      customers = List.from(response);
    });
  }

  // ================= الحالة =================
  String? selectedBrand;
  String? selectedModel;
  String? selectedProblem;
  String? expectedDate;

  final String nowtime =
      "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}";

  // ================= Controllers =================
  final owner = TextEditingController();
  final ownerPhone = TextEditingController();
  final price = TextEditingController();
  final deposit = TextEditingController();
  final notes = TextEditingController();

  double remaining = 0;
  List<String> brands = [];

  List<String> models = [];
  List<String> problems = [];

  // ================= Focus Nodes =================
  final brandFocus = FocusNode();
  final modelFocus = FocusNode();
  final problemFocus = FocusNode();
  final ownerFocus = FocusNode();
  final ownerPhoneFocus = FocusNode();
  final priceFocus = FocusNode();
  final depositFocus = FocusNode();
  final notesFocus = FocusNode();
  final FocusNode personFocusNode = FocusNode();

  @override
  void dispose() {
    owner.dispose();
    ownerPhone.dispose();
    price.dispose();
    deposit.dispose();
    notes.dispose();

    ownerFocus.dispose();
    ownerPhoneFocus.dispose();
    priceFocus.dispose();
    depositFocus.dispose();
    notesFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    readCustomers();

    phonesRepo.load().then((_) {
      setState(() {
        brands = phonesRepo.brands;
        problems = phonesRepo.problems;
      });
    });
  }

  // ================= حساب المتبقي =================
  void calculateRemaining() {
    final p = double.tryParse(price.text) ?? 0;
    final d = double.tryParse(deposit.text) ?? 0;

    setState(() {
      remaining = p - d;
      if (remaining < 0) remaining = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReceiptSettingsPage(),
                  ),
                );
              },
            ),
          ],
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => Home()),
                (route) => false,
              );
            },
          ),
          backgroundColor: AppColors.accent,
          title: const Text("استلام هاتف صيانة"),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(251, 245, 245, 245),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              width: 1000, // عرض أكبر ليناسب الشاشات العريضة
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ================= العمود الأيمن: بيانات الهاتف والعطل =================
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionTitle("بيانات الهاتف الصيانة"),
                            const SizedBox(height: 15),

                            // الماركة
                            _buildRowWithAdd(
                              child: DropdownSearch<String>(
                                items: (filter, loadProps) => brands,
                                selectedItem: selectedBrand,
                                popupProps: const PopupProps.menu(
                                  showSearchBox: true,
                                ),
                                decoratorProps: _dropdownDecoration(
                                  'اختر الماركة',
                                ),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      selectedBrand = v;
                                      models = phonesRepo.modelsFor(v);
                                      selectedModel = null;
                                    });
                                  }
                                },
                              ),
                              onAdd: _addBrandDialog,
                            ),
                            const SizedBox(height: 15),

                            // الموديل
                            _buildRowWithAdd(
                              child: DropdownSearch<String>(
                                enabled: selectedBrand != null,
                                items: (filter, loadProps) => models,
                                selectedItem: selectedModel,
                                popupProps: const PopupProps.menu(
                                  showSearchBox: true,
                                ),
                                decoratorProps: _dropdownDecoration(
                                  'اختر الموديل',
                                ),
                                onChanged: (v) =>
                                    setState(() => selectedModel = v),
                              ),
                              onAdd: selectedBrand == null
                                  ? null
                                  : _addModelDialog,
                            ),
                            const SizedBox(height: 15),

                            // العطل
                            _buildRowWithAdd(
                              child: DropdownSearch<String>(
                                items: (filter, loadProps) => problems,
                                selectedItem: selectedProblem,
                                popupProps: const PopupProps.menu(
                                  showSearchBox: true,
                                ),
                                decoratorProps: _dropdownDecoration(
                                  'نوع العطل',
                                ),
                                onChanged: (v) =>
                                    setState(() => selectedProblem = v),
                              ),
                              onAdd: _addProblemDialog,
                            ),
                            const SizedBox(height: 20),

                            _sectionTitle("ملاحظات إضافية"),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: notes,
                              focusNode: notesFocus,
                              maxLines: 4,
                              decoration: inputDecoration(
                                "اكتب حالة الجهاز أو ملاحظات الفحص...",
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 40), // مسافة فاصلة بين العمودين
                      // ================= العمود الأيسر: العميل والماليات =================
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionTitle("بيانات العميل والدفع"),
                            const SizedBox(height: 15),

                            // اختيار العميل
                            _buildRowWithAdd(
                              child: DropdownSearch<String>(
                                items: (filter, loadProps) => customers
                                    .map((c) => c['name'].toString())
                                    .toList(),
                                selectedItem: selectedCustomer?['name'],
                                popupProps: const PopupProps.menu(
                                  showSearchBox: true,
                                ),
                                decoratorProps: _dropdownDecoration(
                                  'اختر العميل المسجل',
                                ),
                                onChanged: (selected) {
                                  final result = customers
                                      .where((c) => c['name'] == selected)
                                      .toList();
                                  if (result.isNotEmpty) {
                                    final customer = result.first;
                                    setState(() {
                                      selectedCustomer = customer;
                                      customerId = customer['id'];
                                      person.text = customer['name'];
                                      ownerPhone.text = customer['phone']
                                          .toString();
                                    });
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(priceFocus);
                                  }
                                },
                              ),
                              onAdd: _addCustomerDialog,
                            ),
                            const SizedBox(height: 15),

                            TextFormField(
                              readOnly: selectedCustomer != null,
                              controller: ownerPhone,
                              focusNode: ownerPhoneFocus,
                              keyboardType: TextInputType.phone,
                              decoration: inputDecoration("رقم هاتف العميل"),
                            ),
                            const SizedBox(height: 25),

                            // مبالغ الصيانة
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: price,
                                    focusNode: priceFocus,
                                    keyboardType: TextInputType.number,
                                    decoration: inputDecoration(
                                      "إجمالي التكلفة",
                                    ),
                                    onChanged: (_) => calculateRemaining(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: deposit,
                                    focusNode: depositFocus,
                                    keyboardType: TextInputType.number,
                                    decoration: inputDecoration(
                                      "العربون المدفوع",
                                    ),
                                    onChanged: (_) => calculateRemaining(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            // عرض المتبقي بشكل بارز
                            _buildRemainingCard(),

                            const SizedBox(height: 20),
                            _sectionTitle("موعد التسليم المتوقع"),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                _dateChip("غدًا", 1),
                                _dateChip("بعد غد", 2),
                                _dateChip("3 أيام", 3),
                                _dateChip("أسبوع", 7),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                "التسليم: ${expectedDate ?? "غير محدد"}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 10),

                  // ================= أزرار التحكم في الأسفل =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildActionButton(
                        label: "حفظ وطباعة الفاتورة",
                        icon: Icons.print,
                        color: AppColors.accent,
                        onPressed: () => _save(true),
                      ),
                      const SizedBox(width: 20),
                      _buildActionButton(
                        label: "حفظ البيانات فقط",
                        icon: Icons.save,
                        color: Colors.blueGrey,
                        onPressed: () => _save(false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= حفظ =================
  Future<void> _save(bool print) async {
    // 1. استخراج القيم وتنظيفها
    final customerName = person.text.trim();
    final phone = ownerPhone.text.trim();

    // 2. التحقق من البيانات (Validation)
    if (customerName.isEmpty ||
        phone.isEmpty ||
        selectedBrand == null ||
        selectedModel == null ||
        selectedProblem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "يرجى إكمال جميع البيانات: العميل، الماركة، الموديل، والعطل",
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 3. إنشاء العميل في قاعدة البيانات إذا كان جديداً أو الحصول على ID العميل الحالي
    if (selectedCustomer == null) {
      customerId = await Sqldb().insert("customers", {
        "name": customerName,
        "phone": phone,
        "rest": 0.0,
      });
    } else {
      // إذا كان العميل مختاراً مسبقاً، تأكد أن customerId هو ID العميل المختار
      customerId = selectedCustomer!['id'];
    }

    // 4. حفظ فاتورة الصيانة في جدول fix_phone
    int orderId = await Sqldb().insert("fix_phone", {
      "customer_id": customerId,
      "status": "قيد الصيانة",
      "selectedBrand": selectedBrand,
      "selectedModel": selectedModel,
      "selectedProblem": selectedProblem,
      "owner": customerName,
      "ownerPhone": phone,
      "receiveDate": nowtime,
      "expectedDate": expectedDate,
      "price": double.tryParse(price.text) ?? 0,
      "deposit": double.tryParse(deposit.text) ?? 0,
      "remaining": remaining,
      "notes": notes.text,
    });

    // 5. تسجيل الحركات في كشف الحساب وتحديث مديونية العميل (تلقائياً)
    if (customerId != null) {
      final totalAmount = double.tryParse(price.text) ?? 0;
      final depositAmount = double.tryParse(deposit.text) ?? 0;

      // أ- تسجيل إجمالي التكلفة كمديونية (قيمة موجبة)
      if (totalAmount > 0) {
        await Sqldb().addTransaction(
          customerId: customerId!,
          actionType: "صيانة جهاز",
          amount: totalAmount,
          notes: "تكلفة صيانة $selectedBrand $selectedModel (فاتورة R$orderId)",
        );
      }

      // ب- تسجيل العربون كدفعة مسددة (قيمة سالبة)
      if (depositAmount > 0) {
        await Sqldb().addTransaction(
          customerId: customerId!,
          actionType: "سداد عربون",
          amount: -depositAmount,
          notes: "عربون مقدم لجهاز $selectedModel (فاتورة R$orderId)",
        );
      }
    }

    // 6. Preview بدل الطباعة
    if (print) {
      // استخدام كلاس الطباعة المباشر الموجود في printReceipt.dart
      await ReceiptPrinter.printMaintenanceReceipt(
        orderId: orderId,
        selectedBrand: selectedBrand!,
        selectedModel: selectedModel!,
        selectedProblem: selectedProblem!,
        owner: customerName,
        ownerPhone: phone,
        nowtime: nowtime,
        expectedDate: expectedDate ?? "غير محدد",
        price: double.tryParse(price.text) ?? 0,
        deposit: double.tryParse(deposit.text) ?? 0,
        remaining: remaining,
        notes: notes.text.isEmpty ? "-" : notes.text,
        terms: SettingsManager.terms,
      );

      // طباعة الليبل زي ما هي
      await LabelPrinter.printSmallBarcodeAsImage(
        orderId: orderId,
        owner: customerName,
        ownerPhone: phone,
        problem: selectedProblem!,
      );
    }

    // 7. إعادة ضبط الشاشة (Reset)
    setState(() {
      selectedCustomer = null;
      customerId = null;
      selectedBrand = null;
      selectedModel = null;
      selectedProblem = null;
      person.clear();
      ownerPhone.clear();
      price.clear();
      deposit.clear();
      notes.clear();
      remaining = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم حفظ الاستلام وتحديث كشف الحساب"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ================= Chips =================
  ActionChip _dateChip(String title, int days) {
    return ActionChip(
      label: Text(title),
      onPressed: () {
        final d = DateTime.now().add(Duration(days: days));
        setState(() {
          expectedDate =
              "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
        });
      },
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.accent, width: 2),
      ),
    );
  }

  void _addBrandDialog() {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة ماركة'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: 'اسم الماركة'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            child: const Text('إضافة'),
            onPressed: () async {
              final v = c.text.trim();
              if (v.isEmpty || phonesRepo.brands.contains(v)) return;

              await phonesRepo.addBrand(v);
              setState(() {
                brands = phonesRepo.brands;
                selectedBrand = v;
                models = [];
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _addCustomerDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة عميل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'اسم العميل',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'رقم الهاتف',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            child: const Text('إضافة'),
            onPressed: () async {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();

              if (name.isEmpty || phone.isEmpty) return;

              // حفظ في قاعدة البيانات
              int id = await Sqldb().insert("customers", {
                "name": name,
                "phone": phone,
                "rest": 0.0,
              });

              // تحديث القائمة + اختيار العميل الجديد مباشرة
              setState(() {
                final newCustomer = {"id": id, "name": name, "phone": phone};

                customers.add(newCustomer);
                selectedCustomer = newCustomer;
                customerId = id;

                person.text = name;
                owner.text = name;
                ownerPhone.text = phone;
              });

              Navigator.pop(context);

              FocusScope.of(context).requestFocus(priceFocus);
            },
          ),
        ],
      ),
    );
  }

  void _addModelDialog() {
    final c = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('إضافة موديل لـ $selectedBrand'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: 'اسم الموديل'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            child: const Text('إضافة'),
            onPressed: () async {
              final v = c.text.trim();
              if (v.isEmpty) return;

              await phonesRepo.addModel(selectedBrand!, v);

              setState(() {
                models = phonesRepo.modelsFor(selectedBrand!);
                selectedModel = v;
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _addProblemDialog() {
    final c = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة عطل'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: 'اسم العطل'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            child: const Text('إضافة'),
            onPressed: () async {
              final v = c.text.trim();
              if (v.isEmpty) return;

              await phonesRepo.addProblem(v);

              setState(() {
                problems = phonesRepo.problems;
                selectedProblem = v;
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.accent,
      ),
    );
  }

  Widget _buildRowWithAdd({required Widget child, VoidCallback? onAdd}) {
    return Row(
      children: [
        Expanded(child: child),
        IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.green, size: 30),
          onPressed: onAdd,
        ),
      ],
    );
  }

  DropDownDecoratorProps _dropdownDecoration(String label) {
    return DropDownDecoratorProps(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildRemainingCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: remaining == 0
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: remaining == 0 ? Colors.green : Colors.red),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "المبلغ المتبقي تحصيله:",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            "${remaining.toStringAsFixed(2)} ج.م",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: remaining == 0 ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 24),
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
    );
  }

  void _openTermsDialog(BuildContext context) async {
    final controller = TextEditingController();
    final db = Sqldb();

    controller.text =
        await db.getReceiptTerms() ??
        '• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n'
            '• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("تعديل الشروط والأحكام"),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: controller,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "اكتب الشروط هنا",
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
            ElevatedButton(
              child: const Text("حفظ"),
              onPressed: () async {
                await db.updateReceiptTerms(
                  controller.text.trim().isEmpty
                      ? '• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n'
                            '• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم'
                      : controller.text.trim(),
                );
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }
}
