
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      p.join(dbPath, 'altaqwa_pack.db'),
      version: 2,
      onCreate: (db, version) async {
        await _createPeopleTables(db);
        await _createOrdersTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createOrdersTable(db);
        }
      },
    );

    return _database!;
  }

  Future<void> _createPeopleTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createOrdersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        job_name TEXT NOT NULL,
        customer_id INTEGER,
        customer_name TEXT NOT NULL,
        product_name TEXT NOT NULL,
        dimensions TEXT NOT NULL DEFAULT '',
        quantity REAL NOT NULL DEFAULT 0,
        quantity_unit TEXT NOT NULL DEFAULT 'قطعة',
        material TEXT NOT NULL DEFAULT '',
        specifications TEXT NOT NULL DEFAULT '',
        unit_price REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL DEFAULT 0,
        paid REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'جديد',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_orders_job_name
      ON orders(job_name)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_orders_customer
      ON orders(customer_id)
    ''');
  }

  Future<List<Map<String, Object?>>> getPeople(
    String table, {
    String query = '',
  }) async {
    final db = await database;
    final t = table == 'suppliers' ? 'suppliers' : 'customers';

    if (query.trim().isEmpty) {
      return db.query(t, orderBy: 'name COLLATE NOCASE');
    }

    return db.query(
      t,
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: [
        '%${query.trim()}%',
        '%${query.trim()}%',
      ],
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<void> savePerson(
    String table, {
    int? id,
    required String name,
    required String phone,
  }) async {
    final db = await database;
    final t = table == 'suppliers' ? 'suppliers' : 'customers';

    final values = {
      'name': name.trim(),
      'phone': phone.trim(),
    };

    if (id == null) {
      await db.insert(t, {
        ...values,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.update(
        t,
        values,
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deletePerson(String table, int id) async {
    final db = await database;
    final t = table == 'suppliers' ? 'suppliers' : 'customers';

    await db.delete(t, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getOrders({
    String query = '',
    String status = '',
  }) async {
    final db = await database;

    final conditions = <String>[];
    final args = <Object?>[];

    if (query.trim().isNotEmpty) {
      conditions.add(
        '(job_name LIKE ? OR customer_name LIKE ? OR product_name LIKE ?)',
      );
      final q = '%${query.trim()}%';
      args.addAll([q, q, q]);
    }

    if (status.isNotEmpty) {
      conditions.add('status = ?');
      args.add(status);
    }

    return db.query(
      'orders',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
  }

  Future<int> saveOrder({
    int? id,
    required String jobName,
    int? customerId,
    required String customerName,
    required String productName,
    required String dimensions,
    required double quantity,
    required String quantityUnit,
    required String material,
    required String specifications,
    required double unitPrice,
    required double total,
    required double paid,
    required String status,
  }) async {
    final db = await database;

    final values = <String, Object?>{
      'job_name': jobName.trim(),
      'customer_id': customerId,
      'customer_name': customerName.trim(),
      'product_name': productName.trim(),
      'dimensions': dimensions.trim(),
      'quantity': quantity,
      'quantity_unit': quantityUnit,
      'material': material.trim(),
      'specifications': specifications.trim(),
      'unit_price': unitPrice,
      'total': total,
      'paid': paid,
      'status': status,
    };

    if (id == null) {
      return db.insert('orders', {
        ...values,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    await db.update(
      'orders',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );

    return id;
  }

  Future<void> deleteOrder(int id) async {
    final db = await database;
    await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }
}
