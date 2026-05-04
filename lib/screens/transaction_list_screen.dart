import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/finance_provider.dart';
import '../theme/neo_theme.dart';
import '../utils/helpers.dart';
import '../widgets/neo_widgets.dart';

/// ══════════════════════════════════════════════════════════════════
/// TRANSACTION LIST SCREEN
/// ══════════════════════════════════════════════════════════════════
/// Shows all transactions with filter chips for fund types and
/// accounts. Supports swipe-to-delete.
/// ══════════════════════════════════════════════════════════════════

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  String? _selectedFundType;
  String? _selectedAccountId;

  List<Transaction> _getFilteredTransactions(FinanceProvider finance) {
    var list = finance.transactions;

    if (_selectedFundType != null) {
      list = list.where((t) => t.fundType.name == _selectedFundType).toList();
    }

    if (_selectedAccountId != null) {
      list = list.where((t) => t.accountId == _selectedAccountId).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(
      builder: (context, finance, _) {
        final filteredTx = _getFilteredTransactions(finance);

        return Column(
          children: [
            // ─── FILTER BAR ────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: NeoColors.white,
                border: Border(
                  bottom: BorderSide(color: NeoColors.black, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FILTER', style: NeoText.label.copyWith(
                    letterSpacing: 2, fontSize: 11,
                  )),
                  const SizedBox(height: 8),

                  // Fund type filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        NeoChip(
                          label: 'Semua',
                          isSelected: _selectedFundType == null,
                          onTap: () => setState(() => _selectedFundType = null),
                        ),
                        const SizedBox(width: 8),
                        NeoChip(
                          label: 'Pribadi',
                          isSelected: _selectedFundType == 'pribadi',
                          selectedColor: NeoColors.skyBlue,
                          onTap: () => setState(() {
                            _selectedFundType =
                                _selectedFundType == 'pribadi' ? null : 'pribadi';
                          }),
                        ),
                        const SizedBox(width: 8),
                        NeoChip(
                          label: 'Modal',
                          isSelected: _selectedFundType == 'modal',
                          selectedColor: NeoColors.electricYellow,
                          onTap: () => setState(() {
                            _selectedFundType =
                                _selectedFundType == 'modal' ? null : 'modal';
                          }),
                        ),
                        const SizedBox(width: 8),
                        NeoChip(
                          label: 'Titipan',
                          isSelected: _selectedFundType == 'titipan',
                          selectedColor: NeoColors.hotPink,
                          onTap: () => setState(() {
                            _selectedFundType =
                                _selectedFundType == 'titipan' ? null : 'titipan';
                          }),
                        ),
                      ],
                    ),
                  ),

                  // Account filter if any accounts
                  if (finance.accounts.length > 1) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          NeoChip(
                            label: 'Semua Akun',
                            isSelected: _selectedAccountId == null,
                            selectedColor: NeoColors.neonGreen,
                            icon: Icons.account_balance_wallet,
                            onTap: () =>
                                setState(() => _selectedAccountId = null),
                          ),
                          ...finance.accounts.map((account) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: NeoChip(
                                label: account.name,
                                isSelected:
                                    _selectedAccountId == account.id,
                                selectedColor: NeoColors.neonGreen,
                                onTap: () => setState(() {
                                  _selectedAccountId =
                                      _selectedAccountId == account.id
                                          ? null
                                          : account.id;
                                }),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ─── SUMMARY BAR ──────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: NeoColors.lightGray,
              child: Row(
                children: [
                  Text(
                    '${filteredTx.length} transaksi',
                    style: NeoText.bodyBold.copyWith(fontSize: 12),
                  ),
                  const Spacer(),
                  // Show net of filtered transactions
                  Builder(builder: (context) {
                    final net = filteredTx.fold<double>(
                        0, (sum, tx) => sum + tx.signedAmount);
                    return Text(
                      'Net: ${formatRupiah(net, showSign: true)}',
                      style: NeoText.moneyTiny.copyWith(
                        color: net >= 0
                            ? const Color(0xFF00C853)
                            : NeoColors.expense,
                      ),
                    );
                  }),
                ],
              ),
            ),

            // ─── TRANSACTION LIST ─────────────────────────
            Expanded(
              child: filteredTx.isEmpty
                  ? const NeoEmptyState(
                      emoji: '🔍',
                      title: 'Tidak ada transaksi',
                      subtitle: 'Coba ubah filter atau tambah transaksi baru',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredTx.length,
                      itemBuilder: (context, index) {
                        final tx = filteredTx[index];
                        return _TransactionCard(
                          transaction: tx,
                          accountName: finance.accounts
                              .where((a) => a.id == tx.accountId)
                              .map((a) => a.name)
                              .firstOrNull ?? 'Unknown',
                          onDismiss: () {
                            finance.deleteTransaction(tx.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Transaksi dihapus',
                                  style: NeoText.bodyBold.copyWith(
                                    color: NeoColors.white,
                                  ),
                                ),
                                backgroundColor: NeoColors.black,
                                behavior: SnackBarBehavior.floating,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// TRANSACTION CARD
// ═══════════════════════════════════════════════════════════════════

class _TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final String accountName;
  final VoidCallback onDismiss;

  const _TransactionCard({
    required this.transaction,
    required this.accountName,
    required this.onDismiss,
  });

  Color _getFundTypeColor() {
    switch (transaction.fundType) {
      case FundType.modal:
        return NeoColors.modalBg;
      case FundType.titipan:
        return NeoColors.titipanBg;
      case FundType.pribadi:
      default:
        return NeoColors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: Key(transaction.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDismiss(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: NeoColors.expense,
            border: Border.all(color: NeoColors.black, width: 3),
          ),
          child: const Icon(Icons.delete_forever,
              color: NeoColors.white, size: 28),
        ),
        child: NeoContainer(
          color: _getFundTypeColor(),
          shadowOffset: const Offset(4, 4),
          borderWidth: 3,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: description + amount
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isIncome
                          ? NeoColors.income.withOpacity(0.15)
                          : NeoColors.expense.withOpacity(0.15),
                      border: Border.all(color: NeoColors.black, width: 2),
                    ),
                    child: Center(
                      child: Icon(
                        isIncome
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        color: isIncome
                            ? const Color(0xFF00C853)
                            : NeoColors.expense,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Description & meta
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.description,
                          style: NeoText.bodyBold.copyWith(fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              accountName,
                              style: NeoText.label.copyWith(fontSize: 10),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '•',
                              style: NeoText.label.copyWith(fontSize: 10),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatRelativeDate(transaction.date),
                              style: NeoText.label.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isIncome ? '+' : '-'}${formatRupiah(transaction.amount)}',
                        style: NeoText.moneySmall.copyWith(
                          color: isIncome
                              ? const Color(0xFF00C853)
                              : NeoColors.expense,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (transaction.fundType != FundType.pribadi)
                        NeoBadge(
                          label: transaction.fundType == FundType.modal
                              ? 'Modal'
                              : 'Titipan',
                          color: transaction.fundType == FundType.modal
                              ? NeoColors.modalBg
                              : NeoColors.titipanBg,
                        ),
                    ],
                  ),
                ],
              ),

              // Category if present
              if (transaction.category != null &&
                  transaction.category!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: NeoColors.lightGray,
                    border: Border.all(color: NeoColors.black, width: 1.5),
                  ),
                  child: Text(
                    transaction.category!,
                    style: NeoText.label.copyWith(fontSize: 10),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
