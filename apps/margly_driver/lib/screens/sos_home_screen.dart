import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

class SosHomeScreen extends ConsumerStatefulWidget {
  const SosHomeScreen({super.key});

  @override
  ConsumerState<SosHomeScreen> createState() => _SosHomeScreenState();
}

class _SosHomeScreenState extends ConsumerState<SosHomeScreen> {
  TruckType _truckType = TruckType.wheeler12;
  IssueCategory _issue = IssueCategory.airBrake;
  bool _isEmergency = true;
  bool _hasVoiceNote = false;
  int _photoCount = 0;
  bool _submitting = false;
  final _regCtrl = TextEditingController(text: 'HR55AB1234');
  final _landmarkCtrl = TextEditingController(text: 'Near Neemrana Flyover, KM 122');
  String _direction = 'Delhi → Jaipur side';

  @override
  void dispose() {
    _regCtrl.dispose();
    _landmarkCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitSos() async {
    setState(() => _submitting = true);
    final user = ref.read(driverUserProvider);
    final repo = ref.read(driverRepositoryProvider);
    await repo.createSosJob(
      driverName: user.name,
      driverPhone: user.phone,
      truckRegistration: _regCtrl.text.trim(),
      truckType: _truckType,
      issue: _issue,
      landmarkText: _landmarkCtrl.text.trim(),
      highwayDirection: _direction,
      lat: 27.9881,
      lng: 76.3812,
      isEmergency: _isEmergency,
      hasActiveFleetPlan: user.hasActiveFleetPlan,
      hasVoiceNote: _hasVoiceNote,
      photoCount: _photoCount,
    );
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final user = ref.watch(driverUserProvider);
    final pricing = ref.read(driverRepositoryProvider).pricing;
    final emergencyFee = pricing.calculateEmergencyFee(
      isEmergencyRequested: _isEmergency,
      hasActiveFleetPlan: user.hasActiveFleetPlan,
      timestampUtc: DateTime.now().toUtc(),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Live GPS Highway Map Preview Card
            Container(
              height: 158,
              decoration: BoxDecoration(
                color: MarglyColors.midnightSlate,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: MarglyColors.royalBlue, width: 1.5),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _HighwayGridPainter()),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: MarglyColors.highwayOrange,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                                blurRadius: 18,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.local_shipping, color: Colors.white, size: 24),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'GPS Locked: 27.9881°N, 76.3812°E • NH-48',
                            style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: MarglyColors.emerald,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '5 Verified Garages Online',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Issue Category Chips
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('issue_category'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: IssueCategory.values.map((cat) {
                        final selected = cat == _issue;
                        return ChoiceChip(
                          label: Text(cat.label(isHi)),
                          selected: selected,
                          selectedColor: MarglyColors.highwayOrange,
                          backgroundColor: MarglyColors.pearlCanvas,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : MarglyColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => setState(() => _issue = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() => _hasVoiceNote = !_hasVoiceNote),
                            icon: Icon(
                              _hasVoiceNote ? Icons.mic : Icons.mic_none,
                              color: _hasVoiceNote ? MarglyColors.emeraldDark : MarglyColors.royalBlue,
                            ),
                            label: Text(_hasVoiceNote ? 'Voice Recorded (18s)' : s.t('voice_note')),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              side: BorderSide(
                                color: _hasVoiceNote ? MarglyColors.emerald : MarglyColors.border,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() => _photoCount = (_photoCount + 1) % 4),
                            icon: const Icon(Icons.add_a_photo_outlined, color: MarglyColors.royalBlue),
                            label: Text(_photoCount > 0 ? '$_photoCount Photo(s) (<200KB)' : s.t('add_photo')),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              side: const BorderSide(color: MarglyColors.border),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Truck, Landmark & Opposite-Lane Direction
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<TruckType>(
                            initialValue: _truckType,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: s.t('truck_type')),
                            items: TruckType.values
                                .map((t) => DropdownMenuItem(value: t, child: Text(t.label, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setState(() => _truckType = v ?? _truckType),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _regCtrl,
                            decoration: const InputDecoration(labelText: 'Truck No.'),
                            textCapitalization: TextCapitalization.characters,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _landmarkCtrl,
                      decoration: InputDecoration(
                        labelText: s.t('landmark_label'),
                        prefixIcon: const Icon(Icons.pin_drop_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _direction,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: s.t('direction_label')),
                      items: const [
                        DropdownMenuItem(value: 'Delhi → Jaipur side', child: Text('Delhi → Jaipur side')),
                        DropdownMenuItem(value: 'Jaipur → Delhi side', child: Text('Jaipur → Delhi side')),
                        DropdownMenuItem(value: 'Service Road / Dhaba', child: Text('Service Road / Dhaba')),
                      ],
                      onChanged: (v) => setState(() => _direction = v ?? _direction),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Priority Toggle + Transparent Fee Preview
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: _isEmergency,
                      activeTrackColor: MarglyColors.highwayOrange,
                      onChanged: (v) => setState(() => _isEmergency = v),
                      title: Text(
                        s.t('emergency_sos'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        user.hasActiveFleetPlan
                            ? s.t('fleet_zero_fee')
                            : (isHi ? 'प्रायोरिटी डिस्पैच (10 PM–6 AM पर स्वतः लागू)' : 'Priority dispatch (+₹299 surge)'),
                        style: TextStyle(
                          color: user.hasActiveFleetPlan ? MarglyColors.emeraldDark : MarglyColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Divider(),
                    TransparentFareRow(
                      label: s.t('inspection_fee'),
                      value: '₹${pricing.baseInspectionFee}',
                    ),
                    TransparentFareRow(
                      label: s.t('emergency_fee'),
                      value: emergencyFee == 0 ? '₹0' : '₹$emergencyFee',
                      valueColor: emergencyFee == 0 ? MarglyColors.emeraldDark : MarglyColors.highwayOrange,
                    ),
                    TransparentFareRow(
                      label: s.t('total_payable'),
                      value: '₹${pricing.baseInspectionFee + emergencyFee}',
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            SosPrimaryButton(
              label: _submitting ? 'Sending SOS...' : s.t('find_mechanic'),
              icon: Icons.bolt_rounded,
              onPressed: _submitting ? null : _submitSos,
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: () => ExternalLauncher.callNhaiHelpline(),
                icon: const Icon(Icons.phone_in_talk, color: MarglyColors.danger, size: 18),
                label: Text(
                  '${s.t('nhai_helpline')} • Free Highway Emergency Call',
                  style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighwayGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final road = Paint()
      ..color = MarglyColors.highwayOrange.withValues(alpha: 0.38)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.55, size.width, size.height * 0.22);
    canvas.drawPath(path, road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
