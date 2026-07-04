import 'package:flutter/material.dart';
import '../../data/app_store.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/shared_widgets.dart';
import 'add_unit_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  final String propertyId;
  const PropertyDetailScreen({super.key, required this.propertyId});
  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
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

  void _confirmDeleteProperty(Property p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Property?'),
        content: Text('This will remove "${p.name}" and all its units, tenants, and payment records. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              store.deleteProperty(p.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUnit(Unit u) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Unit?'),
        content: Text('This will remove "${u.unitNumber}" and any tenant/payment records tied to it.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              store.deleteUnit(u.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = store.propertyById(widget.propertyId);
    final unitList = store.unitsForProperty(p.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') _confirmDeleteProperty(p);
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'delete', child: Text('Delete Property')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddUnitScreen(propertyId: p.id))),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p.address, style: const TextStyle(color: AppColors.textSecondary))),
                  ],
                ),
                if (p.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(p.description, style: const TextStyle(color: AppColors.textPrimary)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          SectionHeader(title: 'Units (${unitList.length})'),
          if (unitList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('No units yet. Tap + to add one.', style: TextStyle(color: AppColors.textSecondary))),
            )
          else
            ...unitList.map((u) {
              final tenant = store.tenantForUnit(u.id);
              final isOccupied = u.status == UnitStatus.occupied;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(u.unitNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                          ),
                          StatusPill(
                            text: isOccupied ? 'Occupied' : 'Vacant',
                            color: isOccupied ? AppColors.success : AppColors.danger,
                          ),
                          PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'toggle') {
                                store.setUnitStatus(u.id, isOccupied ? UnitStatus.vacant : UnitStatus.occupied);
                              } else if (v == 'delete') {
                                _confirmDeleteUnit(u);
                              }
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(value: 'toggle', child: Text(isOccupied ? 'Mark Vacant' : 'Mark Occupied')),
                              const PopupMenuItem(value: 'delete', child: Text('Delete Unit')),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Rent: ${Fmt.ugx(u.rentAmount)} / month', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      if (tenant != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(tenant.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
