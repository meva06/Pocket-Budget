import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pocket_budget.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE incomes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        category TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        category TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT,
        description TEXT,
        type TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        day_of_month INTEGER DEFAULT 1,
        created_date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_applied (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recurring_id INTEGER NOT NULL,
        applied_month TEXT NOT NULL,
        UNIQUE(recurring_id, applied_month)
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recurring_transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          category TEXT,
          description TEXT,
          type TEXT NOT NULL,
          is_active INTEGER DEFAULT 1,
          day_of_month INTEGER DEFAULT 1,
          created_date TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recurring_applied (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          recurring_id INTEGER NOT NULL,
          applied_month TEXT NOT NULL,
          UNIQUE(recurring_id, applied_month)
        )
      ''');
    }
  }

  // ==================== INCOME CRUD ====================

  Future<int> insertIncome(Map<String, dynamic> income) async {
    final db = await instance.database;
    if (!income.containsKey('date') || income['date'] == null) {
      income['date'] = DateTime.now().toIso8601String();
    }
    return await db.insert('incomes', income);
  }

  Future<int> deleteIncome(int id) async {
    final db = await instance.database;
    return await db.delete('incomes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateIncome(int id, Map<String, dynamic> income) async {
    final db = await instance.database;
    return await db
        .update('incomes', income, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getIncomesByDate(DateTime date) async {
    final db = await instance.database;
    final formattedDate = DateFormat('yyyy-MM-dd').format(date);
    return await db.query(
      'incomes',
      where: 'substr(date, 1, 10) = ?',
      whereArgs: [formattedDate],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getMonthlyIncomes(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);
    return await db.query(
      'incomes',
      where: 'substr(date, 1, 7) = ?',
      whereArgs: [formattedMonth],
      orderBy: 'date DESC',
    );
  }

  // ==================== EXPENSE CRUD ====================

  Future<int> insertExpense(Map<String, dynamic> expense) async {
    final db = await instance.database;
    if (!expense.containsKey('date') || expense['date'] == null) {
      expense['date'] = DateTime.now().toIso8601String();
    }
    return await db.insert('expenses', expense);
  }

  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateExpense(int id, Map<String, dynamic> expense) async {
    final db = await instance.database;
    return await db
        .update('expenses', expense, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getExpensesByDate(DateTime date) async {
    final db = await instance.database;
    final formattedDate = DateFormat('yyyy-MM-dd').format(date);
    return await db.query(
      'expenses',
      where: 'substr(date, 1, 10) = ?',
      whereArgs: [formattedDate],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getMonthlyExpenses(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);
    return await db.query(
      'expenses',
      where: 'substr(date, 1, 7) = ?',
      whereArgs: [formattedMonth],
      orderBy: 'date DESC',
    );
  }

  // ==================== RECURRING TRANSACTIONS ====================

  Future<int> insertRecurring(Map<String, dynamic> recurring) async {
    final db = await instance.database;
    if (!recurring.containsKey('created_date') ||
        recurring['created_date'] == null) {
      recurring['created_date'] = DateTime.now().toIso8601String();
    }
    return await db.insert('recurring_transactions', recurring);
  }

  Future<int> deleteRecurring(int id) async {
    final db = await instance.database;
    await db.delete('recurring_applied',
        where: 'recurring_id = ?', whereArgs: [id]);
    return await db
        .delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> toggleRecurring(int id, bool isActive) async {
    final db = await instance.database;
    return await db.update(
      'recurring_transactions',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getRecurringTransactions(
      {String? type}) async {
    final db = await instance.database;
    if (type != null) {
      return await db.query(
        'recurring_transactions',
        where: 'type = ?',
        whereArgs: [type],
        orderBy: 'amount DESC',
      );
    }
    return await db.query('recurring_transactions',
        orderBy: 'type, amount DESC');
  }

  Future<void> applyRecurringForMonth(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);

    final activeRecurrings = await db.query(
      'recurring_transactions',
      where: 'is_active = 1',
    );

    for (final recurring in activeRecurrings) {
      final recurringId = recurring['id'] as int;

      final existing = await db.query(
        'recurring_applied',
        where: 'recurring_id = ? AND applied_month = ?',
        whereArgs: [recurringId, formattedMonth],
      );

      if (existing.isEmpty) {
        final type = recurring['type'] as String;
        final dayOfMonth = recurring['day_of_month'] as int? ?? 1;

        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
        final day = dayOfMonth > daysInMonth ? daysInMonth : dayOfMonth;
        final date = DateTime(month.year, month.month, day);

        final record = {
          'amount': recurring['amount'],
          'category': recurring['category'],
          'description': recurring['description'],
          'date': date.toIso8601String(),
        };

        if (type == 'income') {
          await db.insert('incomes', record);
        } else {
          await db.insert('expenses', record);
        }

        await db.insert('recurring_applied', {
          'recurring_id': recurringId,
          'applied_month': formattedMonth,
        });
      }
    }
  }

  // ==================== ANALYTICS ====================

  Future<double> getTotalIncome(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM incomes WHERE substr(date, 1, 7) = ?',
      [formattedMonth],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalExpense(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE substr(date, 1, 7) = ?',
      [formattedMonth],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getOverallBalance() async {
    final db = await instance.database;
    final incomeResult =
        await db.rawQuery('SELECT SUM(amount) as total FROM incomes');
    final expenseResult =
        await db.rawQuery('SELECT SUM(amount) as total FROM expenses');
    final totalIncome =
        (incomeResult.first['total'] as num?)?.toDouble() ?? 0.0;
    final totalExpense =
        (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;
    return totalIncome - totalExpense;
  }

  Future<Map<String, double>> getCategoryTotals(
      String table, DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);
    final results = await db.rawQuery(
      'SELECT category, SUM(amount) as total FROM $table '
      'WHERE substr(date, 1, 7) = ? GROUP BY category ORDER BY total DESC',
      [formattedMonth],
    );

    final Map<String, double> categoryTotals = {};
    for (final row in results) {
      final category = row['category'] as String? ?? 'Diğer';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      categoryTotals[category] = total;
    }
    return categoryTotals;
  }

  Future<List<Map<String, dynamic>>> getRecentTransactions(
      {int limit = 10}) async {
    final db = await instance.database;
    final incomes =
        await db.query('incomes', orderBy: 'date DESC', limit: limit);
    final expenses =
        await db.query('expenses', orderBy: 'date DESC', limit: limit);

    final all = <Map<String, dynamic>>[
      ...incomes.map((e) => {...e, 'type': 'income'}),
      ...expenses.map((e) => {...e, 'type': 'expense'}),
    ];

    all.sort((a, b) => DateTime.parse(b['date'] as String)
        .compareTo(DateTime.parse(a['date'] as String)));
    return all.take(limit).toList();
  }

  // ==================== DAILY TOTALS (for heatmap) ====================

  Future<Map<int, Map<String, double>>> getDailyTotals(DateTime month) async {
    final db = await instance.database;
    final formattedMonth = DateFormat('yyyy-MM').format(month);

    final incomeResults = await db.rawQuery(
      'SELECT CAST(substr(date, 9, 2) AS INTEGER) as day, SUM(amount) as total '
      'FROM incomes WHERE substr(date, 1, 7) = ? GROUP BY day',
      [formattedMonth],
    );

    final expenseResults = await db.rawQuery(
      'SELECT CAST(substr(date, 9, 2) AS INTEGER) as day, SUM(amount) as total '
      'FROM expenses WHERE substr(date, 1, 7) = ? GROUP BY day',
      [formattedMonth],
    );

    final Map<int, Map<String, double>> dailyTotals = {};

    for (final row in incomeResults) {
      final day = (row['day'] as num).toInt();
      dailyTotals[day] = {
        'income': (row['total'] as num?)?.toDouble() ?? 0.0,
        'expense': 0.0,
      };
    }

    for (final row in expenseResults) {
      final day = (row['day'] as num).toInt();
      if (dailyTotals.containsKey(day)) {
        dailyTotals[day]!['expense'] =
            (row['total'] as num?)?.toDouble() ?? 0.0;
      } else {
        dailyTotals[day] = {
          'income': 0.0,
          'expense': (row['total'] as num?)?.toDouble() ?? 0.0,
        };
      }
    }

    return dailyTotals;
  }

  // ==================== DAILY TRANSACTIONS ====================

  Future<List<Map<String, dynamic>>> getTransactionsForDay(
      DateTime date) async {
    final db = await instance.database;
    final formattedDate = DateFormat('yyyy-MM-dd').format(date);

    final incomes = await db.query(
      'incomes',
      where: 'substr(date, 1, 10) = ?',
      whereArgs: [formattedDate],
      orderBy: 'date DESC',
    );
    final expenses = await db.query(
      'expenses',
      where: 'substr(date, 1, 10) = ?',
      whereArgs: [formattedDate],
      orderBy: 'date DESC',
    );

    return [
      ...incomes.map((e) => {...e, 'type': 'income'}),
      ...expenses.map((e) => {...e, 'type': 'expense'}),
    ];
  }

  // ==================== CLOSE ====================

  Future<void> close() async {
    final db = await instance.database;
    _database = null;
    await db.close();
  }
}
