import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:pos_system/data/phones_repository.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/sqldb.dart';

class SparePartsShortagePage extends StatefulWidget {
  const SparePartsShortagePage({super.key});

  @override
  State<SparePartsShortagePage> createState() => _SparePartsShortagePageState();
}

class _SparePartsShortagePageState extends State<SparePartsShortagePage> {
  // ================= Repositories =================
  late PhonesRepository phonesRepo;
  late SparePartsRepository sparePartsRepo;

  // ================= State =================
  String? selectedBrand;
  String? selectedModel;
  String? selectedPart;

  String? filterPart; // الفلتر المختار
  String searchText = "";

  List<String> models = [];
  List<String> parts = [];

  final TextEditingController notesController = TextEditingController();
  final TextEditingController quantityController = TextEditingController(
    text: "1",
  );
  final TextEditingController locationController = TextEditingController();

  List shortages = [];
  bool loading = true;

  // ================= Init =================
  @override
  void initState() {
    super.initState();
    phonesRepo = PhonesRepository();
    sparePartsRepo = SparePartsRepository();
    _loadData();
  }

  Future<void> _loadData() async {
    await phonesRepo.load();
    await sparePartsRepo.load();
    parts = List<String>.from(sparePartsRepo.parts);
    await loadShortages();
    setState(() => loading = false);
  }

  // ================= Database =================
  Future<void> loadShortages() async {
    final data = await Sqldb().read("spare_parts_shortage ORDER BY date DESC");
    setState(() => shortages = data);
  }

