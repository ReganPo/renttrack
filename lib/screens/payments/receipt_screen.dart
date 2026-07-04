import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

class ReceiptScreen extends StatelessWidget {
  final String paymentId;
  const ReceiptScreen({super.key, required this.paymentId});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final p = store.payments.firstWhere((p) => p.id == paymentId);
    final tenant = store.tenantById(p.tenantId);
    final unit = store.unitById(tenant.unitId);
    final property = store.propertyById(unit.propertyId);

    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 10),
                              const Text('RentTrack', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            ],
                          ),
                          const Icon(Icons.check_circle, color: AppColors.success),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('PAYMENT RECEIPT', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1)),
                      Text('#${p.id}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(Fmt.ugx(p.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)),
                      ),
                      const SizedBox(height: 4),
                      Center(child: Text('For ${Fmt.monthYear(p.month, p.year)} rent', style: const TextStyle(color: AppColors.textSecondary))),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      _row('Landlord', store.landlord.name),
                      _row('Tenant', tenant.name),
                      _row('Property', property.name),
                      _row('Unit', unit.unitNumber),
                      _row('Payment Date', Fmt.date(p.paymentDate)),
                      _row('Method', p.method.label),
                      if (p.reference.isNotEmpty) _row('Reference', p.reference),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF export coming soon')));
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Export PDF'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sharing coming soon')));
                      },
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
