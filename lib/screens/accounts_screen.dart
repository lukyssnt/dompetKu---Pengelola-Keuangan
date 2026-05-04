import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/account.dart';
import '../providers/finance_provider.dart';
import '../theme/neo_theme.dart';
import '../utils/helpers.dart';
import '../widgets/neo_widgets.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(builder: (ctx, finance, _) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            Text('KELOLA AKUN', style: NeoText.label.copyWith(letterSpacing: 3, fontSize: 13)),
            const Spacer(),
            NeoButton(label: '+ TAMBAH', onPressed: () => _showAddDialog(context, finance), color: NeoColors.neonGreen, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
          ]),
          const SizedBox(height: 16),

          if (finance.accounts.isEmpty)
            const NeoEmptyState(emoji: '🏦', title: 'Belum ada akun', subtitle: 'Tambah akun penyimpanan seperti Uang Tunai, Bank, atau E-Wallet')
          else
            ...finance.accounts.map((account) {
              final balance = finance.accountBalances[account.id] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NeoContainer(
                  color: NeoColors.white, shadowOffset: const Offset(5, 5), borderWidth: 3,
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(color: NeoColors.electricYellow, border: Border.all(color: NeoColors.black, width: 3)),
                        child: Center(child: Text(account.icon, style: const TextStyle(fontSize: 26))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(account.name, style: NeoText.heading3),
                        const SizedBox(height: 2),
                        NeoBadge(label: account.type, color: _typeColor(account.type)),
                      ])),
                      // Delete button (don't allow deleting default)
                      if (account.id != 'default_cash')
                        GestureDetector(
                          onTap: () => _confirmDelete(context, finance, account),
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: NeoColors.coral, border: Border.all(color: NeoColors.black, width: 2)),
                            child: const Icon(Icons.delete_outline, size: 20, color: NeoColors.black),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 14),
                    Container(height: 2, color: NeoColors.black),
                    const SizedBox(height: 14),
                    Row(children: [
                      Text('SALDO', style: NeoText.label.copyWith(fontSize: 10, letterSpacing: 2)),
                      const Spacer(),
                      Text(formatRupiah(balance), style: NeoText.moneyMedium.copyWith(
                        fontSize: 22, color: balance >= 0 ? NeoColors.black : NeoColors.expense,
                      )),
                    ]),
                  ]),
                ),
              );
            }),
          const SizedBox(height: 80),
        ]),
      );
    });
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'bank': return NeoColors.skyBlue;
      case 'ewallet': return NeoColors.neonGreen;
      case 'cash': return NeoColors.electricYellow;
      default: return NeoColors.lightGray;
    }
  }

  void _showAddDialog(BuildContext context, FinanceProvider finance) {
    final nameCtrl = TextEditingController();
    String selectedType = 'cash';
    String selectedIcon = '💰';

    final types = {'cash': '💵 Uang Tunai', 'bank': '🏦 Bank', 'ewallet': '📱 E-Wallet'};
    final icons = ['💰', '💵', '🏦', '📱', '💳', '🪙', '💎', '🏧'];

    showDialog(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setDialogState) {
        return AlertDialog(
          title: Text('TAMBAH AKUN BARU', style: NeoText.heading3),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('NAMA AKUN', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
            const SizedBox(height: 6),
            TextField(controller: nameCtrl, style: NeoText.body.copyWith(fontSize: 15), decoration: const InputDecoration(hintText: 'Contoh: Bank BCA')),
            const SizedBox(height: 16),
            Text('JENIS', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: types.entries.map((e) => NeoChip(
              label: e.value, isSelected: selectedType == e.key,
              selectedColor: _typeColor2(e.key),
              onTap: () => setDialogState(() { selectedType = e.key; selectedIcon = e.key == 'cash' ? '💵' : e.key == 'bank' ? '🏦' : '📱'; }),
            )).toList()),
            const SizedBox(height: 16),
            Text('IKON', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: icons.map((icon) => GestureDetector(
              onTap: () => setDialogState(() => selectedIcon = icon),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: selectedIcon == icon ? NeoColors.electricYellow : NeoColors.white,
                  border: Border.all(color: NeoColors.black, width: selectedIcon == icon ? 3 : 2),
                ),
                child: Center(child: Text(icon, style: const TextStyle(fontSize: 22))),
              ),
            )).toList()),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL')),
            NeoButton(label: 'SIMPAN', color: NeoColors.neonGreen, onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final account = Account(name: nameCtrl.text.trim(), type: selectedType, icon: selectedIcon);
              finance.addAccount(account);
              Navigator.pop(ctx);
            }),
          ],
        );
      });
    });
  }

  Color _typeColor2(String type) {
    switch (type) {
      case 'bank': return NeoColors.skyBlue;
      case 'ewallet': return NeoColors.neonGreen;
      default: return NeoColors.electricYellow;
    }
  }

  void _confirmDelete(BuildContext context, FinanceProvider finance, Account account) {
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text('HAPUS AKUN?', style: NeoText.heading3),
        content: Text('Akun "${account.name}" dan semua transaksinya akan dihapus permanen.', style: NeoText.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL')),
          NeoButton(label: 'HAPUS', color: NeoColors.coral, onPressed: () {
            finance.deleteAccount(account.id);
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }
}
