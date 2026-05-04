import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../services/backup_service.dart';
import '../theme/neo_theme.dart';
import '../widgets/neo_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackupService _backup = BackupService();
  bool _exporting = false;
  bool _sharing = false;

  Future<void> _exportToFile() async {
    setState(() => _exporting = true);
    try {
      final path = await _backup.exportToJsonFile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Backup disimpan: $path', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
          backgroundColor: NeoColors.black,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          duration: const Duration(seconds: 4),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
          backgroundColor: NeoColors.expense,
        ));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _shareBackup() async {
    setState(() => _sharing = true);
    try {
      await _backup.exportAndShare();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
          backgroundColor: NeoColors.expense,
        ));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _previewJson() async {
    final preview = await _backup.getExportPreview();
    if (!mounted) return;
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text('PREVIEW JSON', style: NeoText.heading3),
        content: SizedBox(
          width: double.maxFinite, height: 400,
          child: SingleChildScrollView(child: NeoContainer(
            color: NeoColors.lightGray, shadowOffset: Offset.zero, borderWidth: 2,
            padding: const EdgeInsets.all(12),
            child: SelectableText(preview, style: NeoText.moneyTiny.copyWith(fontSize: 11)),
          )),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('TUTUP'))],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PENGATURAN', style: NeoText.label.copyWith(letterSpacing: 3, fontSize: 13)),
        const SizedBox(height: 16),

        // Backup section
        NeoContainer(color: NeoColors.skyBlue, shadowOffset: const Offset(5, 5), padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('💾', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text('BACKUP DATA', style: NeoText.heading3),
            ]),
            const SizedBox(height: 8),
            Text('Konversi data SQLite ke format JSON untuk diunggah ke Google Drive atau penyimpanan cloud lainnya.', style: NeoText.body.copyWith(fontSize: 12)),
            const SizedBox(height: 16),
            NeoButton(label: '📁 SIMPAN KE FILE', onPressed: _exportToFile, isExpanded: true, isLoading: _exporting, color: NeoColors.white),
            const SizedBox(height: 10),
            NeoButton(label: '📤 BAGIKAN BACKUP', onPressed: _shareBackup, isExpanded: true, isLoading: _sharing, color: NeoColors.electricYellow),
            const SizedBox(height: 10),
            NeoButton(label: '👁️ PREVIEW JSON', onPressed: _previewJson, isExpanded: true, color: NeoColors.neonGreen),
          ]),
        ),
        // AI Settings
        NeoContainer(color: NeoColors.peach, shadowOffset: const Offset(4, 4), padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('🤖', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text('KECERDASAN BUATAN', style: NeoText.heading3),
            ]),
            const SizedBox(height: 8),
            Text('Masukkan Gemini API Key untuk mengaktifkan fitur scan struk dan input suara.', style: NeoText.body.copyWith(fontSize: 12)),
            const SizedBox(height: 12),
            Consumer<FinanceProvider>(builder: (ctx, f, _) {
              final isKeySet = f.geminiApiKey != null && f.geminiApiKey!.isNotEmpty;
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isKeySet ? NeoColors.neonGreen : NeoColors.expense,
                          border: Border.all(color: NeoColors.black, width: 2),
                        ),
                        child: Text(
                          isKeySet ? 'TERHUBUNG' : 'BELUM DIATUR',
                          style: NeoText.label.copyWith(color: NeoColors.black, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NeoButton(
                    label: isKeySet ? 'UBAH API KEY' : 'PASANG API KEY',
                    onPressed: () => _showApiKeyDialog(context, f),
                    isExpanded: true,
                    color: NeoColors.white,
                  ),
                ],
              );
            }),
          ]),
        ),
        const SizedBox(height: 20),

        // App info
        NeoContainer(color: NeoColors.white, shadowOffset: const Offset(4, 4), padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TENTANG APLIKASI', style: NeoText.heading3),
            const SizedBox(height: 12),
            const _InfoRow(label: 'Nama', value: 'Dompet App'),
            const _InfoRow(label: 'Versi', value: '1.0.0'),
            const _InfoRow(label: 'Desain', value: 'Neo-Brutalism'),
            const _InfoRow(label: 'Database', value: 'SQLite (sqflite)'),
            const _InfoRow(label: 'State', value: 'Provider'),
            const SizedBox(height: 12),
            Consumer<FinanceProvider>(builder: (_, f, __) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(height: 2, color: NeoColors.black),
                const SizedBox(height: 12),
                _InfoRow(label: 'Total Akun', value: '${f.accounts.length}'),
                _InfoRow(label: 'Total Transaksi', value: '${f.transactions.length}'),
              ]);
            }),
          ]),
        ),
        const SizedBox(height: 80),
      ]),
    );
  }

  void _showApiKeyDialog(BuildContext context, FinanceProvider finance) {
    final ctrl = TextEditingController(text: finance.geminiApiKey);
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text('GEMINI API KEY', style: NeoText.heading3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dapatkan secara gratis dari Google AI Studio.', style: NeoText.body.copyWith(fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              style: NeoText.body.copyWith(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Mulai dengan AIzaSy...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL')),
          NeoButton(
            label: 'SIMPAN',
            color: NeoColors.neonGreen,
            onPressed: () {
              finance.saveApiKey(ctrl.text.trim());
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('API Key Tersimpan! ✅', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
                backgroundColor: NeoColors.black,
              ));
            },
          ),
        ],
      );
    });
  }
}

class _InfoRow extends StatelessWidget {
  final String label; final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label, style: NeoText.body.copyWith(color: NeoColors.mediumGray)),
        const Spacer(),
        Text(value, style: NeoText.bodyBold),
      ]));
  }
}
