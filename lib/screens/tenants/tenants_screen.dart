import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/shared_widgets.dart';
import 'add_tenant_screen.dart';
import 'tenant_detail_screen.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});
  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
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
    final tenants = store.tenants;
    final hasVacantUnits = store.vacantUnitsList.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Tenants')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          if (!hasVacantUnits) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No vacant units available. Add a unit or free one up first.')),
            );
            return;
          }
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddTenantScreen()));
        },
        child: const Icon(Icons.person_add_alt, color: Colors.white),
      ),
      body: tenants.isEmpty
          ? const EmptyState(
              icon: Icons.people_alt_outlined,
              title: 'No tenants yet',
              subtitle: 'Assign a tenant to a vacant unit to get started.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: tenants.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final t = tenants[i];
                final unit = store.unitById(t.unitId);
                final property = store.propertyById(unit.propertyId);
                return AppCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TenantDetailScreen(tenantId: t.id))),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        child: Text(t.name.isNotEmpty ? t.name[0] : '?', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            const SizedBox(height: 2),
                            Text('${unit.unitNumber} · ${property.name}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                            const SizedBox(height: 2),
                            Text('Moved in ${Fmt.date(t.moveInDate)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
