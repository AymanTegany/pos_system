import 'package:flutter/material.dart';
import 'package:pos_system/sqldb.dart';

class CustomerStatement extends StatelessWidget {
  final Map customer;
  const CustomerStatement({super.key, required this.customer});

  // دالة لتنظيف التاريخ وعرضه بدون الوقت الطويل
  String formatDate(String dateStr) {
    if (dateStr.contains(' ')) {
      return dateStr.split(
        ' ',
      )[0]; // يأخذ الجزء الخاص بالتاريخ فقط (YYYY-MM-DD)
    }
    return dateStr;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // لون خلفية هادئ
      appBar: AppBar(
        title: Text("كشف حساب: ${customer['name']}"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl, // لضمان التنسيق العربي الصحيح
        child: Column(
          children: [
            // --- لوحة ملخص الرصيد العلوي ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.blueGrey[900],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "إجمالي المديونية الحالية",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${customer['rest']} ج.م",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // --- قائمة الحركات ---
            Expanded(
              child: FutureBuilder(
                future: Sqldb().db.then(
                  (db) => db.query(
                    "customer_logs",
                    where: "customer_id = ?",
                    whereArgs: [customer['id']],
                    orderBy: "id DESC",
                  ),
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  List<Map> logs = snapshot.data as List<Map>? ?? [];

                  if (logs.isEmpty) {
                    return const Center(
                      child: Text(
                        "لا توجد حركات مسجلة لهذا العميل",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: logs.length,
                    itemBuilder: (context, i) {
                      final log = logs[i];
                      final double amount =
                          double.tryParse(log['amount'].toString()) ?? 0;

                      // إذا كان المبلغ موجب (+) فهو دين على العميل (أحمر)
                      // إذا كان المبلغ سالب (-) فهو سداد من العميل (أخضر)
                      bool isDebt = amount > 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                // شريط جانبي ملون لتمييز نوع العملية
                                Container(
                                  width: 6,
                                  color: isDebt
                                      ? Colors.red[400]
                                      : Colors.green[400],
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              log['action_type'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 17,
                                              ),
                                            ),
                                            Text(
                                              "${isDebt ? '+' : ''}$amount ج.م",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 19,
                                                color: isDebt
                                                    ? Colors.red[700]
                                                    : Colors.green[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        if (log['notes'] != null &&
                                            log['notes'] != "")
                                          Text(
                                            log['notes'],
                                            style: TextStyle(
                                              color: Colors.grey[700],
                                              fontSize: 14,
                                            ),
                                          ),
                                        const Divider(height: 20),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.calendar_month_outlined,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  formatDate(
                                                    log['date'].toString(),
                                                  ),
                                                  style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.blueGrey[50],
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                "الرصيد بعد: ${log['after_rest']}",
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blueGrey,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
