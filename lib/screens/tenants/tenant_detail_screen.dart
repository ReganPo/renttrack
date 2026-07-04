import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/shared_widgets.dart';
import '../payments/add_payment_screen.dart';
import '../payments/receipt_screen.dart';

class TenantDetailScreen extends StatefulWidget {
  final String tenantId;
  const TenantDetailScreen({super.key, required this.tenantId});
  @override
  State<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends State<TenantDetailScreen> {
  final store = AppStore.instance;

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

  void _confirmRemove() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Tenant?'),
        content: const Text('The unit will be marked vacant. Past payment records will be kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              store.removeTenant(widget.tenantId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Remove', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = store.tenantById(widget.tenantId);
    final unit = store.unitById(t.unitId);
    final property = store.propertyById(unit.propertyId);
    final payments = store.paymentsForTenant(t.id);
    final now = DateTime.now();
    final paidThisMonth = payments.where((p) => p.month == now.month && p.year == now.year).fold(0.0, (s, p) => s + p.amount);
    final balance = unit.rentAmount - paidThisMonth;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'remove') _confirmRemove();
            },
            itemBuilder: (ctx) => [const PopupMenuItem(value: 'remove', child: Text('Remove Tenant'))],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Record Payment', style: TextStyle(color: Colors.white)),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddPaymentScreen(tenantId: t.id))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow(Icons.phone_outlined, t.phone),
                if (t.email.isNotEmpty) _infoRow(Icons.email_outlined, t.email),
                if (t.nationalId.isNotEmpty) _infoRow(Icons.badge_outlined, t.nationalId),
                _infoRow(Icons.meeting_room_outlined, '${unit.unitNumber} · ${property.name}'),
                _infoRow(Icons.event_outlined, 'Moved in ${Fmt.date(t.moveInDate)}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('This Month — ${Fmt.monthYear(now.month, now.year)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _moneyRow('Rent Due', unit.rentAmount, AppColors.textPrimary),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                _moneyRow('Paid', paidThisMonth, AppColors.success),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                _moneyRow('Balance', balance, balance > 0 ? AppColors.danger : AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Payment History'),
          if (payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('No payments recorded yet.', style: TextStyle(color: AppColors.textSecondary))),
            )
          else
            ...payments.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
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
                              Text(Fmt.ugx(p.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('${Fmt.monthYear(p.month, p.year)} · ${p.method.label}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        Text(Fmt.date(p.paymentDate), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 70),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _moneyRow(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(Fmt.ugx(amount), style: TextStyle(fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
