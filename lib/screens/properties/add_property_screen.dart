import 'package:flutter/material.dart';
import '../../data/app_store.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});
  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descController = TextEditingController();

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.instance.addProperty(
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      description: _descController.text.trim(),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Property')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Property Name', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(hintText: 'e.g. Brendlix Apartments'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a property name' : null,
                ),
                const SizedBox(height: 16),
                const Text('Address / Location', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(hintText: 'e.g. Bar, Lira'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter an address' : null,
                ),
                const SizedBox(height: 16),
                const Text('Description (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Brendlix own this Apartment'),
                ),
                const SizedBox(height: 28),
                ElevatedButton(onPressed: _save, child: const Text('Save Property')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
