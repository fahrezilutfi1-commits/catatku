import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

/// Menampilkan bottom sheet untuk menambah transaksi baru.
/// Mengembalikan [AppTransaction] baru lewat Navigator.pop, atau null
/// kalau dibatalkan.
Future<AppTransaction?> showAddTransactionSheet(BuildContext context) {
  return showModalBottomSheet<AppTransaction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _AddTransactionForm(),
  );
}

class _AddTransactionForm extends StatefulWidget {
  const _AddTransactionForm();

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm> {
  TxType _type = TxType.income;
  String _category = kIncomeCategories.first;
  DateTime _date = DateTime.now();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<String> get _categories =>
      _type == TxType.income ? kIncomeCategories : kExpenseCategories;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _setType(TxType t) {
    setState(() {
      _type = t;
      _category = _categories.first;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final tx = AppTransaction(
      type: _type,
      amount: double.parse(_amountCtrl.text.trim()),
      category: _category,
      date: _date,
      note: _noteCtrl.text.trim(),
    );
    Navigator.of(context).pop(tx);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YellowLabel('✏️ Transaksi Baru'),
            const SizedBox(height: 12),
            Text('Tambah Catatan', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),

            // toggle pemasukan / pengeluaran
            Container(
              decoration: BoxDecoration(border: Border.all(color: AppColors.ink, width: 1.6)),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _setType(TxType.income),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        color: _type == TxType.income ? AppColors.green : AppColors.paper,
                        alignment: Alignment.center,
                        child: Text(
                          '📥 Pemasukan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _type == TxType.income ? AppColors.white : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _setType(TxType.expense),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        color: _type == TxType.expense ? AppColors.rose : AppColors.paper,
                        alignment: Alignment.center,
                        child: Text(
                          '📤 Pengeluaran',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _type == TxType.expense ? AppColors.white : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Jumlah wajib diisi';
                if (double.tryParse(v.trim()) == null) return 'Masukkan angka yang valid';
                return null;
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal'),
                child: Text(DateFormat('dd MMM yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('💾 Simpan Transaksi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
