import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/Customers.dart';
import 'package:pos_system/screens/addPhone.dart';
import 'package:pos_system/screens/invoice_pages/allinvoice.dart';
import 'package:pos_system/screens/product.dart';
import 'package:pos_system/screens/spare_parts_shortage%20.dart';
import 'package:pos_system/sqldb.dart';
import 'package:pos_system/widgets/home_parts.dart';
import 'package:pos_system/widgets/repair_item.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        title: const Text(
          "POS SYSTEM ",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 250,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Wrap(
                  alignment: WrapAlignment.center, // لتوسط العناصر
                  spacing: 2, // مسافة أفقية بين العناصر
                  runSpacing: 2, // مسا
                  children: [
                    /*  ElevatedButton(
                      onPressed: () async {
                        /*      String databasePath = await getDatabasesPath();
                        print(databasePath); */

                        /*   final prefs = await SharedPreferences.getInstance();
                        await prefs.remove("activated");
                        await prefs.remove("device_id");
 */
                        await Sqldb().deleteDatabaseFile();
                      },
                      child: const Text("Reset All Databases"),
                    ), */
                    HomeParts(
                      imagePath: "images/im1.png",
                      titil: "الاعطال",
                      nextPage: const Addphone(),
                    ),
                    HomeParts(
                      imagePath: "images/im2.png",
                      titil: "المنتجات",
                      nextPage: Product(),
                    ),
                    HomeParts(
                      imagePath: "images/im3.png",
                      titil: "الفواتير",
                      nextPage: AllInvoicesPage(),
                    ),
                    HomeParts(
                      imagePath: "images/im4.png",
                      titil: "العملاء وكشف الحساب",
                      nextPage: Customers(),
                    ),
                    HomeParts(
                      imagePath: "images/im9.png",
                      titil: "النواقص وقطع الغيار",
                      nextPage: SparePartsShortagePage(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(child: FixPage()),
          ],
        ),
      ),
    );
  }
}
