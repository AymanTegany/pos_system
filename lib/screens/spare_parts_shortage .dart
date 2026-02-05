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

  String? filterPart; // ⭐ فلتر النواقص

  List<String> models = [];
  List<String> parts = [];

  final TextEditingController notesController = TextEditingController();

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
    final data = await Sqldb().read("spare_parts_shortage");
    setState(() => shortages = data);
  }

  List get filteredShortages {
    if (filterPart == null) return shortages;
    return shortages.where((s) => s['part'] == filterPart).toList();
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
      "status": "غير متوفرة",
      "date": DateTime.now().toString(),
    });

    setState(() {
      selectedBrand = null;
      selectedModel = null;
      selectedPart = null;
      models.clear();
    });

    notesController.clear();
    await loadShortages();
    _msg("تم إضافة النقص", Colors.green);
  }

  Future<void> markAsAvailable(int id) async {
    await Sqldb().update(
      "spare_parts_shortage",
      {"status": "متوفرة"},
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

  // ================= Dialogs =================
  void _addPartDialog() {
    final c = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("إضافة قطعة غيار"),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(
            hintText: "مثال: شاشة / IC باور / بطارية",
          ),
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

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("نواقص قطع الغيار"),
        backgroundColor: AppColors.accent,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // ================= فلتر القطع (Row) =================
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterChip("الكل", null),
                    ...parts.map((p) => _filterChip(p, p)),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Row(
                  children: [
                    // ================= إضافة =================
                    Expanded(
                      flex: 3,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: const Text(
                                  "إضافة نقص جديد",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Divider(height: 1),
                              const SizedBox(height: 12),

                              // ===== الشركة =====
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownSearch<String>(
                                      items: (f, p) => phonesRepo.brands,
                                      selectedItem: selectedBrand,
                                      popupProps: const PopupProps.menu(
                                        showSearchBox: true,
                                      ),
                                      decoratorProps:
                                          const DropDownDecoratorProps(
                                            decoration: InputDecoration(
                                              labelText: "الشركة",
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                      onChanged: (v) {
                                        setState(() {
                                          selectedBrand = v;
                                          selectedModel = null;
                                          models = v == null
                                              ? []
                                              : phonesRepo.modelsFor(v);
                                        });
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

                              const SizedBox(height: 10),

                              // ===== الموديل =====
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownSearch<String>(
                                      enabled: selectedBrand != null,
                                      items: (f, p) => models,
                                      selectedItem: selectedModel,
                                      popupProps: const PopupProps.menu(
                                        showSearchBox: true,
                                      ),
                                      decoratorProps:
                                          const DropDownDecoratorProps(
                                            decoration: InputDecoration(
                                              labelText: "الموديل",
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                      onChanged: (v) =>
                                          setState(() => selectedModel = v),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle,
                                      color: Colors.green,
                                    ),
                                    onPressed: selectedBrand == null
                                        ? null
                                        : _addModelDialog,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // ===== قطعة الغيار =====
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownSearch<String>(
                                      items: (f, p) => parts,
                                      selectedItem: selectedPart,
                                      popupProps: const PopupProps.menu(
                                        showSearchBox: true,
                                      ),
                                      decoratorProps:
                                          const DropDownDecoratorProps(
                                            decoration: InputDecoration(
                                              labelText: "قطعة الغيار",
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                      onChanged: (v) =>
                                          setState(() => selectedPart = v),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle,
                                      color: Colors.green,
                                    ),
                                    onPressed: _addPartDialog,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: notesController,
                                      maxLines: 2,
                                      decoration: const InputDecoration(
                                        labelText: "ملاحظات",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 40),
                                ],
                              ),

                              const Spacer(),

                              ElevatedButton(
                                onPressed: saveShortage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  minimumSize: const Size(0, 45),
                                ),
                                child: const Text("حفظ النقص"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // ================= العرض =================
                    Expanded(
                      flex: 5,
                      child: Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ===== عنوان النواقص =====
                            Center(
                              child: const Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "النواقص المسجلة",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const Divider(height: 1),

                            // ===== القائمة =====
                            Expanded(
                              child: ListView.builder(
                                itemCount: filteredShortages.length,
                                itemBuilder: (context, i) {
                                  final s = filteredShortages[i];
                                  final ok = s['status'] == "متوفرة";

                                  return ListTile(
                                    leading: Icon(
                                      ok ? Icons.check_circle : Icons.error,
                                      color: ok ? Colors.green : Colors.red,
                                    ),
                                    title: Text(
                                      "${s['brand']} - ${s['model']} - ${s['part']}",
                                    ),
                                    subtitle: Text(s['notes'] ?? ""),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (!ok)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.check,
                                              color: Colors.green,
                                            ),
                                            onPressed: () =>
                                                markAsAvailable(s['id']),
                                          ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              deleteShortage(s['id']),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final selected = filterPart == value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.accent,
        onSelected: (_) {
          setState(() {
            filterPart = value;
          });
        },
      ),
    );
  }

  void _msg(String m, Color c) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(m), backgroundColor: c));
  }
}
