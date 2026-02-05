import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/home.dart';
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

  Future<void> deleteRepairItem(int id) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("تأكيد الحذف"),
            content: const Text("هل أنت متأكد من حذف هذا الجهاز نهائياً؟"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("إلغاء"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("حذف", style: TextStyle(color: Colors.red)),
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
                    // ===== البحث =====
                    Container(
                      width: 400,
                      child: Container(
                        width: 400,
                        child: Column(
                          children: [
                            TextField(
                              decoration: InputDecoration(
                                hintText:
                                    "بحث في الاعطال برقم الفاتوره او الهاتف او الاسم",
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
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
                                SizedBox(width: 8),
                                _filterButton("قيد الصيانة"),
                                SizedBox(width: 8),
                                _filterButton("تم التسليم"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ===== الجريد =====
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.5,
                            ),
                        itemCount: filteredMalfunctions.length,
                        itemBuilder: (context, index) {
                          return buildRepairItem(filteredMalfunctions[index]);
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ======================================================
  // ================== Repair Item Card ==================
  // ======================================================

  Widget buildRepairItem(Map item) {
    Widget infoText(String icon, String title, dynamic value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          "$icon  $title: $value",
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return InkWell(
      onLongPress: () {
        deleteRepairItem(item['id']);
      },
      child: Card(
        color: Colors.grey.shade300,
        elevation: 7,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${item['status']}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: item['status'] == "تم التسليم"
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),

                    Text(
                      "Code: R${item['id']}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),
                Center(
                  child: Text(
                    "${item['selectedBrand']} - ${item['selectedModel']}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                infoText("", "العطل", item['selectedProblem']),
                infoText("", "العميل", item['owner']),
                infoText("📞", "الهاتف", item['ownerPhone']),
                infoText("  ", "الاستلام", item['receiveDate']),
                infoText("⏳", "التسليم", item['expectedDate']),
                infoText("  ", "التكلفة", item['price']),
                infoText("  ", "العربون", item['deposit']),
                infoText("💰", "المتبقي", item['remaining']),

                if (item['notes'] != null &&
                    item['notes'].toString().isNotEmpty)
                  infoText("📝", "ملاحظات", item['notes']),
                SizedBox(height: 15),
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: item['status'] == "تم التسليم"
                          ? Colors.green
                          : const Color.fromARGB(136, 255, 153, 0),
                    ),
                    onPressed: () async {
                      if (item['status'] != "تم التسليم") {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("تأكيد العملية"),
                            content: Text(
                              "هل تريد تسليم الجهاز وتحصيل مبلغ ${item['remaining']} ج.م؟",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("إلغاء"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  "تأكيد وتسليم",
                                  style: TextStyle(color: Colors.blue),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          // 1. إذا كان هناك مبلق متبقي، نسجله في كشف الحساب ونخصمه من مديونية العميل
                          if (double.parse(item['remaining'].toString()) > 0 &&
                              item['customer_id'] != null) {
                            await Sqldb().addTransaction(
                              customerId: item['customer_id'],
                              actionType: "تسليم جهاز صيانة",
                              // نرسل القيمة بالسالب لأنها "سداد" (نقص من المديونية)
                              amount:
                                  -(double.tryParse(
                                        item['remaining'].toString(),
                                      ) ??
                                      0),
                              notes:
                                  "تسليم ${item['selectedBrand']} ${item['selectedModel']} - فاتورة R${item['id']}",
                            );
                          }

                          // 2. تحديث حالة الفاتورة نفسها في جدول الصيانة
                          await Sqldb().update(
                            "fix_phone",
                            {
                              "status": "تم التسليم",
                              "expectedDate": nowtime,
                              "remaining": 0,
                            },
                            where: "id = ?",
                            whereArgs: [item['id']],
                          );

                          // 3. تحديث الواجهة
                          await readData();

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "تم التسليم وتحديث حساب العميل بنجاح",
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
                    child: item['status'] == "تم التسليم"
                        ? Text(
                            "تم التسليم يوم ${item['expectedDate']} ",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "تسليم الان",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
