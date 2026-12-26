import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

class MyTrucksScreen extends ConsumerStatefulWidget {
  const MyTrucksScreen({super.key});

  @override
  ConsumerState<MyTrucksScreen> createState() => _MyTrucksScreenState();
}

class _MyTrucksScreenState extends ConsumerState<MyTrucksScreen> {
  Future<void> _showAddTruckDialog(bool isHi) async {
    final regCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    TruckType type = TruckType.wheeler12;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isHi ? 'नया ट्रक जोड़ें' : 'Add new truck'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: regCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: isHi ? 'ट्रक नंबर (e.g. HR55XY9900)' : 'Truck number (e.g. HR55XY9900)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TruckType>(
                initialValue: type,
                decoration: InputDecoration(labelText: isHi ? 'प्रकार' : 'Truck type'),
                items: TruckType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.label))).toList(),
                onChanged: (v) => setLocal(() => type = v ?? type),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: modelCtrl,
                decoration: InputDecoration(labelText: isHi ? 'ब्रांड / मॉडल' : 'Brand / Model'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isHi ? 'रद्द करें' : 'Cancel')),
            ElevatedButton(
              onPressed: () {
                if (regCtrl.text.trim().isEmpty) return;
                ref.read(driverRepositoryProvider).addVehicle(
                      Vehicle(
                        id: 'veh-${DateTime.now().millisecondsSinceEpoch}',
                        registrationNumber: regCtrl.text.trim().toUpperCase(),
                        truckType: type,
                        brandModel: modelCtrl.text.trim().isEmpty ? 'Commercial Truck' : modelCtrl.text.trim(),
                      ),
                    );
                Navigator.pop(ctx);
                setState(() {});
              },
              style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.royalBlue, foregroundColor: Colors.white),
              child: Text(isHi ? 'जोड़ें' : 'Add'),
            ),
          ],
        ),
      ),
    );
    regCtrl.dispose();
    modelCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final repo = ref.read(driverRepositoryProvider);
    final vehicles = repo.getVehicles();
    final user = ref.watch(driverUserProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: MarglyColors.royalBlue,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium, color: MarglyColors.highwayOrange, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi ? 'Margly फ़्लीट प्लान — ₹199/ट्रक/माह' : 'Margly Fleet Plan — ₹199/truck/mo',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHi ? '₹0 इमरजेंसी चार्ज, प्रायोरिटी डिस्पैच, और सेंट्रल GST बिलिंग' : '₹0 emergency surge, priority dispatch & centralized GST billing',
                            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: user.hasActiveFleetPlan,
                      activeTrackColor: MarglyColors.emerald,
                      onChanged: (v) {
                        ref.read(driverUserProvider.notifier).state = AppUser(
                          id: user.id,
                          role: user.role,
                          name: user.name,
                          phone: user.phone,
                          isKycVerified: user.isKycVerified,
                          hasActiveFleetPlan: v,
                          fleetName: v ? 'Bharat Cargo Logistics' : null,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isHi ? 'सेव्ड ट्रक (${vehicles.length})' : 'Saved trucks (${vehicles.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                TextButton.icon(
                  onPressed: () => _showAddTruckDialog(isHi),
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(isHi ? 'नया ट्रक जोड़ें' : 'Add truck'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...vehicles.map((v) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: MarglyColors.pearlCanvas,
                        child: Icon(Icons.local_shipping, color: MarglyColors.royalBlue),
                      ),
                      title: Text(v.registrationNumber, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('${v.truckType.label} • ${v.brandModel}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: MarglyColors.textMuted),
                        onPressed: () {
                          repo.removeVehicle(v.id);
                          setState(() {});
                        },
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class JobHistoryScreen extends ConsumerWidget {
  const JobHistoryScreen({super.key});

  void _openInvoiceSheet(BuildContext context, BreakdownJob j, bool isHi) {
    final serviceTaxable = j.inspectionFee + j.emergencyFee + (j.quote?.labourTotal ?? 0);
    final gstIncluded = (serviceTaxable - (serviceTaxable / 1.18)).round();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GST Invoice • INV-${j.jobCode}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MarglyColors.royalBlue)),
            const SizedBox(height: 4),
            Text('${j.truckRegistration} · ${j.issue.label(isHi)} · ${j.landmarkText}', style: const TextStyle(fontSize: 12.5, color: MarglyColors.textSecondary)),
            const Divider(height: 22),
            TransparentFareRow(label: isHi ? 'बेस इंस्पेक्शन' : 'Base inspection', value: '₹${j.inspectionFee}'),
            TransparentFareRow(label: isHi ? 'इमरजेंसी / रात चार्ज' : 'Emergency surge', value: '₹${j.emergencyFee}'),
            TransparentFareRow(label: isHi ? 'स्पेयर पार्ट्स (0% कमीशन)' : 'Spare parts (0% comm.)', value: '₹${j.quote?.partsTotal ?? 0}'),
            TransparentFareRow(label: isHi ? 'लेबर चार्ज' : 'Labour charges', value: '₹${j.quote?.labourTotal ?? (j.totalAmount - j.inspectionFee - j.emergencyFee)}'),
            TransparentFareRow(label: 'Incl. 18% GST on services', value: '₹$gstIncluded'),
            const Divider(height: 18),
            TransparentFareRow(label: isHi ? 'कुल भुगतान' : 'Grand total', value: '₹${j.totalAmount}', bold: true),
            const SizedBox(height: 14),
            SosPrimaryButton(
              label: isHi ? 'बंद करें' : 'Close invoice',
              icon: Icons.check_circle_outline,
              color: MarglyColors.royalBlue,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final history = ref.read(driverRepositoryProvider).getJobHistory();
    final user = ref.watch(driverUserProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: MarglyColors.royalBlue,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${user.phone}${user.hasActiveFleetPlan ? ' • Fleet Plan' : ''}'),
                trailing: TextButton.icon(
                  onPressed: () => ref.read(driverStageProvider.notifier).state = DriverStage.splash,
                  icon: const Icon(Icons.logout, size: 16),
                  label: Text(isHi ? 'लॉग आउट' : 'Logout'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ...history.map((j) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(j.jobCode, style: const TextStyle(fontWeight: FontWeight.w800, color: MarglyColors.royalBlue)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: MarglyColors.emeraldTint, borderRadius: BorderRadius.circular(999)),
                                child: Text(
                                  j.status.name.toUpperCase(),
                                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: MarglyColors.emeraldDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${j.truckRegistration} • ${j.issue.label(isHi)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(j.landmarkText, style: const TextStyle(color: MarglyColors.textSecondary, fontSize: 13)),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total: ₹${j.totalAmount}', style: const TextStyle(fontWeight: FontWeight.w800)),
                              TextButton.icon(
                                onPressed: () => _openInvoiceSheet(context, j, isHi),
                                icon: const Icon(Icons.receipt_long, size: 16),
                                label: const Text('View GST Invoice'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
