import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SavingsGoalCard extends StatefulWidget {
  final String goalName;
  final double goalTarget;
  final double saved;
  final void Function(String name, double target) onSave;

  const SavingsGoalCard({
    super.key,
    required this.goalName,
    required this.goalTarget,
    required this.saved,
    required this.onSave,
  });

  @override
  State<SavingsGoalCard> createState() => _SavingsGoalCardState();
}

class _SavingsGoalCardState extends State<SavingsGoalCard> {
  late TextEditingController _nameCtrl;
  late TextEditingController _targetCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.goalName);
    _targetCtrl = TextEditingController(
      text: widget.goalTarget > 0 ? widget.goalTarget.toStringAsFixed(0) : '',
    );
  }

  @override
  void didUpdateWidget(covariant SavingsGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goalName != widget.goalName) {
      _nameCtrl.text = widget.goalName;
    }
    if (oldWidget.goalTarget != widget.goalTarget) {
      _targetCtrl.text = widget.goalTarget > 0 ? widget.goalTarget.toStringAsFixed(0) : '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.goalTarget;
    final pct = target > 0
        ? (widget.saved / target).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YellowLabel('🎯 Target Tabungan'),
            const SizedBox(height: 12),
            Text('Progress Menabung', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Target (cth. Dana Darurat)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal Target (Rp)'),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 14,
                backgroundColor: AppColors.paper2,
                valueColor: const AlwaysStoppedAnimation(AppColors.gold),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rp${widget.saved.toStringAsFixed(0)} terkumpul',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.inkSoft),
                ),
                Text(
                  '${(pct * 100).round()}%',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.greenDeep),
                onPressed: () {
                  final target = double.tryParse(_targetCtrl.text.trim()) ?? 0;
                  widget.onSave(_nameCtrl.text.trim(), target);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Target tabungan disimpan')),
                  );
                },
                child: const Text('Simpan Target'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}