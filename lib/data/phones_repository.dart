import 'package:pos_system/data/phones.dart';
import 'package:pos_system/sqldb.dart';

class PhonesRepository {
  // ================== البيانات بعد الدمج ==================
  Map<String, List<String>> phoneModels = {};
  List<String> problems = [];

  // ================== تحميل + دمج ==================
  Future<void> load() async {
    // 1️⃣ نسخ الداتا الافتراضية
    phoneModels = {
      for (var e in Phones.phoneModels.entries)
        e.key: List<String>.from(e.value),
    };

    problems = List<String>.from(Phones.simpleProblems);

    // 2️⃣ قراءة الإضافات من SQLite
    final extraBrands = await Sqldb().read('brands_extra');
    final extraModels = await Sqldb().read('models_extra');
    final extraProblems = await Sqldb().read('problems_extra');

    // 3️⃣ دمج الماركات
    for (var b in extraBrands) {
      phoneModels.putIfAbsent(b['name'], () => []);
    }

    // 4️⃣ دمج الموديلات
    for (var m in extraModels) {
      phoneModels.putIfAbsent(m['brand'], () => []);
      if (!phoneModels[m['brand']]!.contains(m['name'])) {
        phoneModels[m['brand']]!.add(m['name']);
      }
    }

    // 5️⃣ دمج الأعطال
    for (var p in extraProblems) {
      if (!problems.contains(p['name'])) {
        problems.add(p['name']);
      }
    }
  }

  // ================== Getters ==================
  List<String> get brands => phoneModels.keys.toList();

  List<String> modelsFor(String brand) => phoneModels[brand] ?? [];

  // ================== إضافة ماركة ==================
  Future<void> addBrand(String brand) async {
    if (phoneModels.containsKey(brand)) return;

    await Sqldb().insert('brands_extra', {'name': brand});
    phoneModels[brand] = [];
  }

  // ================== إضافة موديل ==================
  Future<void> addModel(String brand, String model) async {
    phoneModels.putIfAbsent(brand, () => []);

    if (phoneModels[brand]!.contains(model)) return;

    await Sqldb().insert('models_extra', {'brand': brand, 'name': model});

    phoneModels[brand]!.add(model);
  }

  // ================== إضافة عطل ==================
  Future<void> addProblem(String problem) async {
    if (problems.contains(problem)) return;

    await Sqldb().insert('problems_extra', {'name': problem});
    problems.add(problem);
  }
}

class SparePartsRepository {
  List<String> parts = [];

  Future<void> load() async {
    final data = await Sqldb().read('spare_parts');
    parts = data.map((e) => e['name'].toString()).toList();
  }

  Future<void> addPart(String name) async {
    if (name.isEmpty) return;
    if (parts.contains(name)) return;

    await Sqldb().insert('spare_parts', {'name': name});

    parts.add(name);
  }
}
