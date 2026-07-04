import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final store = AppStore.instance;
  bool _editing = false;
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: store.landlord.name);
    _phoneController = TextEditingController(text: store.landlord.phone);
  }

  void _save() {
    setState(() {
      store.landlord.name = _nameController.text.trim();
      store.landlord.phone = _phoneController.text.trim();
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          if (!_editing)
            TextButton(onPressed: () => setState(() => _editing = true), child: const Text('Edit')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(radius: 36, backgroundColor: AppColors.primary, child: Icon(Icons.person, color: Colors.white, size: 36)),
                const SizedBox(height: 12),
                Text(store.landlord.name, style: Theme.of(context).textTheme.titleLarge),
                Text(store.landlord.email, style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Profile', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _field('Full Name', _nameController, enabled: _editing),
          const SizedBox(height: 12),
          _field('Phone', _phoneController, enabled: _editing),
          const SizedBox(height: 12),
          _field('Email', TextEditingController(text: store.landlord.email), enabled: false),
          if (_editing) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _editing = false), child: const Text('Cancel'))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(onPressed: _save, child: const Text('Save'))),
              ],
            ),
          ],
          const SizedBox(height: 28),
          const Text('App', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          _settingsTile(Icons.notifications_outlined, 'Notifications', () {}),
          _settingsTile(Icons.lock_outline, 'Change Password', () {}),
          _settingsTile(Icons.help_outline, 'Help & Support', () {}),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Log Out', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
            },
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, {required bool enabled}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(controller: controller, enabled: enabled),
      ],
    );
  }

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
