import 'package:uuid/uuid.dart';

/// Fund classification types
enum FundType {
  pribadi,  // Personal - routine in/out
  modal,    // Capital - business capital tracking
  titipan,  // Deposit/Liability - other people's money
}

/// Transaction direction
enum TransactionType {
  income,   // Money in
  expense,  // Money out
}

class Transaction {
  final String id;
  final String accountId;
  final String description;
  final double amount;
  final TransactionType transactionType;
  final FundType fundType;
  final String? category;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    String? id,
    required this.accountId,
    required this.description,
    required this.amount,
    required this.transactionType,
    this.fundType = FundType.pribadi,
    this.category,
    DateTime? date,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        date = date ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  /// Whether this transaction adds to the physical balance
  bool get isIncome => transactionType == TransactionType.income;

  /// Whether this is liability money (doesn't count toward net worth)
  bool get isTitipan => fundType == FundType.titipan;

  /// Whether this is business capital
  bool get isModal => fundType == FundType.modal;

  /// Signed amount (positive for income, negative for expense)
  double get signedAmount =>
      isIncome ? amount.abs() : -amount.abs();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'description': description,
      'amount': amount,
      'transactionType': transactionType.name,
      'fundType': fundType.name,
      'category': category,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      accountId: map['accountId'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      transactionType: TransactionType.values.firstWhere(
        (e) => e.name == map['transactionType'],
        orElse: () => TransactionType.expense,
      ),
      fundType: FundType.values.firstWhere(
        (e) => e.name == map['fundType'],
        orElse: () => FundType.pribadi,
      ),
      category: map['category'] as String?,
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      Transaction.fromMap(json);
}
