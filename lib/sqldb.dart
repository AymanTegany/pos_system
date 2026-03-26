import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Sqldb {
  static Database? _db;

  Future<Database> get db async {
    _db ??= await initialDb();
    return _db!;
  }

  Future<Database> initialDb() async {
    // AppData path
    final basePath = await getDatabasesPath();

    // فولدر باسم البرنامج
    final appDir = join(basePath, 'tegany');

    // إنشاء الفولدر لو مش موجود
    await Directory(appDir).create(recursive: true);

    // مسار قاعدة البيانات
    final path = join(appDir, 'ayman.db');
    print("DATABASE PATH => $path");

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ================= CREATE =================
  Future<void> _onCreate(Database db, int version) async {
    Batch batch = db.batch();

    batch.execute('''
CREATE TABLE fix_phone (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  customer_id INTEGER,               -- ⭐
  status TEXT,
  selectedBrand TEXT,
  selectedModel TEXT,
  selectedProblem TEXT,
  owner TEXT,
  ownerPhone TEXT,
  receiveDate TEXT,
  expectedDate TEXT,
  price REAL,
  deposit REAL,
  remaining REAL,
  notes TEXT,
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

''');

    batch.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      ProductName TEXT NOT NULL,
      price REAL,
      code REAL NOT NULL
    )
    ''');

    batch.execute('''
  CREATE TABLE invoices (
  id INTEGER PRIMARY KEY AUTOINCREMENT,

  invoice_number TEXT,        -- رقم الفاتورة (هتساويه بالـ id)
  invoice_date TEXT NOT NULL, -- تاريخ الفاتورة

  customer TEXT ,     -- اسم العميل
  total REAL NOT NULL,        -- إجمالي الفاتورة
  paid REAL NOT NULL,         -- المدفوع
  remaining REAL NOT NULL    -- المتبقي
);


    ''');
    batch.execute('''
   CREATE TABLE invoice_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,

  invoice_id INTEGER NOT NULL,        -- رقم الفاتورة (id من جدول invoices)
  product TEXT NOT NULL,              -- اسم المنتج
  quantity REAL NOT NULL,             -- الكمية
  price REAL NOT NULL,                -- سعر الوحدة
  total REAL NOT NULL,                -- إجمالي الصف (quantity × price)

  FOREIGN KEY (invoice_id) REFERENCES invoices(id)
);

    ''');

    batch.execute('''
    CREATE TABLE customers  (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT NOT NULL UNIQUE,
      address TEXT,
      rest REAL DEFAULT 0

    )
    ''');
    batch.execute('''
  CREATE TABLE brands_extra (
  name TEXT PRIMARY KEY
);
    ''');
    batch.execute('''
CREATE TABLE models_extra (
  brand TEXT,
  name TEXT,
  UNIQUE (brand, name)
);
    ''');
    batch.execute('''
CREATE TABLE problems_extra (
  name TEXT PRIMARY KEY
);

    ''');
    batch.execute('''
CREATE TABLE spare_parts (
  name TEXT PRIMARY KEY
);


    ''');
    batch.execute('''
CREATE TABLE spare_parts_shortage (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  brand TEXT,
  model TEXT,
  part TEXT,
  notes TEXT,
  status TEXT,
  date TEXT,
  quantity INTEGER DEFAULT 0,
  location TEXT
);
    ''');
    batch.execute('''
  CREATE TABLE customer_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INTEGER,
    action_type TEXT,     -- 'صيانة' , 'مبيعات' , 'سداد نقدي'
    amount REAL,          -- المبلغ (موجب للإضافة على الحساب، سالب للخصم)
    before_rest REAL,     -- المديونية قبل العملية
    after_rest REAL,      -- المديونية بعد العملية
    date TEXT,            -- تاريخ العملية
    notes TEXT,           -- ملاحظات (مثلاً: تم دفع 500 عند استلام هاتف سامسونج)
    FOREIGN KEY (customer_id) REFERENCES customers(id)
  )
''');

    batch.execute('''
CREATE TABLE settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  receipt_terms TEXT
)
''');

    batch.insert('settings', {
      'receipt_terms':
          '• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n'
          '• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم',
    });
    await batch.commit();
    print("Database Created");
  }

  // ================= UPGRADE =================
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE spare_parts_shortage ADD COLUMN quantity INTEGER DEFAULT 0",
      );
      await db.execute(
        "ALTER TABLE spare_parts_shortage ADD COLUMN location TEXT",
      );
      print("Database Upgraded from $oldVersion to $newVersion");
    }
  }

  // ================= CRUD =================

  Future<List<Map<String, dynamic>>> read(String table) async {
    final mydb = await db;
    return await mydb.query(table);
  }

  Future<int> insert(String table, Map<String, Object?> values) async {
    final mydb = await db;
    return await mydb.insert(table, values);
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    required String where,
    required List<Object?> whereArgs,
  }) async {
    final mydb = await db;
    return await mydb.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    required String where,
    required List<Object?> whereArgs,
  }) async {
    final mydb = await db;
    return await mydb.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> addTransaction({
    required int customerId,
    required String actionType,
    required double amount, // القيمة التي ستضاف أو تخصم من الرصيد
    required String notes,
  }) async {
    final mydb = await db;

    // 1. الحصول على المديونية الحالية للعميل
    List<Map> res = await mydb.query(
      "customers",
      where: "id = ?",
      whereArgs: [customerId],
    );
    double currentRest = (res.first['rest'] as num).toDouble();

    // 2. حساب المديونية الجديدة
    double newRest = currentRest + amount;

    // 3. تحديث جدول العملاء
    await mydb.update(
      "customers",
      {"rest": newRest},
      where: "id = ?",
      whereArgs: [customerId],
    );

    // 4. تسجيل العملية في جدول الـ Logs
    await mydb.insert("customer_logs", {
      "customer_id": customerId,
      "action_type": actionType,
      "amount": amount,
      "before_rest": currentRest,
      "after_rest": newRest,
      "date": DateTime.now().toString(), // أو استخدم تنسيق التاريخ الخاص بك
      "notes": notes,
    });
  }

  Future<void> deleteDatabaseFile() async {
    final basePath = await getDatabasesPath();
    final appDir = join(basePath, 'tegany');
    final path = join(appDir, 'ayman.db');

    await deleteDatabase(path);
  }

  //دالة تحديث الشروط
  Future<void> updateReceiptTerms(String terms) async {
    final mydb = await db;

    await mydb.update(
      'settings',
      {'receipt_terms': terms},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  //دالة قراءة الشروط
  Future<String?> getReceiptTerms() async {
    final mydb = await db;

    final result = await mydb.query('settings', limit: 1);

    if (result.isNotEmpty) {
      return result.first['receipt_terms'] as String?;
    }
    return null;
  }

  /*   ElevatedButton(
                    onPressed: () async {
                      await Sqldb().deleteDatabaseFile();
                    },
                    child: const Text("Reset All Databases"),
                  ), */
}
