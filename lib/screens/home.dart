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
  int _selectedIndex = 0;

  // قائمة الصفحات للتبديل بينها في منطقة المحتوى
  final List<Widget> _pages = [
    const FixPage(),
    const Addphone(),
    Product(),
    AllInvoicesPage(),
    Customers(),
    SparePartsShortagePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // القائمة الجانبية الثابتة (الدراور الثابت)
          Container(
            width: 80, // تقليص العرض للأيقونات فقط
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(left: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                // لوجو صغير في الأعلى
                Container(
                  height: 100,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.store_rounded,
                    color: AppColors.accent,
                    size: 35,
                  ),
                ),
                const SizedBox(height: 10),

                // الأيقونات
                _drawerItem(Icons.grid_view_outlined, "لوحة التحكم", 0),
                _drawerItem(
                  Icons.add_to_home_screen_outlined,
                  "استلام جهاز",
                  1,
                ),
                _drawerItem(Icons.inventory_2_outlined, "المنتجات", 2),
                _drawerItem(Icons.receipt_outlined, "الفواتير", 3),
                _drawerItem(Icons.people_alt_outlined, "العملاء", 4),
                _drawerItem(Icons.widgets_outlined, "النواقص", 5),

                const Spacer(),
                const Divider(indent: 15, endIndent: 15),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: Text(
                      "v 1.0.0",
                      style: TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // منطقة عرض المحتوى (الصفحة المختارة)
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: _pages),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index) {
    final bool isSelected = _selectedIndex == index;
    return Tooltip(
      message: title,
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(vertical: 6),
          width: 70, // عرض مناسب للعنصر داخل القائمة (80px)
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.accent.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.accent : Colors.grey.shade600,
                size: 24,
              ),
              const SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.accent : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
