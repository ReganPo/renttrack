import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';

class AddTenantScreen extends StatefulWidget {
  const AddTenantScreen({super.key});
  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _idController = TextEditingController();
  DateTime _moveInDate = DateTime.now();
  Unit? _selectedUnit;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final vacantUnits = store.vacantUnitsList;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Tenant')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assign to Unit', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<Unit>(
                  value: _selectedUnit,
                  items: vacantUnits.map((u) {
                    final property = store.propertyById(u.propertyId);
                    return DropdownMenuItem(value: u, child: Text('${u.unitNumber} — ${property.name}'));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedUnit = v),
                  decoration: const InputDecoration(hintText: 'Select a vacant unit'),
                  validator: (v) => v == null ? 'Select a unit' : null,
                ),
                const SizedBox(height: 16),
                const Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(hintText: "Tenant's full name"),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter tenant name' : null,
                ),
                const SizedBox(height: 16),
                const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: '+256 7XX XXXXXX'),
                  validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a valid phone number' : null,
                ),
                const SizedBox(height: 16),
                const Text('Email (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'tenant@example.com'),
                ),
                const SizedBox(height: 16),
                const Text('National ID (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _idController,
                  decoration: const InputDecoration(hintText: 'e.g. CM9012345'),
                ),
                const SizedBox(height: 16),
                const Text('Move-in Date', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _moveInDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _moveInDate = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(),
                    child: Text('${_moveInDate.day}/${_moveInDate.month}/${_moveInDate.year}'),
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    store.addTenant(
                      unitId: _selectedUnit!.id,
                      name: _nameController.text.trim(),
                      phone: _phoneController.text.trim(),
                      email: _emailController.text.trim(),
                      nationalId: _idController.text.trim(),
                      moveInDate: _moveInDate,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Save Tenant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
