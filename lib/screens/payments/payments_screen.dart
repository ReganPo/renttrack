import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/shared_widgets.dart';
import 'receipt_screen.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});
  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final store = AppStore.instance;
  int _tab = 0; // 0 = History, 1 = Unpaid

  @override
  void initState() {
    super.initState();
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final allPayments = [...store.payments]..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    final unpaidTenants = store.tenants.where((t) {
      final unit = store.unitById(t.unitId);
      final paid = store.paymentsForTenant(t.id).where((p) => p.month == now.month && p.year == now.year).fold(0.0, (s, p) => s + p.amount);
      return paid < unit.rentAmount;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(child: _tabButton('Payment History', 0)),
                const SizedBox(width: 10),
                Expanded(child: _tabButton('Unpaid (${unpaidTenants.length})', 1)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _tab == 0
                ? (allPayments.isEmpty
                    ? const EmptyState(icon: Icons.receipt_long_outlined, title: 'No payments yet', subtitle: 'Recorded payments will show up here.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: allPayments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final p = allPayments[i];
                          final tenant = store.tenantById(p.tenantId);
                          return AppCard(
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptScreen(paymentId: p.id))),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tenant.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      Text('${Fmt.monthYear(p.month, p.year)} · ${p.method.label}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                                    ],
                                  ),
                                ),
                                Text(Fmt.ugx(p.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          );
                        },
                      ))
                : (unpaidTenants.isEmpty
                    ? const EmptyState(icon: Icons.celebration_outlined, title: 'All caught up!', subtitle: 'No outstanding rent this month.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: unpaidTenants.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final t = unpaidTenants[i];
                          final unit = store.unitById(t.unitId);
                          final paid = store.paymentsForTenant(t.id).where((p) => p.month == now.month && p.year == now.year).fold(0.0, (s, p) => s + p.amount);
                          final balance = unit.rentAmount - paid;
                          return AppCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      Text(unit.unitNumber, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                                    ],
                                  ),
                                ),
                                Text(Fmt.ugx(balance), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.danger)),
                              ],
                            ),
                          );
                        },
                      )),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
    );
  }
}
