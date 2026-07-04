import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../utils/formatters.dart';
import 'receipt_screen.dart';

class AddPaymentScreen extends StatefulWidget {
  final String? tenantId;
  const AddPaymentScreen({super.key, this.tenantId});
  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  Tenant? _selectedTenant;
  PaymentMethod _method = PaymentMethod.cash;
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    if (widget.tenantId != null) {
      _selectedTenant = AppStore.instance.tenantById(widget.tenantId!);
      _amountController.text = AppStore.instance.unitById(_selectedTenant!.unitId).rentAmount.toStringAsFixed(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Record Payment')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tenant', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<Tenant>(
                  value: _selectedTenant,
                  items: store.tenants.map((t) {
                    final unit = store.unitById(t.unitId);
                    return DropdownMenuItem(value: t, child: Text('${t.name} — ${unit.unitNumber}'));
                  }).toList(),
                  onChanged: (v) => setState(() {
                    _selectedTenant = v;
                    if (v != null) _amountController.text = store.unitById(v.unitId).rentAmount.toStringAsFixed(0);
                  }),
                  decoration: const InputDecoration(hintText: 'Select tenant'),
                  validator: (v) => v == null ? 'Select a tenant' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildLabeled(
                        'Month',
                        DropdownButtonFormField<int>(
                          value: _month,
                          items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text(Fmt.months[m - 1]))).toList(),
                          onChanged: (v) => setState(() => _month = v!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildLabeled(
                        'Year',
                        DropdownButtonFormField<int>(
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
                const SizedBox(height: 16),
                const Text('Amount (UGX)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'e.g. 500000'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter an amount';
                    if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: PaymentMethod.values.map((m) {
                    final selected = _method == m;
                    return ChoiceChip(
                      label: Text(m.label),
                      selected: selected,
                      onSelected: (_) => setState(() => _method = m),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('Reference (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _referenceController,
                  decoration: const InputDecoration(hintText: 'Transaction ID / receipt number'),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    store.addPayment(
                      tenantId: _selectedTenant!.id,
                      amount: double.parse(_amountController.text.trim()),
                      month: _month,
                      year: _year,
                      method: _method,
                      reference: _referenceController.text.trim(),
                    );
                    final newPayment = store.paymentsForTenant(_selectedTenant!.id).first;
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ReceiptScreen(paymentId: newPayment.id)));
                  },
                  child: const Text('Record Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabeled(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}
