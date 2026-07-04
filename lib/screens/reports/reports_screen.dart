import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/shared_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final store = AppStore.instance;
  late int _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = now.month;
    _year = now.year;
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  void _exportSnack(String type) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$type export coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    final expected = store.expectedIncomeThisMonth; // simplified: based on currently occupied units
    final collected = store.collectedIncomeFor(_month, _year);
    final balance = expected - collected;
    final collectionRate = expected == 0 ? 0.0 : (collected / expected).clamp(0, 1).toDouble();

    final monthPayments = store.payments.where((p) => p.month == _month && p.year == _year).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: _month,
                      items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text(Fmt.months[m - 1]))).toList(),
                      onChanged: (v) => setState(() => _month = v!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: _year,
                      items: [DateTime.now().year - 1, DateTime.now().year, DateTime.now().year + 1]
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _year = v!),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Monthly Revenue — ${Fmt.monthYear(_month, _year)}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: collectionRate,
                    minHeight: 10,
                    backgroundColor: AppColors.border,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('${(collectionRate * 100).toStringAsFixed(0)}% collected', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                const SizedBox(height: 16),
                _row('Expected', Fmt.ugx(expected), AppColors.textPrimary),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                _row('Collected', Fmt.ugx(collected), AppColors.success),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                _row('Balance', Fmt.ugx(balance), balance > 0 ? AppColors.danger : AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _exportSnack('PDF'),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Export PDF'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _exportSnack('Excel'),
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  label: const Text('Export Excel'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SectionHeader(title: 'Payments this month (${monthPayments.length})'),
          if (monthPayments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No payments recorded for this month.', style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...monthPayments.map((p) {
              final tenant = store.tenantById(p.tenantId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tenant.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(p.method.label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                          ],
                        ),
                      ),
                      Text(Fmt.ugx(p.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _row(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
