import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/CustomerStatement.dart';
import 'package:pos_system/sqldb.dart';

class Customers extends StatefulWidget {
  const Customers({super.key});

  @override
  State<Customers> createState() => _CustomersState();
}

class _CustomersState extends State<Customers> {
  TextEditingController searchController = TextEditingController();
  String searchText = "";

  TextEditingController customer = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController address = TextEditingController();
  List Customers = [];
  bool isLoading = true;
  Future<void> getCustomers() async {
    final response = await Sqldb().read("customers ");
    setState(() {
      Customers = List.from(response);
      isLoading = false;
    });
  }

  double get totalDebt {
    return filteredCustomers.fold(
      0.0,
      (sum, c) => sum + (double.tryParse(c["rest"].toString()) ?? 0),
    );
  }

  List get filteredCustomers {
    if (searchText.isEmpty) return Customers;

    return Customers.where((c) {
      final name = c["name"].toString().toLowerCase();
      final phone = c["phone"].toString().toLowerCase();
      final search = searchText.toLowerCase();

      return name.contains(search) || phone.contains(search);
    }).toList();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCustomers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          showModalBottomSheet(
            context: context,
            builder: (context) => Padding(
              padding: const EdgeInsets.all(10.0),
              child: Container(
                width: 400,
                height: 400,
                child: Column(
                  children: [
                    const Text(
                      "بينات العميل ",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: customer,
                      decoration: InputDecoration(
                        labelText: "اسم العميل",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phone,
                      decoration: InputDecoration(
                        labelText: "رقم الهاتف",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: address,
                      decoration: InputDecoration(
                        labelText: "العنوان (اختياري)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (customer.text.isNotEmpty && phone.text.isNotEmpty) {
                          final response = await Sqldb().insert("customers", {
                            "name": customer.text,
                            "phone": phone.text,
                            "address": address.text,
                          });
                          if (response > 0) {
                            setState(() {
                              customer.clear();
                              phone.clear();
                              address.clear();
                            });
                            Navigator.pop(context);
                            getCustomers();
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text("تم الحفظ بنجاح"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      },
                      child: Text("حفظ العميل"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        icon: Icon(Icons.add),
        backgroundColor: AppColors.accent,
        label: const Text(
          "اضافة عميل",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      appBar: AppBar(backgroundColor: AppColors.accent, title: Text("العملاء")),

      body: isLoading
          ? Center(child: Text("Lodaing ..."))
          : Customers.isEmpty
          ? const Center(child: Text("لا يوجد عملاء"))
          : Center(
              child: Column(
                children: [
                  SizedBox(height: 20),
                  Container(
                    width: 700,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: "بحث بالاسم أو رقم الهاتف",
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchText = value.trim();
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 700,
                      child: ListView.builder(
                        itemCount: filteredCustomers.length,
                        itemBuilder: (context, i) {
                          final customer = filteredCustomers[i];
                          return GestureDetector(
                            onLongPress: () async {
                              bool confirm =
                                  await showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text("حذف عميل"),
                                      content: Text(
                                        "هل أنت متأكد من حذف العميل '${customer['name']}'؟\nسيتم حذف سجلاته وبياناته نهائياً.",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text("إلغاء"),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text(
                                            "حذف",
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ) ??
                                  false;

                              if (confirm) {
                                // الاستدعاء الصحيح بناءً على تعريف الدالة في Sqldb عندك
                                int response = await Sqldb().delete(
                                  "customers",
                                  where: "id = ?",
                                  whereArgs: [customer['id']],
                                );

                                if (response > 0) {
                                  getCustomers(); // تحديث القائمة بعد الحذف
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("تم حذف العميل بنجاح"),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },

                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // 🔹 أيقونة
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.person_pin_outlined,
                                      size: 28,
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // 🔹 بيانات العميل
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "الاسم: ${customer["name"]}",
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          " رقم الهاتف: ${customer["phone"]}",
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        if (customer["address"] != null)
                                          Text(
                                            " العنوان: ${customer["address"]}",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  // 🔹 الأكشن + المديونية
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "المستحق",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${customer["rest"]}",
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(color: Colors.red),
                                      ),
                                      const SizedBox(height: 10),
                                      // داخل Column الأكشن والمديونية في الـ ListView
                                      Row(
                                        children: [
                                          // زر كشف الحساب الجديد
                                          SizedBox(
                                            height: 36,
                                            child: OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                side: const BorderSide(
                                                  color: Colors.blue,
                                                ),
                                                foregroundColor: Colors.blue,
                                              ),
                                              onPressed: () {
                                                // الانتقال لشاشة كشف الحساب
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CustomerStatement(
                                                          customer: customer,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: const Text("كشف حساب"),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 8,
                                          ), // مسافة بين الزرين
                                          // زر التعديل القديم الخاص بك
                                          SizedBox(
                                            height: 36,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                editDebt(context, customer);
                                              },
                                              child: const Text("تعديل"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Container(
                    width: 700,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "إجمالي ديون العملاء",
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          totalDebt.toStringAsFixed(2),
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge!.copyWith(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
    );
  }

  void editDebt(BuildContext context, Map customer) {
    final TextEditingController amount = TextEditingController();
    final TextEditingController notesController =
        TextEditingController(); // لإضافة ملاحظة اختيارية
    bool isAdd = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          // استخدام StatefulBuilder لتحديث الـ ChoiceChip داخل الـ BottomSheet
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "تعديل الدين - ${customer['name']}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "المبلغ",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // إضافة حقل ملاحظات اختياري ليوضع في كشف الحساب
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: "بيان العملية (اختياري)",
                      hintText: "مثلاً: دفعة تحت الحساب",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text("➕ إضافة"),
                        selected: isAdd,
                        onSelected: (val) {
                          setModalState(() => isAdd = true);
                        },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text("➖ خصم"),
                        selected: !isAdd,
                        onSelected: (val) {
                          setModalState(() => isAdd = false);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size(double.infinity, 45),
                    ),
                    onPressed: () async {
                      final val = double.tryParse(amount.text) ?? 0;
                      if (val <= 0) return;

                      // تجهيز البيانات للدالة الذكية
                      double finalAmount = isAdd ? val : -val;
                      String action = isAdd ? "إضافة مديونية" : "سداد نقدي";
                      String note = notesController.text.isEmpty
                          ? (isAdd
                                ? "تعديل رصيد بالزيادة"
                                : "تعديل رصيد بالخصم")
                          : notesController.text;

                      // استخدام الدالة التي تحدث العميل وتضيف سجل في نفس الوقت
                      await Sqldb().addTransaction(
                        customerId: customer['id'],
                        actionType: action,
                        amount: finalAmount,
                        notes: note,
                      );

                      Navigator.pop(context);
                      setState(() {
                        getCustomers(); // تحديث القائمة الرئيسية
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("تم تسجيل الحركة وتحديث الحساب"),
                        ),
                      );
                    },
                    child: const Text("حفظ"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
