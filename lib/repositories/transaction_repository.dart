import '../models/account.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';

/// Repository Pattern implementation for data access
class TransactionRepository {
  final DatabaseHelper _db;

  TransactionRepository({DatabaseHelper? db})
      : _db = db ?? DatabaseHelper();

  // ─── ACCOUNT METHODS ─────────────────────────────────────────────

  Future<List<Account>> getAllAccounts() async {
    final maps = await _db.getAccounts();
    return maps.map((m) => Account.fromMap(m)).toList();
  }

  Future<Account?> getAccountById(String id) async {
    final map = await _db.getAccountById(id);
    return map != null ? Account.fromMap(map) : null;
  }

  Future<void> addAccount(Account account) async {
    await _db.insertAccount(account.toMap());
  }

  Future<void> updateAccount(Account account) async {
    await _db.updateAccount(account.id, account.toMap());
  }

  Future<void> deleteAccount(String id) async {
    await _db.deleteAccount(id);
  }

  // ─── TRANSACTION METHODS ─────────────────────────────────────────

  Future<List<Transaction>> getTransactions({
    String? accountId,
    FundType? fundType,
    int? limit,
    int? offset,
  }) async {
    final maps = await _db.getTransactions(
      accountId: accountId,
      fundType: fundType?.name,
      limit: limit,
      offset: offset,
    );
    return maps.map((m) => Transaction.fromMap(m)).toList();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _db.insertTransaction(transaction.toMap());
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _db.updateTransaction(transaction.id, transaction.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
  }

  // ─── BALANCE METHODS ────────────────────────────────────────────

  Future<double> getAccountBalance(String accountId) async {
    return await _db.getAccountBalance(accountId);
  }

  /// Total of all physical money across all accounts
  Future<double> getTotalPhysicalBalance() async {
    return await _db.getTotalPhysicalBalance();
  }

  /// Total capital (modal) balance
  Future<double> getTotalModal() async {
    return await _db.getTotalByFundType('modal');
  }

  /// Total deposits (titipan/liabilities) balance
  Future<double> getTotalTitipan() async {
    return await _db.getTotalByFundType('titipan');
  }

  /// Net Worth = Total Physical Balance - Titipan
  Future<double> getNetWorth() async {
    final total = await getTotalPhysicalBalance();
    final titipan = await getTotalTitipan();
    return total - titipan;
  }

  // ─── BACKUP / EXPORT ────────────────────────────────────────────

  Future<Map<String, dynamic>> exportToJson() async {
    return await _db.exportAllData();
  }

  Future<void> importFromJson(Map<String, dynamic> data) async {
    await _db.importAllData(data);
  }

  // ─── SETTINGS & API KEY ─────────────────────────────────────────

  Future<void> saveApiKey(String key) async {
    await _db.saveApiKey(key);
  }

  Future<String?> getApiKey() async {
    return await _db.getApiKey();
  }
}
