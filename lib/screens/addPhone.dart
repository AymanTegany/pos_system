import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:pos_system/data/phones_repository.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/home.dart';
import 'package:pos_system/services/LabelPrinter.dart';
import 'package:pos_system/services/printReceipt.dart';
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
                _openTermsDialog(context);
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
              margin: EdgeInsets.all(20),
              color: const Color.fromARGB(251, 245, 245, 245),
              width: 600,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "بيانات الهاتف",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ================= شركة الهاتف =================
                    Row(
                      children: [
                        Expanded(
                          child: DropdownSearch<String>(
                            // البيانات
                            items: (filter, loadProps) => brands,

                            // القيمة المختارة
                            selectedItem: selectedBrand,

                            // إعدادات البحث
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  hintText: "ابحث عن الماركة",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),

                            // تصميم الحقل
                            decoratorProps: DropDownDecoratorProps(
                              decoration: InputDecoration(
                                labelText: 'اختر الماركة',
                                border: OutlineInputBorder(),
                              ),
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
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          onPressed: _addBrandDialog,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    //الموديل
                    Row(
                      children: [
                        Expanded(
                          child: DropdownSearch<String>(
                            // القائمة تفتح فقط إذا تم اختيار براند
                            enabled: selectedBrand != null,

                            // البيانات
                            items: (filter, loadProps) => models,

                            // القيمة المختارة
                            selectedItem: selectedModel,

                            // إعدادات البحث والظهور
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  hintText: "ابحث عن الموديل...",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),

                            // تصميم الحقل
                            decoratorProps: DropDownDecoratorProps(
                              decoration: InputDecoration(
                                labelText: 'اختر الموديل',
                                border: OutlineInputBorder(),
                                // إذا لم يتم اختيار براند، يظهر الحقل بشكل باهت (Disabled)
                                fillColor: selectedBrand == null
                                    ? Colors.grey[200]
                                    : Colors.transparent,
                                filled: true,
                              ),
                            ),

                            onChanged: (v) {
                              setState(() {
                                selectedModel = v;
                              });
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          // الزر لا يعمل إلا إذا تم اختيار براند
                          onPressed: selectedBrand == null
                              ? null
                              : _addModelDialog,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // ================= نوع العطل =================
                    Row(
                      children: [
                        Expanded(
                          child: DropdownSearch<String>(
                            // البيانات
                            items: (filter, loadProps) => problems,

                            // القيمة المختارة
                            selectedItem: selectedProblem,

                            // الإعدادات (تفعيل البحث)
                            popupProps: PopupProps.menu(
                              showSearchBox: true, // هنا يظهر مربع البحث
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  hintText: "ابحث عن العطل...",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              // لجعل القائمة تظهر بشكل جميل ومناسب للعربي
                              menuProps: MenuProps(elevation: 10),
                            ),

                            // تصميم الحقل نفسه
                            decoratorProps: DropDownDecoratorProps(
                              decoration: InputDecoration(
                                labelText: 'اختر العطل',
                                border: OutlineInputBorder(),
                              ),
                            ),

                            onChanged: (v) {
                              setState(() {
                                selectedProblem = v;
                              });
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          onPressed: _addProblemDialog,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      "بيانات العميل",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // حقل البحث مع الإكمال التلقائي
                    RawAutocomplete<String>(
                      textEditingController: person,
                      focusNode: personFocusNode,

                      // فلترة العملاء أثناء الكتابة
                      optionsBuilder: (value) {
                        if (value.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return customers
                            .map((c) => c['name'].toString())
                            .where(
                              (name) => name.toLowerCase().contains(
                                value.text.toLowerCase(),
                              ),
                            );
                      },

                      // شكل حقل الإدخال
                      fieldViewBuilder:
                          (context, controller, focusNode, onSubmit) {
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: const InputDecoration(
                                hintText: "العميل",
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            );
                          },

                      // شكل قائمة النتائج
                      optionsViewBuilder: (context, onSelected, options) {
                        return Material(
                          elevation: 4,
                          child: SizedBox(
                            height: 200,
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

                      // عند اختيار عميل
                      onSelected: (selected) {
                        final customer = customers.firstWhere(
                          (c) => c['name'] == selected,
                          orElse: () => null,
                        );

                        if (customer != null) {
                          selectedCustomer = customer;
                          customerId = customer['id'];

                          person.text = customer['name'];
                          owner.text = customer['name'];
                          ownerPhone.text = customer['phone'].toString();

                          FocusScope.of(context).requestFocus(priceFocus);
                        }

                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      readOnly: selectedCustomer != null,
                      controller: ownerPhone,
                      focusNode: ownerPhoneFocus,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: inputDecoration("رقم الهاتف"),
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(priceFocus);
                      },
                    ),

                    const SizedBox(height: 20),
                    // ================= التواريخ =================
                    const Text(
                      "تاريخ التسليم المتوقع",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 10,
                      children: [
                        _dateChip("غدًا", 1),
                        _dateChip("بعد غد", 2),
                        _dateChip("بعد 3 أيام", 3),
                        _dateChip("بعد أسبوع", 7),
                        ActionChip(
                          label: const Text("غير محدد"),
                          onPressed: () {
                            setState(() => expectedDate = null);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("موعد الاستلام: $nowtime"),
                        Text(
                          "موعد التسليم: ${expectedDate ?? "غير محدد"}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: price,
                      focusNode: priceFocus,
                      keyboardType: TextInputType.number,
                      decoration: inputDecoration("التكلفة"),
                      onChanged: (_) => calculateRemaining(),
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(depositFocus);
                      },
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      controller: deposit,
                      focusNode: depositFocus,
                      keyboardType: TextInputType.number,
                      decoration: inputDecoration("العربون"),
                      onChanged: (_) => calculateRemaining(),
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(notesFocus);
                      },
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            remaining.toStringAsFixed(2),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: remaining == 0 ? Colors.green : Colors.red,
                            ),
                          ),
                          const Text(
                            "المتبقي",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      controller: notes,
                      focusNode: notesFocus,
                      maxLines: 3,
                      decoration: inputDecoration("ملاحظات"),
                    ),

                    const SizedBox(height: 25),

                    // ================= حفظ =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 20,
                            ),
                          ),
                          onPressed: () => _save(true),
                          child: const Text(
                            "حفظ وطباعة",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 15,
                            ),
                          ),
                          onPressed: () => _save(false),
                          child: const Text(
                            "حفظ فقط",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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

    final terms = await Sqldb().getReceiptTerms();

    // 6. الطباعة
    if (print) {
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
        terms: terms ?? "",
      );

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
