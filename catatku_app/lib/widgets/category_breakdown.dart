import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryBreakdown extends StatelessWidget {
  /// Map kategori -> total pengeluaran, sudah diurutkan dari terbesar.
  final Map<String, double> data;

  const CategoryBreakdown({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Belum ada pengeluaran bulan ini.',
          style: TextStyle(color: AppColors.inkSoft, fontStyle: FontStyle.italic),
        ),
      );
    }

    final total = data.values.fold<double>(0, (a, b) => a + b);

    return Column(
      children: data.entries.map((e) {
        final pct = total > 0 ? (e.value / total) : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  e.key,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 12,
                    backgroundColor: AppColors.paper2,
                    valueColor: const AlwaysStoppedAnimation(AppColors.green),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                child: Text(
                  '${(pct * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
