import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/sqldb.dart';
import 'dart:math';

class AddNewProduct extends StatefulWidget {
  const AddNewProduct({super.key});

  @override
  State<AddNewProduct> createState() => _AddNewProduct();
}

class _AddNewProduct extends State<AddNewProduct> {
  late FocusNode codeFocusNode;

  TextEditingController NewProductName = TextEditingController();
  TextEditingController pricse = TextEditingController();
  TextEditingController code = TextEditingController();
  Map<String, dynamic> NewProductMap = {};

  String generateProductCode() {
    final now = DateTime.now();
    final rand = Random().nextInt(90) + 10;
    return '${now.hour}${now.minute}${now.second}$rand';
  }

  @override
  void initState() {
    super.initState();
    codeFocusNode = FocusNode();

    code.text = generateProductCode();

    // يخلي الفوكس على خانة الكود تلقائي
    WidgetsBinding.instance.addPostFrameCallback((_) {
      codeFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    codeFocusNode.dispose();
    NewProductName.dispose();
    pricse.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, true);
          },
        ),
        backgroundColor: AppColors.accent,
        elevation: 2,
        centerTitle: true,
        title: const Text(
          "إضافة منتج",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        child: Center(
          child: Container(
            width: 700,
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ====== CARD ======
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        "بيانات المنتج",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      buildTextField(
                        "اسم المنتج",
                        controller: NewProductName,
                        MaxLength: 35,
                        icon: Icons.inventory_2,
                      ),

                      buildTextField(
                        "سعر البيع",
                        controller: pricse,
                        keyboardType: TextInputType.number,
                        icon: Icons.attach_money,
                      ),

                      const SizedBox(height: 10),
                      buildTextField(
                        "(قابل للتعديل) Barcode",
                        controller: code,
                        keyboardType: TextInputType.number,
                        focusNode: codeFocusNode,
                      ),
                      // ====== SAVE BUTTON ======
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (NewProductName.text.isEmpty ||
                                pricse.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "من فضلك ادخل اسم المنتج والسعر",
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            String productCode = code.text.isEmpty
                                ? generateProductCode()
                                : code.text;

                            int response = await Sqldb().insert("products", {
                              "ProductName": NewProductName.text,
                              "price": pricse.text,
                              "code": productCode,
                            });
                            if (response > 0) {
                              NewProductName.clear();
                              pricse.clear();
                              code.clear();
                              code.text = generateProductCode();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("تم حفظ المنتج"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          child: const Text(
                            "حفظ المنتج",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= INPUT FIELD =================

  Widget buildTextField(
    String label, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int? MaxLength,
    VoidCallback? onTap,
    TextEditingController? controller,
    IconData? icon,
    FocusNode? focusNode,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextField(
        focusNode: focusNode,
        maxLength: MaxLength,
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF9F9F9),
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}
