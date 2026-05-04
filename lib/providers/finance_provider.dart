import 'package:flutter/foundation.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Central state management provider for the finance app.
/// Synchronizes balances across screens in real-time.
class FinanceProvider extends ChangeNotifier {
  final TransactionRepository _repo;

  // ─── STATE ────────────────────────────────────────────────────────
  List<Account> _accounts = [];
  List<Transaction> _transactions = [];
  Map<String, double> _accountBalances = {};

  double _totalPhysicalBalance = 0;
  double _totalModal = 0;
  double _totalTitipan = 0;
  double _netWorth = 0;

  String? _geminiApiKey;

  bool _isLoading = false;
  String? _error;

  // ─── GETTERS ──────────────────────────────────────────────────────
  List<Account> get accounts => _accounts;
  List<Transaction> get transactions => _transactions;
  Map<String, double> get accountBalances => _accountBalances;

  double get totalPhysicalBalance => _totalPhysicalBalance;
  double get totalModal => _totalModal;
  double get totalTitipan => _totalTitipan;
  double get netWorth => _netWorth;
  String? get geminiApiKey => _geminiApiKey;

  bool get isLoading => _isLoading;
  String? get error => _error;

  FinanceProvider({TransactionRepository? repository})
      : _repo = repository ?? TransactionRepository();

  // ─── INITIALIZATION ──────────────────────────────────────────────

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await refreshAll();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh all data from the database
  Future<void> refreshAll() async {
    await Future.wait([
      _loadAccounts(),
      _loadTransactions(),
      _loadBalances(),
    ]);
    notifyListeners();
  }

  Future<void> _loadAccounts() async {
    _accounts = await _repo.getAllAccounts();
  }

  Future<void> _loadTransactions() async {
    _transactions = await _repo.getTransactions(limit: 100);
  }

  Future<void> _loadBalances() async {
    _totalPhysicalBalance = await _repo.getTotalPhysicalBalance();
    _totalModal = await _repo.getTotalModal();
    _totalTitipan = await _repo.getTotalTitipan();
    _netWorth = await _repo.getNetWorth();

    // Load API Key
    _geminiApiKey = await _repo.getApiKey();

    // Load individual account balances
    _accountBalances = {};
    for (final account in _accounts) {
      _accountBalances[account.id] =
          await _repo.getAccountBalance(account.id);
    }
  }

  // ─── ACCOUNT ACTIONS ─────────────────────────────────────────────

  Future<void> addAccount(Account account) async {
    await _repo.addAccount(account);
    await refreshAll();
  }

  Future<void> updateAccount(Account account) async {
    await _repo.updateAccount(account);
    await refreshAll();
  }

  Future<void> deleteAccount(String id) async {
    await _repo.deleteAccount(id);
    await refreshAll();
  }

  // ─── TRANSACTION ACTIONS ──────────────────────────────────────────

  Future<void> addTransaction(Transaction transaction) async {
    await _repo.addTransaction(transaction);
    await refreshAll();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    await refreshAll();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _repo.updateTransaction(transaction);
    await refreshAll();
  }

  /// Get transactions filtered by account
  Future<List<Transaction>> getTransactionsByAccount(String accountId) async {
    return await _repo.getTransactions(accountId: accountId);
  }

  /// Get transactions filtered by fund type
  Future<List<Transaction>> getTransactionsByFundType(
      FundType fundType) async {
    return await _repo.getTransactions(fundType: fundType);
  }

  // ─── BACKUP ──────────────────────────────────────────────────────

  Future<Map<String, dynamic>> exportData() async {
    return await _repo.exportToJson();
  }

  Future<void> importData(Map<String, dynamic> data) async {
    await _repo.importFromJson(data);
    await refreshAll();
  }

  // ─── SETTINGS ────────────────────────────────────────────────────
  
  Future<void> saveApiKey(String key) async {
    await _repo.saveApiKey(key);
    _geminiApiKey = key;
    notifyListeners();
  }
}
