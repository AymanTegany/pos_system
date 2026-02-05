import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/addproduct.dart';
import 'package:pos_system/services/productPrintcode.dart';
import 'package:pos_system/sqldb.dart';
class Product extends StatefulWidget {
  const Product({super.key});

  @override
  State<Product> createState() => _ProductState();
}

class _ProductState extends State<Product> {
  TextEditingController NewProductName = TextEditingController();
  TextEditingController pricse = TextEditingController();

  TextEditingController searchController = TextEditingController();

  bool isLoading = true;
  List products = [];
  List filteredProducts = [];

  Future readData() async {
    List<Map> response = await Sqldb().read("products");
    setState(() {
      products.clear();
      filteredProducts.clear();
      products.addAll(response);
      filteredProducts.addAll(response);
      isLoading = false;
    });
  }

  @override
  void initState() {
    readData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add),
        label: const Text(
          "إضافة منتج",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddNewProduct()),
          );

          if (result == true) {
            products.clear();
            filteredProducts.clear();
            isLoading = true;
            setState(() {});
            await readData();
          }
        },
      ),

      appBar: AppBar(
        backgroundColor: AppColors.accent,
        title: const Text("المنتجات"),
      ),

      body: Center(
        child: Container(
          width: 700,
          child: Column(
            children: [
              // 🔍 البحث
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      filteredProducts = products.where((item) {
                        return item['ProductName'].toString().contains(value) ||
                            item['code'].toString().contains(value);
                      }).toList();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "بحث بالاسم أو الباركود",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),

              Expanded(
                child: isLoading
                    ? const Center(child: Text("loading ..."))
                    : ListView.builder(
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, i) {
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            color: Colors.grey.shade50,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor: Colors.blue.shade100,
                                        child: Icon(
                                          Icons.inventory_2_rounded,
                                          size: 32,
                                          color: Colors.blue.shade800,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              "${filteredProducts[i]['ProductName']}",
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "السعر: ${filteredProducts[i]['price']} جنية",
                                              style: TextStyle(
                                                fontSize: 17,
                                                color: Colors.green.shade800,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "الكود: ${filteredProducts[i]['code']}",
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 20),

                                      // 🛠 أزرار التحكم
                                      Column(
                                        children: [
                                          // ✏️ تعديل
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                            ),
                                            onPressed: () async {
                                              NewProductName.text =
                                                  filteredProducts[i]['ProductName'];
                                              pricse.text =
                                                  filteredProducts[i]['price']
                                                      .toString();

                                              showModalBottomSheet(
                                                context: context,
                                                isScrollControlled: true,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.vertical(
                                                            top:
                                                                Radius.circular(
                                                                  20,
                                                                ),
                                                          ),
                                                    ),
                                                builder: (context) {
                                                  return Padding(
                                                    padding: EdgeInsets.only(
                                                      bottom: MediaQuery.of(
                                                        context,
                                                      ).viewInsets.bottom,
                                                    ),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            20,
                                                          ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          const Text(
                                                            "تعديل المنتج",
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                          buildTextField(
                                                            "اسم المنتج",
                                                            controller:
                                                                NewProductName,
                                                          ),
                                                          buildTextField(
                                                            "سعر البيع",
                                                            controller: pricse,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                          ),
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          ElevatedButton(
                                                            onPressed: () async {
                                                              int
                                                              response = await Sqldb().update(
                                                                "products",
                                                                {
                                                                  "ProductName":
                                                                      NewProductName
                                                                          .text,
                                                                  "price":
                                                                      pricse
                                                                          .text,
                                                                },
                                                                where: "id = ?",
                                                                whereArgs: [
                                                                  filteredProducts[i]['id'],
                                                                ],
                                                              );

                                                              if (response >
                                                                  0) {
                                                                await readData();
                                                                Navigator.pop(
                                                                  context,
                                                                );
                                                              }
                                                            },
                                                            child: const Text(
                                                              "حفظ التعديل",
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                          ),

                                          // 🖨️ طباعة باركود
                                          IconButton(
                                            icon: const Icon(
                                              Icons.print,
                                              color: Colors.black,
                                            ),
                                            onPressed: () {
                                              showPrintDialog(
                                                filteredProducts[i],
                                              );
                                            },
                                          ),

                                          // 🗑 حذف
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            onPressed: () async {
                                              int response = await Sqldb()
                                                  .delete(
                                                    "products",
                                                    where: "id = ?",
                                                    whereArgs: [
                                                      filteredProducts[i]['id'],
                                                    ],
                                                  );
                                              if (response > 0) {
                                                await readData();
                                              }
                                            },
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
            ],
          ),
        ),
      ),
    );
  }

  // 🖨️ Dialog طباعة
  void showPrintDialog(Map product) {
    TextEditingController qtyController = TextEditingController(text: "1");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("طباعة باركود"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product['ProductName']),
              const SizedBox(height: 10),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "الكمية"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
            ElevatedButton(
              onPressed: () async {
                final int qty = int.tryParse(qtyController.text) ?? 1;

                ProductLabelPrinter.printProductLabel(
                  productName: product['ProductName'].toString(),
                  price: product['price'].toString(),
                  code: product['code'].toString(),
                  quantity: qty,
                );

                Navigator.pop(context);
              },
              child: const Text("طباعة"),
            ),
          ],
        );
      },
    );
  }

  Widget buildTextField(
    String label, {
    TextInputType keyboardType = TextInputType.text,
    TextEditingController? controller,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        textAlign: TextAlign.right,
      ),
    );
  }
}