  List get filteredShortages {
    List list = shortages;
    if (filterPart != null) {
      list = list.where((s) => s['part'] == filterPart).toList();
    }
    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      list = list.where((s) {
        final brand = s['brand']?.toString().toLowerCase() ?? "";
        final model = s['model']?.toString().toLowerCase() ?? "";
        final part = s['part']?.toString().toLowerCase() ?? "";
        return brand.contains(query) ||
            model.contains(query) ||
            part.contains(query);
      }).toList();
    }
    return list;
  }

  Future<void> saveShortage() async {
    if (selectedBrand == null ||
        selectedModel == null ||
        selectedPart == null) {
      _msg("كمّل البيانات", Colors.red);
      return;
    }

    await Sqldb().insert("spare_parts_shortage", {
      "brand": selectedBrand,
      "model": selectedModel,
      "part": selectedPart,
      "notes": notesController.text,
      "status": (int.tryParse(quantityController.text) ?? 0) > 0
          ? "متوفرة"
          : "غير متوفرة",
      "date": DateTime.now().toString(),
      "quantity": int.tryParse(quantityController.text) ?? 0,
      "location": locationController.text,
    });

    setState(() {
      selectedBrand = null;
      selectedModel = null;
      selectedPart = null;
      quantityController.text = "1";
      locationController.clear();
      models.clear();
      notesController.clear();
    });

    await loadShortages();
    _msg("تم إضافة النقص", Colors.green);
  }

  Future<void> _updateQuantity(int id, int currentQty, int delta) async {
    int newQty = currentQty + delta;
    if (newQty < 0) return;

    await Sqldb().update(
      "spare_parts_shortage",
      {
        "quantity": newQty,
        "status": newQty > 0 ? "متوفرة" : "غير متوفرة",
        "date": DateTime.now().toString(),
      },
      where: "id = ?",
      whereArgs: [id],
    );
    loadShortages();
  }

  Future<void> deleteShortage(int id) async {
    await Sqldb().delete(
      "spare_parts_shortage",
      where: "id = ?",
      whereArgs: [id],
    );
    loadShortages();
  }

  // ================= UI Helpers =================
  void _msg(String m, Color c) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(m), backgroundColor: c));
  }

  // زر الفلتر الذي يفتح قائمة منسدلة
  Widget _buildFilterButton() {
    return PopupMenuButton<String?>(
      tooltip: "تصفية حسب نوع القطعة",
      initialValue: filterPart,
      offset: const Offset(0, 50),
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: filterPart == null
              ? const Color(0xFF1E1E1E)
              : AppColors.accent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.filter_alt_outlined,
          color: filterPart == null ? Colors.white54 : Colors.black,
        ),
      ),
      onSelected: (String? value) {
        setState(() => filterPart = value);
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: null, child: Text("عرض الكل")),
        const PopupMenuDivider(),
        ...parts.map((p) => PopupMenuItem(value: p, child: Text(p))),
      ],
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text(
          "مخزون قطع الغيار",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // ================= شريط البحث وزر الفلتر =================
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: (v) => setState(() => searchText = v),
                      decoration: InputDecoration(
                        hintText: "بحث باسم القطعة أو نوع الموبايل...",
                        hintStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white54,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildFilterButton(),
                ],
              ),

              // عرض "تاج" عند تفعيل فلتر معين لإلغائه بسهولة
              if (filterPart != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Chip(
                      label: Text("تصفية: $filterPart"),
                      onDeleted: () => setState(() => filterPart = null),
                      deleteIconColor: Colors.red,
                      backgroundColor: AppColors.accent.withOpacity(0.2),
                      labelStyle: const TextStyle(color: AppColors.accent),
                    ),
                  ),
                )
              else
                const SizedBox(height: 12),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    bool isWide = constraints.maxWidth > 900;
                    return Row(
                      children: [
                        if (isWide)
                          Expanded(
                            flex: 3,
                            child: Card(
                              color: const Color(0xFF1E1E1E),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: SingleChildScrollView(
                                  child: _buildAddForm(),
                                ),
                              ),
                            ),
                          ),
                        if (isWide) const SizedBox(width: 12),
                        Expanded(
                          flex: 5,
                          child: Card(
                            color: const Color(0xFF1E1E1E),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildListHeader(!isWide),
                                const Divider(height: 1),
                                Expanded(
                                  child: isWide
                                      ? GridView.builder(
                                          padding: const EdgeInsets.all(8),
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                childAspectRatio: 3,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                              ),
                                          itemCount: filteredShortages.length,
                                          itemBuilder: (context, i) =>
                                              _buildInventoryItem(
                                                filteredShortages[i],
                                              ),
                                        )
                                      : ListView.builder(
                                          itemCount: filteredShortages.length,
                                          itemBuilder: (context, i) =>
                                              _buildInventoryItem(
                                                filteredShortages[i],
                                              ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  // ويدجت عرض العنصر في القائمة
  Widget _buildInventoryItem(Map s) {
    final qty = s['quantity'] ?? 0;
    final Color qtyColor = qty == 0
        ? Colors.red
        : (qty < 3 ? Colors.orange : Colors.green);

    return Card(
      color: const Color(0xFF2C2C2C),
      child: ListTile(
        title: Text(
          "${s['brand']} - ${s['model']}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s['part'],
              style: const TextStyle(color: AppColors.accent, fontSize: 16),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "الموقع: ${s['location'] ?? 'غير محدد'}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.remove_circle_outline,
                color: Colors.white54,
              ),
              onPressed: () => _updateQuantity(s['id'], qty, -1),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: qtyColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "$qty",
                style: TextStyle(
                  color: qtyColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.white54),
              onPressed: () => _updateQuantity(s['id'], qty, 1),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => deleteShortage(s['id']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListHeader(bool showAddButton) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "المخزون الحالي",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (showAddButton)
            ElevatedButton.icon(
              onPressed: () => _showAddBottomSheet(),
              icon: const Icon(Icons.add),
              label: const Text("إضافة قطعة"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
            ),
        ],
      ),
    );
  }

  void _showAddBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(child: _buildAddForm()),
      ),
    );
  }

  Widget _buildAddForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "إضافة قطعة غيار للمخزون",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownSearch<String>(
                items: (f, p) => phonesRepo.brands,
                selectedItem: selectedBrand,
                popupProps: const PopupProps.menu(showSearchBox: true),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "الشركة",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                  ),
                ),
                onChanged: (v) => setState(() {
                  selectedBrand = v;
                  selectedModel = null;
                  models = v == null ? [] : phonesRepo.modelsFor(v);
                }),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: _addBrandDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownSearch<String>(
                enabled: selectedBrand != null,
                items: (f, p) => models,
                selectedItem: selectedModel,
                popupProps: const PopupProps.menu(showSearchBox: true),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "الموديل",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                  ),
                ),
                onChanged: (v) => setState(() => selectedModel = v),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: selectedBrand == null ? null : _addModelDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownSearch<String>(
                items: (f, p) => parts,
                selectedItem: selectedPart,
                popupProps: const PopupProps.menu(showSearchBox: true),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "نوع القطعة",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                  ),
                ),
                onChanged: (v) => setState(() => selectedPart = v),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: _addPartDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "الكمية الابتدائية",
                  labelStyle: TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: locationController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "المكان (درج/رف)",
                  labelStyle: TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: notesController,
          maxLines: 2,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: "ملاحظات",
            labelStyle: TextStyle(color: Colors.white70),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            saveShortage();
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            minimumSize: const Size(double.infinity, 50),
          ),
          child: const Text("حفظ في المخزون"),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // ================= Dialogs =================
  void _addPartDialog() {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("إضافة قطعة غيار"),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: "مثال: شاشة / IC باور"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (c.text.isEmpty) return;
              await sparePartsRepo.addPart(c.text);
              parts = List<String>.from(sparePartsRepo.parts);
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("حفظ"),
          ),
        ],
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
                selectedBrand = v;
                models = phonesRepo.modelsFor(v);
                selectedModel = null;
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
}
