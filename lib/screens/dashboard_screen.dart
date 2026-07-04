import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/shared_widgets.dart';
import 'settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const CircleAvatar(radius: 16, backgroundColor: AppColors.primary, child: Icon(Icons.person, color: Colors.white, size: 18)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text('Hi, ${store.landlord.name.split(' ').first} 👋', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(Fmt.monthYear(now.month, now.year), style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                StatCard(label: 'Total Properties', value: '${store.totalProperties}', icon: Icons.apartment, color: AppColors.primary),
                StatCard(label: 'Total Units', value: '${store.totalUnits}', icon: Icons.door_front_door_outlined, color: AppColors.primaryDark),
                StatCard(label: 'Occupied Units', value: '${store.occupiedUnits}', icon: Icons.check_circle_outline, color: AppColors.success),
                StatCard(label: 'Vacant Units', value: '${store.vacantUnits}', icon: Icons.meeting_room_outlined, color: AppColors.danger),
              ],
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('This Month', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  _moneyRow('Expected Income', store.expectedIncomeThisMonth, AppColors.textPrimary),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                  _moneyRow('Collected Income', store.collectedIncomeThisMonth, AppColors.success),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                  _moneyRow('Outstanding Balance', store.outstandingBalanceThisMonth, AppColors.danger),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SectionHeader(title: 'Vacant Units (${store.vacantUnits})'),
            if (store.vacantUnitsList.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('No vacancies right now. 🎉', style: TextStyle(color: AppColors.textSecondary)),
              )
            else
              ...store.vacantUnitsList.map((u) {
                final property = store.propertyById(u.propertyId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Row(
                      children: [
                        const Icon(Icons.meeting_room_outlined, color: AppColors.danger),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u.unitNumber, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text(property.name, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        Text(Fmt.ugx(u.rentAmount), style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _moneyRow(String label, double amount, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(Fmt.ugx(amount), style: TextStyle(fontWeight: FontWeight.w700, color: valueColor)),
      ],
    );
  }
}
