import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DinatiDatabase {
  DinatiDatabase._();
  static final DinatiDatabase instance = DinatiDatabase._();

  Future<Database>? _databaseFuture;

  Future<Database> get database {
    return _databaseFuture ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final root = await getDatabasesPath();
    return openDatabase(
      p.join(root, 'dinati_mobile.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            notes TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id INTEGER NOT NULL,
            kind TEXT NOT NULL CHECK(kind IN ('debt', 'payment')),
            amount_minor INTEGER NOT NULL CHECK(amount_minor > 0),
            currency TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE RESTRICT
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_transactions_customer ON transactions(customer_id, created_at)',
        );
        await db.execute(
          'CREATE INDEX idx_customers_name ON customers(name)',
        );
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<int> addCustomer({
    required String name,
    String phone = '',
    String notes = '',
  }) async {
    final db = await database;
    return db.insert('customers', {
      'name': name.trim(),
      'phone': phone.trim(),
      'notes': notes.trim(),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<int> updateCustomer({
    required int id,
    required String name,
    String phone = '',
    String notes = '',
  }) async {
    final db = await database;
    return db.update(
      'customers',
      {'name': name.trim(), 'phone': phone.trim(), 'notes': notes.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, Object?>>> customers({String search = ''}) async {
    final db = await database;
    final term = search.trim();
    return db.rawQuery('''
      SELECT c.*,
        (SELECT GROUP_CONCAT(x.currency || ':' || x.balance_minor, '|')
         FROM (
           SELECT currency,
             SUM(CASE WHEN kind = 'debt' THEN amount_minor ELSE -amount_minor END)
             AS balance_minor
           FROM transactions
           WHERE customer_id = c.id
           GROUP BY currency
         ) x) AS balance_summary
      FROM customers c
      WHERE (? = '' OR c.name LIKE ? OR c.phone LIKE ?)
      ORDER BY c.name COLLATE NOCASE
    ''', [term, '%$term%', '%$term%']);
  }

  Future<int> addTransaction({
    required int customerId,
    required String kind,
    required int amountMinor,
    required String currency,
    String description = '',
  }) async {
    if (kind != 'debt' && kind != 'payment') {
      throw ArgumentError.value(kind, 'kind');
    }
    if (amountMinor <= 0) throw ArgumentError('المبلغ يجب أن يكون أكبر من صفر');
    final db = await database;
    return db.insert('transactions', {
      'customer_id': customerId,
      'kind': kind,
      'amount_minor': amountMinor,
      'currency': currency,
      'description': description.trim(),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> transactions({
    int? customerId,
    int limit = 100,
  }) async {
    final db = await database;
    final where = customerId == null ? '' : 'WHERE t.customer_id = ?';
    return db.rawQuery('''
      SELECT t.*, c.name AS customer_name
      FROM transactions t
      JOIN customers c ON c.id = t.customer_id
      $where
      ORDER BY t.created_at DESC
      LIMIT ?
    ''', customerId == null ? [limit] : [customerId, limit]);
  }

  Future<List<Map<String, Object?>>> totalsByCurrency() async {
    final db = await database;
    return db.rawQuery('''
      SELECT currency,
        COALESCE(SUM(CASE WHEN kind = 'debt' THEN amount_minor ELSE 0 END), 0) AS debts,
        COALESCE(SUM(CASE WHEN kind = 'payment' THEN amount_minor ELSE 0 END), 0) AS payments
      FROM transactions
      GROUP BY currency
      ORDER BY currency
    ''');
  }

  Future<int> customerCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) AS count FROM customers');
    return (result.first['count'] as int?) ?? 0;
  }
}
