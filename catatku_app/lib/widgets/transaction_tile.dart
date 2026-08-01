import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

class TransactionTile extends StatelessWidget {
  final AppTransaction tx;
  final VoidCallback onDelete;

  const TransactionTile({super.key, required this.tx, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isIn = tx.type == TxType.income;
    final dateStr = DateFormat('dd MMM yyyy', 'id_ID').format(tx.date);

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.rose,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line, width: 1)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                tx.category,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.greenDeep),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dateStr, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.inkSoft)),
                  if (tx.note.isNotEmpty)
                    Text(tx.note, style: const TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Text(
              '${isIn ? '+' : '−'}Rp${tx.amount.toStringAsFixed(0)}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: isIn ? AppColors.green : AppColors.rose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
