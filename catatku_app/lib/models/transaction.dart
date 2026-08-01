/// Tipe transaksi: pemasukan atau pengeluaran.
enum TxType { income, expense }

class AppTransaction {
  /// null selama transaksi baru dibuat di form, sebelum dikirim ke server.
  final int? id;
  final TxType type;
  final double amount;
  final String category;
  final DateTime date;
  final String note;

  AppTransaction({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
  });

  /// Body yang dikirim ke API saat membuat transaksi baru.
  Map<String, dynamic> toCreateJson() => {
        'type': type == TxType.income ? 'in' : 'out',
        'amount': amount,
        'category': category,
        'date': date.toIso8601String().split('T').first,
        'note': note,
      };

  factory AppTransaction.fromJson(Map<String, dynamic> json) {
    return AppTransaction(
      id: json['id'] as int?,
      type: json['type'] == 'in' ? TxType.income : TxType.expense,
      amount: double.parse(json['amount'].toString()),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String? ?? '',
    );
  }
}

/// Daftar kategori bawaan.
const List<String> kIncomeCategories = [
  'Uang Saku',
  'Gaji',
  'Freelance',
  'Hadiah',
  'Lainnya',
];

const List<String> kExpenseCategories = [
  'Makan',
  'Transport',
  'Kuota/Internet',
  'Hiburan',
  'Tabungan',
  'Belanja',
  'Lainnya',
];
