import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/account.dart';
import '../models/transaction.dart';
import '../providers/finance_provider.dart';
import '../services/ai_service.dart';
import '../theme/neo_theme.dart';
import '../widgets/neo_widgets.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _catCtrl = TextEditingController();

  TransactionType _txType = TransactionType.expense;
  FundType _fundType = FundType.pribadi;
  String? _accountId;
  DateTime _date = DateTime.now();
  bool _submitting = false;

  // AI State
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isProcessingAI = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final f = Provider.of<FinanceProvider>(context, listen: false);
      if (f.accounts.isNotEmpty) setState(() => _accountId = f.accounts.first.id);
    });
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    _catCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _accountId == null) return;
    setState(() => _submitting = true);
    try {
      final amt = double.parse(_amountCtrl.text.replaceAll('.', '').replaceAll(',', '.'));
      final tx = Transaction(
        accountId: _accountId!,
        description: _descCtrl.text.trim(),
        amount: amt,
        transactionType: _txType,
        fundType: _fundType,
        category: _catCtrl.text.trim().isNotEmpty ? _catCtrl.text.trim() : null,
        date: _date,
      );
      await Provider.of<FinanceProvider>(context, listen: false).addTransaction(tx);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Transaksi ditambahkan! ✅', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
          backgroundColor: NeoColors.black,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e', style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
        backgroundColor: NeoColors.expense,
      ));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: _date,
      firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  // ─── AI LOGIC ──────────────────────────────────────────────────

  Future<void> _processAiResult(Map<String, dynamic> data) async {
    setState(() {
      if (data['amount'] != null) {
        _amountCtrl.text = data['amount'].toString().replaceAll('.0', '');
      }
      if (data['description'] != null) {
        _descCtrl.text = data['description'].toString();
      }
      if (data['category'] != null) {
        _catCtrl.text = data['category'].toString();
      }
      if (data['transactionType'] == 'income') {
        _txType = TransactionType.income;
      } else {
        _txType = TransactionType.expense;
      }
      _isProcessingAI = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Form otomatis terisi oleh AI! 🪄', style: NeoText.bodyBold.copyWith(color: NeoColors.black)),
      backgroundColor: NeoColors.neonGreen,
    ));
  }

  void _showAiError(String msg) {
    setState(() => _isProcessingAI = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: NeoText.bodyBold.copyWith(color: NeoColors.white)),
      backgroundColor: NeoColors.expense,
    ));
  }

  Future<void> _listenVoice() async {
    final apiKey = Provider.of<FinanceProvider>(context, listen: false).geminiApiKey;
    if (apiKey == null || apiKey.isEmpty) {
      _showAiError('API Key belum diatur di Pengaturan');
      return;
    }

    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
          }
        },
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) async {
            if (result.finalResult) {
              setState(() {
                _isListening = false;
                _isProcessingAI = true;
              });
              try {
                final ai = AiService(apiKey: apiKey);
                final data = await ai.parseVoiceInput(result.recognizedWords);
                await _processAiResult(data);
              } catch (e) {
                _showAiError('Gagal memproses suara: $e');
              }
            }
          },
          localeId: 'id_ID', // Force Indonesian
        );
      } else {
        _showAiError('Mic tidak tersedia');
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _scanReceipt() async {
    final apiKey = Provider.of<FinanceProvider>(context, listen: false).geminiApiKey;
    if (apiKey == null || apiKey.isEmpty) {
      _showAiError('API Key belum diatur di Pengaturan');
      return;
    }

    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    
    if (file != null) {
      setState(() => _isProcessingAI = true);
      try {
        final bytes = await file.readAsBytes();
        final ai = AiService(apiKey: apiKey);
        
        // guess mime from extension roughly
        String mime = 'image/jpeg';
        if (file.path.toLowerCase().endsWith('.png')) mime = 'image/png';
        
        final data = await ai.parseReceiptImage(bytes, mime);
        await _processAiResult(data);
      } catch (e) {
        _showAiError('Gagal memproses gambar: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TAMBAH TRANSAKSI'),
        leading: IconButton(icon: const Icon(Icons.close, size: 28), onPressed: () => Navigator.pop(context)),
      ),
      body: Consumer<FinanceProvider>(builder: (ctx, finance, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // AI BUTTONS
              if (_isProcessingAI)
                NeoContainer(
                  color: NeoColors.peach,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: NeoColors.black),
                        const SizedBox(height: 12),
                        Text('AI SEDANG BERPIKIR...', style: NeoText.bodyBold),
                      ],
                    ),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _listenVoice,
                        child: NeoContainer(
                          color: _isListening ? NeoColors.coral : NeoColors.neonGreen,
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            children: [
                              Icon(_isListening ? Icons.mic : Icons.mic_none, size: 40),
                              const SizedBox(height: 8),
                              Text(_isListening ? 'MENDENGARKAN...' : '🎙️ NGOMONG', style: NeoText.bodyBold.copyWith(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _scanReceipt,
                        child: NeoContainer(
                          color: NeoColors.electricYellow,
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            children: [
                              const Icon(Icons.document_scanner, size: 40),
                              const SizedBox(height: 8),
                              Text('📸 SCAN STRUK', style: NeoText.bodyBold.copyWith(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),
              Container(height: 3, color: NeoColors.black),
              const SizedBox(height: 24),

              // TYPE TOGGLE
              Text('JENIS TRANSAKSI', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _TypeBtn(label: 'PENGELUARAN', icon: Icons.arrow_upward_rounded, selected: _txType == TransactionType.expense, color: NeoColors.coral, onTap: () => setState(() => _txType = TransactionType.expense))),
                const SizedBox(width: 12),
                Expanded(child: _TypeBtn(label: 'PEMASUKAN', icon: Icons.arrow_downward_rounded, selected: _txType == TransactionType.income, color: NeoColors.neonGreen, onTap: () => setState(() => _txType = TransactionType.income))),
              ]),
              const SizedBox(height: 24),

              // AMOUNT
              Text('JUMLAH (Rp)', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              NeoContainer(
                color: _txType == TransactionType.income ? NeoColors.neonGreen.withOpacity(0.15) : NeoColors.coral.withOpacity(0.15),
                borderWidth: 4, shadowOffset: const Offset(5, 5),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextFormField(
                  controller: _amountCtrl, keyboardType: TextInputType.number,
                  style: NeoText.moneyMedium.copyWith(fontSize: 32),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: InputDecoration(
                    hintText: '0', hintStyle: NeoText.moneyMedium.copyWith(fontSize: 32, color: NeoColors.mediumGray.withOpacity(0.4)),
                    border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                    prefixText: 'Rp ', prefixStyle: NeoText.moneyMedium.copyWith(fontSize: 24, color: NeoColors.mediumGray),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Masukkan jumlah';
                    final p = double.tryParse(v.replaceAll('.', '').replaceAll(',', '.'));
                    if (p == null || p <= 0) return 'Jumlah tidak valid';
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24),

              // DESCRIPTION
              Text('DESKRIPSI', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl, style: NeoText.body.copyWith(fontSize: 15),
                decoration: const InputDecoration(hintText: 'Contoh: Belanja bulanan'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Masukkan deskripsi' : null,
              ),
              const SizedBox(height: 24),

              // ACCOUNT
              Text('AKUN', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              if (finance.accounts.isEmpty)
                NeoContainer(color: NeoColors.coral.withOpacity(0.15), child: Text('⚠️ Tambah akun terlebih dahulu.', style: NeoText.body))
              else
                Wrap(spacing: 8, runSpacing: 8, children: finance.accounts.map((a) => NeoChip(
                  label: '${a.icon} ${a.name}', isSelected: _accountId == a.id,
                  selectedColor: NeoColors.neonGreen, onTap: () => setState(() => _accountId = a.id),
                )).toList()),
              const SizedBox(height: 24),

              // FUND TYPE
              Text('KLASIFIKASI DANA', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 4),
              Text('Tandai jika termasuk uang modal atau titipan', style: NeoText.body.copyWith(fontSize: 11, color: NeoColors.mediumGray)),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 8, children: [
                NeoToggle(label: 'Dana Pribadi', value: _fundType == FundType.pribadi, activeColor: NeoColors.skyBlue, onChanged: (_) => setState(() => _fundType = FundType.pribadi)),
                NeoToggle(label: 'Uang Modal', value: _fundType == FundType.modal, activeColor: NeoColors.electricYellow, onChanged: (_) => setState(() => _fundType = FundType.modal)),
                NeoToggle(label: 'Uang Titipan', value: _fundType == FundType.titipan, activeColor: NeoColors.hotPink, onChanged: (_) => setState(() => _fundType = FundType.titipan)),
              ]),
              if (_fundType == FundType.titipan) ...[
                const SizedBox(height: 10),
                NeoContainer(color: NeoColors.hotPink.withOpacity(0.2), borderWidth: 2, shadowOffset: Offset.zero, padding: const EdgeInsets.all(12),
                  child: Row(children: [const Text('⚠️', style: TextStyle(fontSize: 20)), const SizedBox(width: 10),
                    Expanded(child: Text('Uang titipan menambah saldo fisik tapi TIDAK menambah kekayaan bersih', style: NeoText.body.copyWith(fontSize: 12)))])),
              ],
              if (_fundType == FundType.modal) ...[
                const SizedBox(height: 10),
                NeoContainer(color: NeoColors.electricYellow.withOpacity(0.3), borderWidth: 2, shadowOffset: Offset.zero, padding: const EdgeInsets.all(12),
                  child: Row(children: [const Text('💼', style: TextStyle(fontSize: 20)), const SizedBox(width: 10),
                    Expanded(child: Text('Modal dilacak terpisah agar tidak tercampur dana pribadi', style: NeoText.body.copyWith(fontSize: 12)))])),
              ],
              const SizedBox(height: 24),

              // DATE
              Text('TANGGAL', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              NeoContainer(onTap: _pickDate, shadowOffset: const Offset(3, 3), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(children: [const Icon(Icons.calendar_today, size: 20), const SizedBox(width: 12),
                  Text('${_date.day}/${_date.month}/${_date.year}', style: NeoText.bodyBold.copyWith(fontSize: 15)), const Spacer(), const Icon(Icons.chevron_right)])),
              const SizedBox(height: 24),

              // CATEGORY
              Text('KATEGORI (Opsional)', style: NeoText.label.copyWith(letterSpacing: 2, fontSize: 11)),
              const SizedBox(height: 8),
              TextFormField(controller: _catCtrl, style: NeoText.body.copyWith(fontSize: 15), decoration: const InputDecoration(hintText: 'Contoh: Makanan, Transport')),
              const SizedBox(height: 32),

              // SUBMIT
              NeoButton(
                label: _txType == TransactionType.income ? '💰 SIMPAN PEMASUKAN' : '💸 SIMPAN PENGELUARAN',
                onPressed: _submit, isExpanded: true, isLoading: _submitting,
                color: _txType == TransactionType.income ? NeoColors.neonGreen : NeoColors.electricYellow,
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        );
      }),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label; final IconData icon; final bool selected; final Color color; final VoidCallback onTap;
  const _TypeBtn({required this.label, required this.icon, required this.selected, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 150), padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: selected ? color : NeoColors.lightGray, border: Border.all(color: NeoColors.black, width: selected ? 4 : 2),
        borderRadius: NeoRadius.zero, boxShadow: selected ? NeoShadow.drop(offset: const Offset(4, 4)) : []),
      child: Column(children: [Icon(icon, size: 28, color: NeoColors.black), const SizedBox(height: 6), Text(label, style: NeoText.bodyBold.copyWith(fontSize: 12, letterSpacing: 1))]),
    ));
  }
}
