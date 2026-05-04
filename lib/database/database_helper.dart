import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Database helper using SharedPreferences instead of SQLite
/// This makes the app 100% compatible with Web (Chrome/Edge), iOS, Android, and Windows Desktop
/// without any native plugin or developer mode symlink issues!
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    await _initDefaultData();
    return _prefs!;
  }

  // ─── API KEY MANAGEMENT ──────────────────────────────────────────
  
  Future<void> saveApiKey(String key) async {
    final p = await prefs;
    await p.setString('gemini_api_key', key);
  }

  Future<String?> getApiKey() async {
    final p = await prefs;
    return p.getString('gemini_api_key');
  }

  Future<void> _initDefaultData() async {
    final p = await SharedPreferences.getInstance();
    final accStr = p.getString('accounts');
    if (accStr == null) {
      final defaultCash = {
        'id': 'default_cash',
        'name': 'Uang Tunai',
        'type': 'cash',
        'icon': '💵',
        'createdAt': DateTime.now().toIso8601String(),
      };
      await p.setString('accounts', jsonEncode([defaultCash]));
      await p.setString('transactions', jsonEncode([]));
    }
  }

  // ─── ACCOUNT OPERATIONS ──────────────────────────────────────────

  Future<int> insertAccount(Map<String, dynamic> account) async {
    final accounts = await getAccounts();
    accounts.add(account);
    await _saveAccounts(accounts);
    return 1;
  }

  Future<List<Map<String, dynamic>>> getAccounts() async {
    final p = await prefs;
    final str = p.getString('accounts');
    if (str == null) return [];
    
    final List<dynamic> decoded = jsonDecode(str);
    final accounts = decoded.cast<Map<String, dynamic>>().toList();
    // Sort by createdAt ascending
    accounts.sort((a, b) => (a['createdAt'] as String).compareTo(b['createdAt'] as String));
    return accounts;
  }

  Future<Map<String, dynamic>?> getAccountById(String id) async {
    final accounts = await getAccounts();
    try {
      return accounts.firstWhere((acc) => acc['id'] == id);
    } catch (e) {
      return null;
    }
  }

  Future<int> updateAccount(String id, Map<String, dynamic> account) async {
    final accounts = await getAccounts();
    final index = accounts.indexWhere((acc) => acc['id'] == id);
    if (index != -1) {
      accounts[index] = account;
      await _saveAccounts(accounts);
      return 1;
    }
    return 0;
  }

  Future<int> deleteAccount(String id) async {
    final accounts = await getAccounts();
    accounts.removeWhere((acc) => acc['id'] == id);
    await _saveAccounts(accounts);

    // Delete associated transactions
    final transactions = await _getAllTransactions();
    transactions.removeWhere((tx) => tx['accountId'] == id);
    await _saveTransactions(transactions);
    
    return 1;
  }

  Future<void> _saveAccounts(List<Map<String, dynamic>> accounts) async {
    final p = await prefs;
    await p.setString('accounts', jsonEncode(accounts));
  }

  // ─── TRANSACTION OPERATIONS ──────────────────────────────────────

  Future<List<Map<String, dynamic>>> _getAllTransactions() async {
    final p = await prefs;
    final str = p.getString('transactions');
    if (str == null) return [];
    
    final List<dynamic> decoded = jsonDecode(str);
    return decoded.cast<Map<String, dynamic>>().toList();
  }

  Future<void> _saveTransactions(List<Map<String, dynamic>> transactions) async {
    final p = await prefs;
    await p.setString('transactions', jsonEncode(transactions));
  }

  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final transactions = await _getAllTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);
    return 1;
  }

  Future<List<Map<String, dynamic>>> getTransactions({
    String? accountId,
    String? fundType,
    int? limit,
    int? offset,
  }) async {
    var transactions = await _getAllTransactions();

    // Filters
    if (accountId != null) {
      transactions = transactions.where((tx) => tx['accountId'] == accountId).toList();
    }
    if (fundType != null) {
      transactions = transactions.where((tx) => tx['fundType'] == fundType).toList();
    }

    // Sort by date DESC, createdAt DESC
    transactions.sort((a, b) {
      final dateCmp = (b['date'] as String).compareTo(a['date'] as String);
      if (dateCmp != 0) return dateCmp;
      return (b['createdAt'] as String).compareTo(a['createdAt'] as String);
    });

    // Pagination
    if (offset != null) {
      if (offset >= transactions.length) return [];
      transactions = transactions.sublist(offset);
    }
    if (limit != null) {
      if (limit < transactions.length) {
        transactions = transactions.sublist(0, limit);
      }
    }

    return transactions;
  }

  Future<int> deleteTransaction(String id) async {
    final transactions = await _getAllTransactions();
    transactions.removeWhere((tx) => tx['id'] == id);
    await _saveTransactions(transactions);
    return 1;
  }

  Future<int> updateTransaction(String id, Map<String, dynamic> transaction) async {
    final transactions = await _getAllTransactions();
    final index = transactions.indexWhere((tx) => tx['id'] == id);
    if (index != -1) {
      transactions[index] = transaction;
      await _saveTransactions(transactions);
      return 1;
    }
    return 0;
  }

  // ─── AGGREGATE QUERIES ───────────────────────────────────────────

  double _getSignedAmount(Map<String, dynamic> tx) {
    final amount = (tx['amount'] as num).toDouble();
    if (tx['transactionType'] == 'income') return amount;
    if (tx['transactionType'] == 'expense') return -amount;
    return 0;
  }

  Future<double> getAccountBalance(String accountId) async {
    final transactions = await _getAllTransactions();
    double balance = 0;
    for (final tx in transactions) {
      if (tx['accountId'] == accountId) {
        balance += _getSignedAmount(tx);
      }
    }
    return balance;
  }

  Future<double> getTotalPhysicalBalance() async {
    final transactions = await _getAllTransactions();
    double total = 0;
    for (final tx in transactions) {
      total += _getSignedAmount(tx);
    }
    return total;
  }

  Future<double> getTotalByFundType(String fundType) async {
    final transactions = await _getAllTransactions();
    double total = 0;
    for (final tx in transactions) {
      if (tx['fundType'] == fundType) {
        total += _getSignedAmount(tx);
      }
    }
    return total;
  }

  // ─── BACKUP & EXPORT ────────────────────────────────────────────

  Future<Map<String, dynamic>> exportAllData() async {
    final accounts = await getAccounts();
    final transactions = await _getAllTransactions();

    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'accounts': accounts,
      'transactions': transactions,
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final p = await prefs;
    
    final accounts = data['accounts'] as List<dynamic>? ?? [];
    final transactions = data['transactions'] as List<dynamic>? ?? [];

    await p.setString('accounts', jsonEncode(accounts));
    await p.setString('transactions', jsonEncode(transactions));
  }

  Future<void> close() async {
    // No-op for shared_preferences
  }
}
