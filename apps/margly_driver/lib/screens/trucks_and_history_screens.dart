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
  Future<void> _showAddVehicleSheet(bool isHi, String defaultOwner) async {
    final saved = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (ctx) => _AddVehicleSheet(isHi: isHi, defaultOwner: defaultOwner),
    );
    if (saved != null) {
      final repo = ref.read(driverRepositoryProvider);
      repo.addVehicle(saved);
      ref.read(driverVehiclesProvider.notifier).state = repo.getVehicles();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final repo = ref.read(driverRepositoryProvider);
    final vehicles = ref.watch(driverVehiclesProvider);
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
                  isHi ? 'सेव्ड व्हीकल (${vehicles.length})' : 'Saved vehicles (${vehicles.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                MarglyPressScale(
                  pressedScale: 0.94,
                  child: FilledButton.tonalIcon(
                    onPressed: () => _showAddVehicleSheet(isHi, user.name),
                    style: FilledButton.styleFrom(
                      backgroundColor: MarglyColors.royalBlue.withValues(alpha: 0.1),
                      foregroundColor: MarglyColors.royalBlue,
                      minimumSize: const Size(0, 40),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      isHi ? 'नया व्हीकल जोड़ें' : 'Add vehicle',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...vehicles.map((v) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: v.colorOption != null
                              ? Color(v.colorOption!.colorHex).withValues(alpha: v.colorOption == VehicleColorOption.white ? 1.0 : 0.14)
                              : MarglyColors.royalBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: v.colorOption == VehicleColorOption.white
                                ? MarglyColors.border
                                : (v.colorOption != null
                                    ? Color(v.colorOption!.colorHex).withValues(alpha: 0.38)
                                    : Colors.transparent),
                          ),
                        ),
                        child: Icon(
                          Icons.local_shipping_rounded,
                          color: v.colorOption == VehicleColorOption.white
                              ? MarglyColors.royalBlue
                              : (v.colorOption != null
                                  ? Color(v.colorOption!.colorHex)
                                  : MarglyColors.royalBlue),
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              v.registrationNumber,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                          if (v.hasPhoto) ...[
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
                              decoration: BoxDecoration(
                                color: MarglyColors.emeraldTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.photo_camera_rounded, size: 11, color: MarglyColors.emeraldDark),
                                  const SizedBox(width: 3),
                                  Text(
                                    isHi ? 'फ़ोटो' : 'Photo',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: MarglyColors.emeraldDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${v.truckType.label} • ${v.brandModel}', style: const TextStyle(fontSize: 12.6)),
                          if (v.colorOption != null || v.ownerName.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 3,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (v.colorOption != null)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: Color(v.colorOption!.colorHex),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: v.colorOption == VehicleColorOption.white
                                                  ? const Color(0xFF94A3B8)
                                                  : Colors.black.withValues(alpha: 0.15),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          v.colorOption!.label(isHi),
                                          style: const TextStyle(
                                            fontSize: 11.6,
                                            fontWeight: FontWeight.w700,
                                            color: MarglyColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (v.ownerName.isNotEmpty)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.person_outline_rounded, size: 13, color: MarglyColors.textMuted),
                                        const SizedBox(width: 3),
                                        Text(
                                          isHi ? 'मालिक: ${v.ownerName}' : 'Owner: ${v.ownerName}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11.6, fontWeight: FontWeight.w600, color: MarglyColors.textMuted),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: MarglyColors.textMuted),
                        onPressed: () {
                          repo.removeVehicle(v.id);
                          ref.read(driverVehiclesProvider.notifier).state = repo.getVehicles();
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

  void _openInvoiceSheet(
    BuildContext context,
    BreakdownJob j,
    AppUser user,
    bool isHi,
  ) {
    final partsTotal = j.quote?.partsTotal ?? 0;
    final labourTotal = j.quote?.labourTotal ??
        (j.totalAmount - j.inspectionFee - j.emergencyFee - partsTotal)
            .clamp(0, j.totalAmount);
    final serviceInclusive = j.inspectionFee + j.emergencyFee + labourTotal;
    final serviceTaxable = serviceInclusive / 1.18;
    final gstIncluded = serviceInclusive - serviceTaxable;
    final cgst = gstIncluded / 2;
    final sgst = gstIncluded / 2;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (ctx) => _InvoicePreviewSheet(
        job: j,
        user: user,
        isHi: isHi,
        partsTotal: partsTotal,
        labourTotal: labourTotal,
        cgst: cgst,
        sgst: sgst,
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
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          children: [
            // Clean History Header (User profile & Logout live solely inside Profile tab!)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi ? 'जॉब हिस्ट्री और GST बिल' : 'Job History & Invoices',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isHi
                            ? 'सभी पूरे हुए कामों के A4 PDF GST इनवॉइस डाउनलोड करें'
                            : 'View and download official A4 PDF GST invoices',
                        style: const TextStyle(
                          fontSize: 12.2,
                          color: MarglyColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: MarglyColors.border),
                  ),
                  child: Text(
                    '${history.length} ${isHi ? 'बिल' : 'jobs'}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: MarglyColors.royalBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ...history.map((j) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MarglyPressScale(
                    pressedScale: 0.98,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openInvoiceSheet(context, j, user, isHi),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    j.jobCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: MarglyColors.royalBlue,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: MarglyColors.emeraldTint,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      j.status.name.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: MarglyColors.emeraldDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${j.truckRegistration} • ${j.issue.label(isHi)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                  color: MarglyColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                j.landmarkText,
                                style: const TextStyle(
                                  color: MarglyColors.textSecondary,
                                  fontSize: 12.6,
                                ),
                              ),
                              const Divider(height: 20, color: Color(0xFFEDF0F5)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '₹${j.totalAmount}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 17,
                                      color: MarglyColors.textPrimary,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _openInvoiceSheet(context, j, user, isHi),
                                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                                    label: Text(
                                      isHi ? 'View GST Invoice' : 'View GST Invoice',
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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

class _InvoicePreviewSheet extends StatefulWidget {
  final BreakdownJob job;
  final AppUser user;
  final bool isHi;
  final int partsTotal;
  final int labourTotal;
  final double cgst;
  final double sgst;

  const _InvoicePreviewSheet({
    required this.job,
    required this.user,
    required this.isHi,
    required this.partsTotal,
    required this.labourTotal,
    required this.cgst,
    required this.sgst,
  });

  @override
  State<_InvoicePreviewSheet> createState() => _InvoicePreviewSheetState();
}

class _InvoicePreviewSheetState extends State<_InvoicePreviewSheet> {
  bool _downloading = false;

  Future<void> _downloadPdf() async {
    setState(() => _downloading = true);
    try {
      await MarglyGstInvoicePdf.downloadOrShareInvoice(
        job: widget.job,
        customerName: widget.user.name,
        customerPhone: widget.user.phone,
        hasFleetPlan: widget.user.hasActiveFleetPlan,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isHi
                  ? 'PDF तैयार करने में समस्या आई। कृपया पुनः प्रयास करें।'
                  : 'Unable to export PDF. Please try again.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _printPdf() async {
    await MarglyGstInvoicePdf.printInvoice(
      job: widget.job,
      customerName: widget.user.name,
      customerPhone: widget.user.phone,
      hasFleetPlan: widget.user.hasActiveFleetPlan,
    );
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.job;
    final isHi = widget.isHi;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.80,
      minChildSize: 0.55,
      maxChildSize: 0.94,
      builder: (ctx, scrollCtrl) => ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          // Mini Executive A4 Invoice Preview Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MarglyColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Royal Blue Brand Header Band with Real Logo
                Container(
                  color: MarglyColors.royalBlue,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/margly_logo_horizontal_white.png',
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: MarglyColors.highwayOrange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'TAX INVOICE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 3, color: MarglyColors.highwayOrange),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'INV-${j.jobCode}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.royalBlue,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: MarglyColors.emeraldTint,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'PAID',
                              style: TextStyle(
                                color: MarglyColors.emeraldDark,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.user.name} · ${j.truckRegistration} (${j.truckType.label})',
                        style: const TextStyle(
                          fontSize: 12.6,
                          fontWeight: FontWeight.w700,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${j.issue.label(isHi)} · ${j.landmarkText}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: MarglyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Explicit Payment Medium Badge (UPI / Cash / Card / etc.)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: MarglyColors.pearlCanvas,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.payments_outlined, size: 14, color: MarglyColors.royalBlue),
                            const SizedBox(width: 6),
                            Text(
                              j.paymentMethodLabel(isHi: isHi),
                              style: const TextStyle(
                                fontSize: 11.6,
                                fontWeight: FontWeight.w800,
                                color: MarglyColors.royalBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 22),
                      TransparentFareRow(
                        label: isHi ? 'बेस इंस्पेक्शन (SAC 998714)' : 'Base inspection (SAC 998714)',
                        value: '₹${j.inspectionFee}',
                      ),
                      TransparentFareRow(
                        label: isHi ? 'इमरजेंसी / रात चार्ज' : 'Emergency / night surge',
                        value: '₹${j.emergencyFee}',
                      ),
                      TransparentFareRow(
                        label: isHi ? 'लेबर चार्ज (SAC 998714)' : 'Labour charges (SAC 998714)',
                        value: '₹${widget.labourTotal}',
                      ),
                      TransparentFareRow(
                        label: isHi ? 'स्पेयर पार्ट्स (0% कमीशन)' : 'Spare parts (0% comm.)',
                        value: '₹${widget.partsTotal}',
                      ),
                      const Divider(height: 18),
                      TransparentFareRow(
                        label: 'CGST @ 9% (Incl.)',
                        value: '₹${widget.cgst.toStringAsFixed(2)}',
                      ),
                      TransparentFareRow(
                        label: 'SGST @ 9% (Incl.)',
                        value: '₹${widget.sgst.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: MarglyColors.royalBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isHi ? 'कुल भुगतान' : 'GRAND TOTAL',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '₹${j.totalAmount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Primary Download PDF Button
          SosPrimaryButton(
            label: _downloading
                ? (isHi ? 'डाउनलोड हो रहा है...' : 'Downloading...')
                : (isHi ? 'डाउनलोड करें' : 'Download'),
            icon: Icons.download_rounded,
            color: MarglyColors.highwayOrange,
            onPressed: _downloading ? null : _downloadPdf,
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: MarglyPressScale(
                  pressedScale: 0.96,
                  child: OutlinedButton.icon(
                    onPressed: _downloading ? null : _printPdf,
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: Text(isHi ? 'प्रिंट / सेव' : 'Print / Save'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MarglyPressScale(
                  pressedScale: 0.96,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(isHi ? 'बंद करें' : 'Close'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  final bool isHi;
  final String defaultOwner;
  const _AddVehicleSheet({required this.isHi, required this.defaultOwner});

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _regCtrl = TextEditingController();
  late final TextEditingController _ownerCtrl;
  final _modelCtrl = TextEditingController();
  TruckType _type = TruckType.wheeler12;
  VehicleColorOption _selectedColor = VehicleColorOption.white;
  bool _hasPhoto = false;
  String? _photoSource;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ownerCtrl = TextEditingController(text: widget.defaultOwner);
  }

  @override
  void dispose() {
    _regCtrl.dispose();
    _ownerCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final reg = _regCtrl.text.trim().toUpperCase();
    final owner = _ownerCtrl.text.trim();
    if (reg.isEmpty) {
      setState(() => _error = widget.isHi ? 'कृपया व्हीकल नंबर दर्ज करें।' : 'Please enter vehicle number.');
      return;
    }
    if (owner.isEmpty) {
      setState(() => _error = widget.isHi ? 'कृपया मालिक (Owner) का नाम दर्ज करें।' : 'Please enter owner name.');
      return;
    }
    Navigator.pop(
      context,
      Vehicle(
        id: 'veh-${DateTime.now().millisecondsSinceEpoch}',
        registrationNumber: reg,
        truckType: _type,
        brandModel: _modelCtrl.text.trim().isEmpty
            ? 'Commercial Vehicle'
            : _modelCtrl.text.trim(),
        ownerName: owner,
        color: _selectedColor.code,
        hasPhoto: _hasPhoto,
        photoPath: _photoSource,
      ),
    );
  }

  Future<void> _pickPhotoSource(bool isHi) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'व्हीकल का फ़ोटो जोड़ें' : 'Add vehicle photo',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              isHi
                  ? 'आगे से साफ़ फ़ोटो लें ताकि मैकेनिक आपकी गाड़ी तुरंत पहचान सके।'
                  : 'Clear front photo helps mechanics recognize your vehicle faster.',
              style: const TextStyle(fontSize: 12.2, color: MarglyColors.textMuted),
            ),
            const SizedBox(height: 14),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: MarglyColors.pearlCanvas,
              leading: const Icon(Icons.camera_alt_rounded, color: MarglyColors.royalBlue),
              title: Text(isHi ? 'कैमरा से फ़ोटो लें' : 'Take photo with camera', style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(ctx, 'demo:camera'),
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: MarglyColors.pearlCanvas,
              leading: const Icon(Icons.photo_library_rounded, color: MarglyColors.emeraldDark),
              title: Text(isHi ? 'गैलरी से चुनें' : 'Choose from gallery', style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(ctx, 'demo:gallery'),
            ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        _hasPhoto = true;
        _photoSource = chosen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi ? 'नया व्हीकल जोड़ें' : 'Add new vehicle',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isHi ? 'तेज़ SOS के लिए अपने वाहन की जानकारी सेव करें' : 'Save vehicle details for faster SOS dispatch',
                        style: const TextStyle(fontSize: 12.2, color: MarglyColors.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: MarglyColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _SheetFieldLabel(isHi ? 'व्हीकल नंबर' : 'Vehicle number'),
            const SizedBox(height: 7),
            TextField(
              controller: _regCtrl,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() => _error = null),
              decoration: _sheetInputDecoration(
                hint: 'HR55XY9900',
                icon: Icons.badge_outlined,
              ),
            ),

            const SizedBox(height: 16),

            _SheetFieldLabel(isHi ? 'मालिक (Owner) का नाम' : 'Owner name'),
            const SizedBox(height: 7),
            TextField(
              controller: _ownerCtrl,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _error = null),
              decoration: _sheetInputDecoration(
                hint: isHi ? 'उदा. रमेश यादव / फ़्लीट नाम' : 'e.g. Ramesh Yadav / Fleet name',
                icon: Icons.person_outline_rounded,
              ),
            ),

            const SizedBox(height: 16),

            _SheetFieldLabel(isHi ? 'व्हीकल का प्रकार' : 'Vehicle type'),
            const SizedBox(height: 7),
            DropdownButtonFormField<TruckType>(
              initialValue: _type,
              isExpanded: true,
              decoration: _sheetInputDecoration(
                hint: isHi ? 'प्रकार चुनें' : 'Select type',
                icon: Icons.local_shipping_outlined,
              ),
              items: TruckType.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),

            const SizedBox(height: 16),

            _SheetFieldLabel(isHi ? 'ब्रांड / मॉडल (वैकल्पिक)' : 'Brand / model (optional)'),
            const SizedBox(height: 7),
            TextField(
              controller: _modelCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _sheetInputDecoration(
                hint: 'Tata Prima 5530.S',
                icon: Icons.directions_car_outlined,
              ),
            ),

            const SizedBox(height: 18),

            // Vehicle Color Picker (helps mechanic spot the exact vehicle!)
            _SheetFieldLabel(isHi ? 'व्हीकल का रंग (मैकेनिक की पहचान हेतु)' : 'Vehicle color (helps mechanic spot it)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VehicleColorOption.values.map((opt) {
                final selected = opt == _selectedColor;
                final isWhite = opt == VehicleColorOption.white;
                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() => _selectedColor = opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? MarglyColors.royalBlue.withValues(alpha: 0.08)
                          : MarglyColors.pearlCanvas,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? MarglyColors.royalBlue : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Color(opt.colorHex),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isWhite
                                  ? const Color(0xFF94A3B8)
                                  : Colors.black.withValues(alpha: 0.14),
                              width: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          opt.label(isHi),
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? MarglyColors.royalBlue
                                : MarglyColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Vehicle Photo Upload Card
            _SheetFieldLabel(isHi ? 'व्हीकल का फ़ोटो (वैकल्पिक)' : 'Vehicle photo (optional)'),
            const SizedBox(height: 8),
            MarglyPressScale(
              pressedScale: 0.98,
              child: Material(
                color: _hasPhoto ? const Color(0xFFF0FDF4) : MarglyColors.pearlCanvas,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _pickPhotoSource(isHi),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _hasPhoto ? MarglyColors.emerald : MarglyColors.border,
                        width: _hasPhoto ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _hasPhoto
                                ? Color(_selectedColor.colorHex).withValues(
                                    alpha: _selectedColor == VehicleColorOption.white ? 1.0 : 0.18,
                                  )
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _hasPhoto
                                  ? MarglyColors.emerald.withValues(alpha: 0.5)
                                  : MarglyColors.border,
                            ),
                          ),
                          child: Icon(
                            _hasPhoto ? Icons.local_shipping_rounded : Icons.add_a_photo_outlined,
                            color: _hasPhoto
                                ? (_selectedColor == VehicleColorOption.white
                                    ? MarglyColors.royalBlue
                                    : Color(_selectedColor.colorHex))
                                : MarglyColors.royalBlue,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _hasPhoto
                                    ? (isHi ? 'व्हीकल का फ़ोटो जुड़ गया ✓' : 'Vehicle photo attached ✓')
                                    : (isHi ? 'गाड़ी का फ़ोटो जोड़ें' : 'Upload vehicle photo'),
                                style: TextStyle(
                                  fontSize: 13.6,
                                  fontWeight: FontWeight.w800,
                                  color: _hasPhoto
                                      ? MarglyColors.emeraldDark
                                      : MarglyColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _hasPhoto
                                    ? (_photoSource == 'demo:camera'
                                        ? (isHi ? 'कैमरा से संलग्न • बदलने हेतु टैप करें' : 'From camera • tap to change')
                                        : (isHi ? 'गैलरी से संलग्न • बदलने हेतु टैप करें' : 'From gallery • tap to change'))
                                    : (isHi ? 'कैमरा या गैलरी से साफ़ फ़ोटो चुनें' : 'Take or pick a clear front photo'),
                                style: const TextStyle(
                                  fontSize: 11.6,
                                  color: MarglyColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_hasPhoto)
                          IconButton(
                            tooltip: isHi ? 'फ़ोटो हटाएँ' : 'Remove photo',
                            icon: const Icon(Icons.close_rounded, size: 19, color: MarglyColors.textMuted),
                            onPressed: () => setState(() {
                              _hasPhoto = false;
                              _photoSource = null;
                            }),
                          )
                        else
                          const Icon(Icons.chevron_right_rounded, color: MarglyColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: MarglyColors.danger,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],

            const SizedBox(height: 22),

            SosPrimaryButton(
              label: isHi ? 'व्हीकल सेव करें' : 'Save vehicle',
              icon: Icons.check_circle_outline_rounded,
              color: MarglyColors.royalBlue,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetFieldLabel extends StatelessWidget {
  final String text;
  const _SheetFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.2,
          fontWeight: FontWeight.w700,
          color: MarglyColors.textSecondary,
        ),
      ),
    );
  }
}

InputDecoration _sheetInputDecoration({
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: MarglyColors.textMuted),
    prefixIcon: Icon(icon, size: 19, color: MarglyColors.royalBlue),
    filled: true,
    fillColor: MarglyColors.pearlCanvas,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: MarglyColors.royalBlue, width: 1.6),
    ),
  );
}
