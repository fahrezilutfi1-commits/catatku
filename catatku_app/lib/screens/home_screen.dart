import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../services/api_exception.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/savings_goal_card.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_transaction_sheet.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();

  List<AppTransaction> _transactions = [];
  double _balance = 0, _incomeMonth = 0, _expenseMonth = 0, _savedForGoal = 0;
  Map<String, double> _categoryBreakdown = {};
  String _goalName = '';
  double _goalTarget = 0;

  bool _loading = true;
  String? _error;

  String _filterType = 'all';
  String _filterCategory = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.fetchTransactions(),
        _api.fetchSummary(),
        _api.fetchSavingsGoal(),
      ]);

      final tx = results[0] as List<AppTransaction>;
      final summary = results[1] as Map<String, dynamic>;
      final goal = results[2] as Map<String, dynamic>;

      final rawBreakdownDynamic = summary['category_breakdown'];
      final rawBreakdown = rawBreakdownDynamic is Map
          ? Map<String, dynamic>.from(rawBreakdownDynamic)
          : <String, dynamic>{};

      setState(() {
        _transactions = tx;
        _balance = double.parse(summary['balance'].toString());
        _incomeMonth = double.parse(summary['income_this_month'].toString());
        _expenseMonth = double.parse(summary['expense_this_month'].toString());
        _savedForGoal = double.parse(summary['saved_for_goal'].toString());
        _categoryBreakdown = rawBreakdown.map((k, v) => MapEntry(k, double.parse(v.toString())));
        _goalName = goal['name'] as String? ?? '';
        _goalTarget = double.parse((goal['target'] ?? 0).toString());
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat data. Cek koneksi ke server API.';
        _loading = false;
      });
    }
  }

  List<AppTransaction> get _filteredTransactions {
    return _transactions.where((t) {
      final typeOk = _filterType == 'all' ||
          (_filterType == 'in' && t.type == TxType.income) ||
          (_filterType == 'out' && t.type == TxType.expense);
      final catOk = _filterCategory == 'all' || t.category == _filterCategory;
      return typeOk && catOk;
    }).toList();
  }

  List<String> get _allCategoriesUsed =>
      {for (final t in _transactions) t.category}.toList()..sort();

  Future<void> _addTransaction() async {
    final draft = await showAddTransactionSheet(context);
    if (draft == null) return;
    try {
      await _api.createTransaction(draft);
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteTransaction(int id) async {
    try {
      await _api.deleteTransaction(id);
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _saveGoal(String name, double target) async {
    try {
      await _api.updateSavingsGoal(name: name, target: target);
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _exportCsv() {
    final buffer = StringBuffer('Tanggal,Tipe,Kategori,Catatan,Jumlah\n');
    for (final t in _transactions) {
      final tipe = t.type == TxType.income ? 'Pemasukan' : 'Pengeluaran';
      final note = t.note.replaceAll('"', '""');
      buffer.writeln(
        '${t.date.toIso8601String().split("T").first},$tipe,${t.category},"$note",${t.amount}',
      );
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('CSV disalin ke clipboard — tempel ke Notes/Sheets')),
    );
  }

  Future<void> _logout() async {
    await _api.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 40, color: AppColors.inkSoft),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.inkSoft)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
              ],
            ),
          ),
        ),
      );
    }

    final fmt = (double n) => 'Rp${n.toStringAsFixed(0)}';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 10, height: 10,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            ),
            const Text('CatatKu'),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.ink, width: 1.6)),
            child: Text(
              fmt(_balance),
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: _balance < 0 ? AppColors.rose : AppColors.greenDeep,
              ),
            ),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Keluar'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransaction,
        backgroundColor: AppColors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SummaryCard(label: '💰 Saldo', value: fmt(_balance), valueColor: AppColors.greenDeep),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(label: '📥 Pemasukan Bulan Ini', value: fmt(_incomeMonth), valueColor: AppColors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(label: '📤 Pengeluaran Bulan Ini', value: fmt(_expenseMonth), valueColor: AppColors.rose),
                ),
              ],
            ),
            const SizedBox(height: 16),

            SavingsGoalCard(
              goalName: _goalName,
              goalTarget: _goalTarget,
              saved: _savedForGoal,
              onSave: _saveGoal,
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const YellowLabel('📊 Grafik'),
                    const SizedBox(height: 12),
                    Text('Pengeluaran per Kategori (Bulan Ini)', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 14),
                    CategoryBreakdown(data: _categoryBreakdown),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const YellowLabel('📜 Riwayat'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text('Daftar Transaksi', style: Theme.of(context).textTheme.headlineSmall)),
                        IconButton(onPressed: _exportCsv, icon: const Icon(Icons.download, color: AppColors.greenDeep), tooltip: 'Ekspor CSV'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _filterType,
                            decoration: const InputDecoration(labelText: 'Tipe'),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('Semua Tipe')),
                              DropdownMenuItem(value: 'in', child: Text('Pemasukan')),
                              DropdownMenuItem(value: 'out', child: Text('Pengeluaran')),
                            ],
                            onChanged: (v) => setState(() => _filterType = v!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _filterCategory,
                            decoration: const InputDecoration(labelText: 'Kategori'),
                            items: [
                              const DropdownMenuItem(value: 'all', child: Text('Semua Kategori')),
                              ..._allCategoriesUsed.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                            ],
                            onChanged: (v) => setState(() => _filterCategory = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_filteredTransactions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Center(
                          child: Text(
                            'Belum ada transaksi. Ketuk tombol + untuk menambah.',
                            style: TextStyle(color: AppColors.inkSoft, fontStyle: FontStyle.italic),
                          ),
                        ),
                      )
                    else
                      ..._filteredTransactions.map(
                        (t) => TransactionTile(tx: t, onDelete: () => _deleteTransaction(t.id!)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
