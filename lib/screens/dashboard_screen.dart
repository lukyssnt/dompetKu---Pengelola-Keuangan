import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../theme/neo_theme.dart';
import '../utils/helpers.dart';
import '../widgets/neo_widgets.dart';

/// ══════════════════════════════════════════════════════════════════
/// DASHBOARD SCREEN — The Main Financial Overview
/// ══════════════════════════════════════════════════════════════════
/// Displays Net Worth in giant text, plus visual blocks for
/// Physical Balance, Modal, and Titipan.
/// ══════════════════════════════════════════════════════════════════

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(
      builder: (context, finance, _) {
        if (finance.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: NeoColors.black,
              strokeWidth: 4,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => finance.refreshAll(),
          color: NeoColors.black,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── GREETING HEADER ───────────────────────
                Text('KEKAYAAN BERSIH', style: NeoText.label.copyWith(
                  letterSpacing: 3,
                  fontSize: 13,
                )),
                const SizedBox(height: 4),

                // ─── NET WORTH — GIANT TEXT ────────────────
                _buildNetWorthCard(finance),
                const SizedBox(height: 20),

                // ─── FINANCIAL BREAKDOWN BLOCKS ───────────
                _buildBreakdownSection(finance),
                const SizedBox(height: 24),

                // ─── ACCOUNT CARDS ────────────────────────
                _buildAccountsSection(context, finance),
                const SizedBox(height: 24),

                // ─── RECENT TRANSACTIONS ──────────────────
                _buildRecentTransactions(context, finance),
                const SizedBox(height: 80), // FAB clearance
              ],
            ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // NET WORTH CARD
  // ═══════════════════════════════════════════════════════════════
  Widget _buildNetWorthCard(FinanceProvider finance) {
    return NeoContainer(
      color: NeoColors.netWorthBg,
      shadowOffset: NeoShadow.large,
      borderWidth: 4,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: NeoColors.black,
                  border: Border.all(color: NeoColors.black, width: 2),
                ),
                child: Text(
                  'NET WORTH',
                  style: NeoText.label.copyWith(
                    color: NeoColors.neonGreen,
                    fontSize: 11,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Spacer(),
              const Text('📊', style: TextStyle(fontSize: 28)),
            ],
          ),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(finance.netWorth),
              style: NeoText.moneyLarge.copyWith(
                fontSize: 48,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            color: NeoColors.black,
          ),
          const SizedBox(height: 8),
          Text(
            'Total semua saldo dikurangi uang titipan',
            style: NeoText.body.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // FINANCIAL BREAKDOWN BLOCKS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildBreakdownSection(FinanceProvider finance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('RINCIAN KEUANGAN', style: NeoText.label.copyWith(
          letterSpacing: 3,
          fontSize: 13,
        )),
        const SizedBox(height: 12),

        // Total Physical Balance
        _BreakdownBlock(
          title: 'TOTAL SALDO FISIK',
          amount: finance.totalPhysicalBalance,
          color: NeoColors.physicalBg,
          emoji: '🏦',
          description: 'Total uang di semua akun',
        ),
        const SizedBox(height: 12),

        // Two columns: Modal & Titipan
        Row(
          children: [
            Expanded(
              child: _BreakdownBlock(
                title: 'UANG MODAL',
                amount: finance.totalModal,
                color: NeoColors.modalBg,
                emoji: '💼',
                description: 'Modal usaha',
                compact: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BreakdownBlock(
                title: 'UANG TITIPAN',
                amount: finance.totalTitipan,
                color: NeoColors.titipanBg,
                emoji: '🤝',
                description: 'Uang orang lain',
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ACCOUNTS LIST
  // ═══════════════════════════════════════════════════════════════
  Widget _buildAccountsSection(BuildContext context, FinanceProvider finance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('AKUN SAYA', style: NeoText.label.copyWith(
              letterSpacing: 3,
              fontSize: 13,
            )),
            const Spacer(),
            Text(
              '${finance.accounts.length} akun',
              style: NeoText.body.copyWith(
                color: NeoColors.mediumGray,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (finance.accounts.isEmpty)
          const NeoEmptyState(
            emoji: '🏦',
            title: 'Belum ada akun',
            subtitle: 'Tambah akun pertamamu dari tab Akun',
          )
        else
          ...finance.accounts.map((account) {
            final balance = finance.accountBalances[account.id] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NeoContainer(
                color: NeoColors.white,
                shadowOffset: const Offset(4, 4),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: NeoColors.electricYellow,
                        border: Border.all(
                            color: NeoColors.black, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          account.icon,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.name,
                            style: NeoText.bodyBold.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            account.type.toUpperCase(),
                            style: NeoText.label.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(balance),
                      style: NeoText.moneySmall.copyWith(
                        color: balance >= 0
                            ? NeoColors.black
                            : NeoColors.expense,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // RECENT TRANSACTIONS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildRecentTransactions(
      BuildContext context, FinanceProvider finance) {
    final recentTx = finance.transactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('TRANSAKSI TERBARU', style: NeoText.label.copyWith(
              letterSpacing: 3,
              fontSize: 13,
            )),
            const Spacer(),
            if (finance.transactions.isNotEmpty)
              GestureDetector(
                onTap: () {
                  // Navigate to full transaction list handled by parent
                },
                child: Text(
                  'Lihat Semua →',
                  style: NeoText.bodyBold.copyWith(
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                    decorationThickness: 2,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (recentTx.isEmpty)
          const NeoEmptyState(
            emoji: '📝',
            title: 'Belum ada transaksi',
            subtitle: 'Tekan tombol + untuk mencatat transaksi pertama',
          )
        else
          ...recentTx.map((tx) {
            final isIncome = tx.isIncome;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: NeoContainer(
                color: NeoColors.white,
                shadowOffset: const Offset(3, 3),
                borderWidth: 2,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Direction indicator
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isIncome
                            ? NeoColors.income.withOpacity(0.2)
                            : NeoColors.expense.withOpacity(0.2),
                        border: Border.all(color: NeoColors.black, width: 2),
                      ),
                      child: Center(
                        child: Icon(
                          isIncome
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          size: 20,
                          color: isIncome
                              ? const Color(0xFF00C853)
                              : NeoColors.expense,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tx.description,
                                  style: NeoText.bodyBold.copyWith(fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (tx.isModal)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: NeoBadge(
                                    label: 'Modal',
                                    color: NeoColors.modalBg,
                                  ),
                                ),
                              if (tx.isTitipan)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: NeoBadge(
                                    label: 'Titipan',
                                    color: NeoColors.titipanBg,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatRelativeDate(tx.date),
                            style: NeoText.label.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Amount
                    Text(
                      formatRupiah(tx.amount, showSign: true),
                      style: NeoText.moneyTiny.copyWith(
                        color: isIncome
                            ? const Color(0xFF00C853)
                            : NeoColors.expense,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// BREAKDOWN BLOCK WIDGET
// ═══════════════════════════════════════════════════════════════════

class _BreakdownBlock extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final String emoji;
  final String description;
  final bool compact;

  const _BreakdownBlock({
    required this.title,
    required this.amount,
    required this.color,
    required this.emoji,
    required this.description,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      color: color,
      shadowOffset: const Offset(4, 4),
      borderWidth: 3,
      padding: EdgeInsets.all(compact ? 14 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: TextStyle(fontSize: compact ? 20 : 24)),
              const Spacer(),
              if (!compact)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: NeoColors.white.withOpacity(0.7),
                    border: Border.all(color: NeoColors.black, width: 2),
                  ),
                  child: Text(
                    title,
                    style: NeoText.label.copyWith(
                      fontSize: 9,
                      color: NeoColors.black,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: compact ? 10 : 12),
          if (compact)
            Text(
              title,
              style: NeoText.label.copyWith(
                fontSize: 9,
                color: NeoColors.black,
                letterSpacing: 1.5,
              ),
            ),
          if (compact) const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: compact
                  ? NeoText.moneySmall.copyWith(fontSize: 18)
                  : NeoText.moneyMedium,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: NeoText.body.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}
