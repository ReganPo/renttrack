import 'package:flutter/material.dart';
import '../../data/app_store.dart';

class AddUnitScreen extends StatefulWidget {
  final String propertyId;
  const AddUnitScreen({super.key, required this.propertyId});
  @override
  State<AddUnitScreen> createState() => _AddUnitScreenState();
}

class _AddUnitScreenState extends State<AddUnitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _unitController = TextEditingController();
  final _rentController = TextEditingController();

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.instance.addUnit(
      propertyId: widget.propertyId,
      unitNumber: _unitController.text.trim(),
      rentAmount: double.parse(_rentController.text.trim()),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Unit')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Unit Number / Name', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(hintText: 'e.g. Room A1'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a unit number' : null,
                ),
                const SizedBox(height: 16),
                const Text('Monthly Rent (UGX)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _rentController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'e.g. 500000'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter rent amount';
                    if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                ElevatedButton(onPressed: _save, child: const Text('Save Unit')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
