import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final List<String> _photoPaths = [];
  bool _submitting = false;
  bool _fetchingGps = false;
  double? _lat;
  double? _lng;
  String? _gpsAddress;
  String? _gpsError;
  String? _selectedVehicleId;
  final _landmarkCtrl = TextEditingController(
    text: MarglySupabase.isLive ? '' : 'Near Neemrana Flyover, KM 122',
  );
  String _direction = 'Delhi → Jaipur side';

  @override
  void initState() {
    super.initState();
    if (MarglySupabase.isLive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshLiveLocation(silent: true);
      });
    }
  }

  Future<void> _refreshLiveLocation({bool silent = false}) async {
    if (_fetchingGps) return;
    final isHi = ref.read(driverLanguageProvider) == AppLanguage.hi;
    setState(() {
      _fetchingGps = true;
      _gpsError = null;
    });
    final res = await MarglyDeviceLocation.fetchCurrentLocation(isHi: isHi);
    if (!mounted) return;
    if (res.hasCoords) {
      setState(() {
        _fetchingGps = false;
        _lat = res.lat;
        _lng = res.lng;
        _gpsAddress = res.address;
        _gpsError = null;
        if (res.address != null &&
            res.address!.isNotEmpty &&
            _landmarkCtrl.text.trim().isEmpty) {
          _landmarkCtrl.text = res.address!;
        }
      });
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHi
                  ? 'लाइव GPS अपडेट हो गया: ${res.formattedCoords}'
                  : 'Live GPS updated: ${res.formattedCoords}',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      setState(() {
        _fetchingGps = false;
        _gpsError = res.error;
      });
      if (!silent && res.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.error!),
            backgroundColor: MarglyColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openPhotoPickerSheet() async {
    final isHi = ref.read(driverLanguageProvider) == AppLanguage.hi;
    if (_photoPaths.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHi
                ? 'अधिकतम 4 फ़ोटो जोड़े जा सकते हैं।'
                : 'Maximum 4 photos can be attached.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'ब्रेकडाउन फ़ोटो जोड़ें' : 'Add breakdown photo',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: MarglyColors.orangeTint,
                child: Icon(Icons.camera_alt_rounded, color: MarglyColors.highwayOrange),
              ),
              title: Text(
                isHi ? 'कैमरा से फ़ोटो लें' : 'Take photo with Camera',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: MarglyColors.pearlCanvas,
                child: Icon(Icons.photo_library_rounded, color: MarglyColors.royalBlue),
              ),
              title: Text(
                isHi ? 'गैलरी से चुनें' : 'Choose from Gallery',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
          ],
        ),
      ),
    );

    if (choice == null) return;
    final path = choice == 'camera'
        ? await MarglyMediaPicker.pickFromCamera()
        : await MarglyMediaPicker.pickFromGallery();
    if (path != null && mounted) {
      setState(() => _photoPaths.add(path));
    }
  }

  @override
  void dispose() {
    _landmarkCtrl.dispose();
    super.dispose();
  }

  Vehicle? _resolveSelectedVehicle(List<Vehicle> vehicles) {
    if (vehicles.isEmpty) return null;
    final match = vehicles.where((v) => v.id == _selectedVehicleId);
    if (match.isNotEmpty) return match.first;
    return vehicles.first;
  }

  Future<void> _submitSos() async {
    final vehicles = ref.read(driverVehiclesProvider);
    final selectedVehicle = _resolveSelectedVehicle(vehicles);
    if (selectedVehicle == null) {
      final isHi = ref.read(driverLanguageProvider) == AppLanguage.hi;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHi
                ? 'कृपया पहले "मेरे व्हीकल" में कम से कम एक व्हीकल जोड़ें।'
                : 'Please add at least one vehicle in "My Vehicles" first.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final isHi = ref.read(driverLanguageProvider) == AppLanguage.hi;
    if (MarglySupabase.isLive && (_lat == null || _lng == null)) {
      await _refreshLiveLocation(silent: true);
    }
    final useLat = _lat ?? (MarglySupabase.isLive ? 0.0 : 27.9881);
    final useLng = _lng ?? (MarglySupabase.isLive ? 0.0 : 76.3812);
    if (MarglySupabase.isLive && (useLat == 0.0 && useLng == 0.0)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _gpsError ??
                  (isHi
                      ? 'कृपया पहले GPS चालू करके लाइव लोकेशन प्राप्त करें।'
                      : 'Please enable GPS and tap Refresh to get live location.'),
            ),
            backgroundColor: MarglyColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _submitting = true);
    final user = ref.read(driverUserProvider);
    final repo = ref.read(driverRepositoryProvider);
    try {
      await repo.createSosJob(
        driverName: user.name,
        driverPhone: user.phone,
        truckRegistration: selectedVehicle.registrationNumber,
        truckType: _truckType,
        issue: _issue,
        landmarkText: _landmarkCtrl.text.trim(),
        highwayDirection: _direction,
        lat: useLat,
        lng: useLng,
        isEmergency: _isEmergency,
        hasActiveFleetPlan: user.hasActiveFleetPlan,
        hasVoiceNote: _hasVoiceNote,
        photoCount: _photoPaths.length,
        vehicleColor:
            selectedVehicle.color.isNotEmpty ? selectedVehicle.color : null,
        hasVehiclePhoto: selectedVehicle.hasPhoto,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHi
                  ? 'SOS भेजने में दिक्कत आई: $e'
                  : 'Could not send SOS: $e',
            ),
            backgroundColor: MarglyColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  _IssueVisual _visualFor(IssueCategory cat) => switch (cat) {
        IssueCategory.tyre => const _IssueVisual(
            'assets/images/issue_tyre.png',
            'फटा / हवा कम',
            'Flat or burst',
          ),
        IssueCategory.engine => const _IssueVisual(
            'assets/images/issue_engine.png',
            'धुआँ / बंद',
            'Smoke or stall',
          ),
        IssueCategory.airBrake => const _IssueVisual(
            'assets/images/issue_air_brake.png',
            'ब्रेक जाम / लीक',
            'Jam or air leak',
          ),
        IssueCategory.battery => const _IssueVisual(
            'assets/images/issue_battery.png',
            'स्टार्ट नहीं',
            'Dead / no start',
          ),
        IssueCategory.clutchGearbox => const _IssueVisual(
            'assets/images/issue_clutch.png',
            'गियर / क्लच फँसा',
            'Gear stuck',
          ),
        IssueCategory.electrical => const _IssueVisual(
            'assets/images/issue_electrical.png',
            'लाइट / वायर',
            'Wiring / fuse',
          ),
        IssueCategory.fuelEmpty => const _IssueVisual(
            'assets/images/issue_fuel.png',
            'टंकी खाली',
            'Out of diesel',
          ),
        IssueCategory.towing => const _IssueVisual(
            'assets/images/issue_towing.png',
            'गाड़ी खींचें',
            'Lift & tow',
          ),
      };

  String _shortTruckLabel(TruckType type) => switch (type) {
        TruckType.mini => 'Mini',
        TruckType.wheeler6 => '6W',
        TruckType.wheeler10 => '10W',
        TruckType.wheeler12 => '12W',
        TruckType.wheeler14 => '14W',
        TruckType.trailer => 'Trailer',
      };

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final user = ref.watch(driverUserProvider);
    final vehicles = ref.watch(driverVehiclesProvider);
    final selectedVehicle = _resolveSelectedVehicle(vehicles);
    final pricing = ref.read(driverRepositoryProvider).pricing;
    final emergencyFee = pricing.calculateEmergencyFee(
      isEmergencyRequested: _isEmergency,
      hasActiveFleetPlan: user.hasActiveFleetPlan,
      timestampUtc: DateTime.now().toUtc(),
    );
    final totalFee = pricing.baseInspectionFee + emergencyFee;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          children: [
            // Unmistakable Driver Live Location Card (clear label, exact address, GPS & nearby count)
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: MarglyColors.highwayOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.my_location_rounded,
                            color: MarglyColors.highwayOrange,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _fetchingGps
                                    ? (isHi ? 'लाइव लोकेशन खोज रहे हैं...' : 'Fetching live GPS...')
                                    : (_lat != null && _lng != null)
                                        ? (isHi ? 'आपकी लाइव लोकेशन (GPS चालू)' : 'Your Live Location (GPS ON)')
                                        : (MarglySupabase.isLive
                                            ? (isHi ? 'GPS लोकेशन रिफ़्रेश करें' : 'Tap refresh for live GPS')
                                            : (isHi ? 'आपकी लाइव लोकेशन (GPS चालू)' : 'Your Live Location (GPS ON)')),
                                style: TextStyle(
                                  fontSize: 11.2,
                                  fontWeight: FontWeight.w800,
                                  color: _gpsError != null
                                      ? MarglyColors.danger
                                      : MarglyColors.emeraldDark,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _gpsAddress != null && _gpsAddress!.isNotEmpty
                                    ? _gpsAddress!
                                    : (_landmarkCtrl.text.trim().isNotEmpty
                                        ? _landmarkCtrl.text.trim()
                                        : (_gpsError ??
                                            (isHi
                                                ? 'सटीक जगह जानने के लिए रिफ़्रेश दबाएँ'
                                                : 'Tap refresh to fetch your exact location'))),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: MarglyColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MarglyPressScale(
                          pressedScale: 0.9,
                          child: IconButton(
                            tooltip: isHi ? 'लोकेशन रिफ़्रेश करें' : 'Refresh GPS',
                            onPressed: _fetchingGps
                                ? null
                                : () {
                                    HapticFeedback.lightImpact();
                                    _refreshLiveLocation(silent: false);
                                  },
                            icon: _fetchingGps
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.refresh_rounded, color: MarglyColors.royalBlue),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: MarglyColors.pearlCanvas,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.pin_drop_outlined, size: 14, color: MarglyColors.textMuted),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              (_lat != null && _lng != null)
                                  ? '${_lat!.toStringAsFixed(4)}°${_lat! >= 0 ? 'N' : 'S'}, ${_lng!.toStringAsFixed(4)}°${_lng! >= 0 ? 'E' : 'W'}'
                                  : (MarglySupabase.isLive
                                      ? (isHi ? 'GPS प्रतीक्षा में' : 'Waiting for GPS fix')
                                      : '27.9881°N, 76.3812°E • NH-48'),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.4,
                                fontWeight: FontWeight.w600,
                                color: MarglyColors.textSecondary,
                              ),
                            ),
                          ),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: (_lat != null || !MarglySupabase.isLive)
                                  ? MarglyColors.emerald
                                  : MarglyColors.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            MarglySupabase.isLive
                                ? (isHi ? 'लाइव GPS' : 'Live GPS')
                                : (isHi ? '5 मैकेनिक पास में' : '5 nearby mechanics'),
                            style: const TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.emeraldDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // STEP 1: Custom Illustrated Problem Grid (crystal-clear even without reading!)
            _StepHeader(
              number: '1',
              title: s.t('issue_category'),
              subtitle: isHi ? 'तस्वीर देखकर अपनी समस्या चुनें' : 'Tap the picture matching your problem',
            ),
            const SizedBox(height: 12),

            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 12.0;
                final tileW = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: IssueCategory.values.map((cat) {
                    final selected = cat == _issue;
                    final vis = _visualFor(cat);
                    return SizedBox(
                      width: tileW,
                      child: MarglyPressScale(
                        pressedScale: 0.95,
                        child: Material(
                          color: selected ? MarglyColors.orangeTint : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _issue = cat);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected ? MarglyColors.highwayOrange : MarglyColors.border,
                                  width: selected ? 2.0 : 1.0,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  if (selected)
                                    const Positioned(
                                      top: 0,
                                      right: 2,
                                      child: Icon(
                                        Icons.check_circle_rounded,
                                        size: 19,
                                        color: MarglyColors.highwayOrange,
                                      ),
                                    ),
                                  Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          vis.assetPath,
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.contain,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          cat.label(isHi),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: MarglyColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isHi ? vis.hintHi : vis.hintEn,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: MarglyColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 22),

            // Clearly separated WhatsApp-style Voice Note & Photo section
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                isHi ? 'आवाज़ या फ़ोटो जोड़ें (वैकल्पिक)' : 'Share voice or photo (optional)',
                style: const TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w700,
                  color: MarglyColors.textMuted,
                ),
              ),
            ),
            MarglyVoiceRecorder(
              isHi: isHi,
              onHasVoiceNoteChanged: (has) => setState(() => _hasVoiceNote = has),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: _MediaActionButton(
                icon: _photoPaths.isNotEmpty
                    ? Icons.add_a_photo_rounded
                    : Icons.camera_alt_outlined,
                label: _photoPaths.isNotEmpty
                    ? (isHi
                        ? '${_photoPaths.length}/4 फ़ोटो जुड़े (और जोड़ें)'
                        : '${_photoPaths.length}/4 photo(s) attached (add more)')
                    : (isHi ? 'ख़राब हिस्से की फ़ोटो लें' : 'Add breakdown photo'),
                active: _photoPaths.isNotEmpty,
                activeColor: MarglyColors.royalBlue,
                onTap: () {
                  HapticFeedback.lightImpact();
                  _openPhotoPickerSheet();
                },
              ),
            ),
            if (_photoPaths.isNotEmpty && !kIsWeb) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photoPaths.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final path = _photoPaths[idx];
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(path),
                            width: 76,
                            height: 76,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 76,
                              height: 76,
                              color: MarglyColors.pearlCanvas,
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 3,
                          right: 3,
                          child: InkWell(
                            onTap: () => setState(() => _photoPaths.removeAt(idx)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.black87,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 26),

            // STEP 2: Vehicle & Location (airy, un-cramped surface)
            _StepHeader(
              number: '2',
              title: isHi ? 'व्हीकल और लोकेशन' : 'Vehicle & location',
              subtitle: isHi ? 'व्हीकल का प्रकार व हाइवे साइड चुनें' : 'Select vehicle size and highway side',
            ),
            const SizedBox(height: 12),

            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Easy 1-tap visual vehicle size row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: TruckType.values.map((t) {
                          final selected = t == _truckType;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: MarglyPressScale(
                              pressedScale: 0.93,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _truckType = t);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected ? MarglyColors.royalBlue : MarglyColors.pearlCanvas,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.local_shipping_rounded,
                                        size: 16,
                                        color: selected ? Colors.white : MarglyColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _shortTruckLabel(t),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: selected ? Colors.white : MarglyColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Field 1: Saved Vehicle Dropdown (synced directly with "My Vehicles")
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FieldLabel(isHi ? 'व्हीकल चुनें (मेरे व्हीकल से)' : 'Select vehicle (from My Vehicles)'),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            final history = ref.read(driverTabHistoryProvider);
                            ref.read(driverTabHistoryProvider.notifier).state =
                                MarglyTabHistory.push(history, 1);
                            ref.read(driverTabIndexProvider.notifier).state = 1;
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Text(
                              isHi ? '+ व्हीकल जोड़ें' : '+ Add vehicle',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: MarglyColors.royalBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    if (vehicles.isEmpty)
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          final history = ref.read(driverTabHistoryProvider);
                          ref.read(driverTabHistoryProvider.notifier).state =
                              MarglyTabHistory.push(history, 1);
                          ref.read(driverTabIndexProvider.notifier).state = 1;
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: MarglyColors.orangeTint,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add_circle_outline_rounded, color: MarglyColors.highwayOrange, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isHi
                                      ? 'कोई सेव्ड व्हीकल नहीं है — जोड़ने के लिए टैप करें'
                                      : 'No saved vehicles — tap to add in My Vehicles',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: MarglyColors.highwayOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        key: ValueKey(selectedVehicle!.id),
                        initialValue: selectedVehicle.id,
                        isExpanded: true,
                        itemHeight: 56,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: MarglyColors.textPrimary,
                        ),
                        decoration: _cleanFieldDecoration(
                          hint: isHi ? 'व्हीकल नंबर चुनें' : 'Choose vehicle number',
                          icon: Icons.local_shipping_outlined,
                        ),
                        selectedItemBuilder: (context) => vehicles
                            .map(
                              (v) => Align(
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    if (v.colorOption != null) ...[
                                      Container(
                                        width: 11,
                                        height: 11,
                                        decoration: BoxDecoration(
                                          color: Color(v.colorOption!.colorHex),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: v.colorOption == VehicleColorOption.white
                                                ? const Color(0xFF94A3B8)
                                                : Colors.black.withValues(alpha: 0.16),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                    ],
                                    Expanded(
                                      child: Text(
                                        '${v.registrationNumber} • ${_shortTruckLabel(v.truckType)}${v.colorOption != null ? " • ${v.colorOption!.label(isHi)}" : ""}',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                          color: MarglyColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        items: vehicles
                            .map(
                              (v) => DropdownMenuItem<String>(
                                value: v.id,
                                child: Row(
                                  children: [
                                    if (v.colorOption != null) ...[
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Color(v.colorOption!.colorHex),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: v.colorOption == VehicleColorOption.white
                                                ? const Color(0xFF94A3B8)
                                                : Colors.black.withValues(alpha: 0.16),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            v.registrationNumber,
                                            style: const TextStyle(
                                              fontSize: 14.2,
                                              fontWeight: FontWeight.w800,
                                              color: MarglyColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '${v.truckType.label} • ${v.brandModel}${v.colorOption != null ? " • ${v.colorOption!.label(isHi)}" : ""}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.4,
                                              fontWeight: FontWeight.w500,
                                              color: MarglyColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (v.hasPhoto)
                                      const Icon(
                                        Icons.photo_camera_rounded,
                                        size: 16,
                                        color: MarglyColors.emeraldDark,
                                      ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          final picked = vehicles.firstWhere((v) => v.id == id);
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedVehicleId = picked.id;
                            _truckType = picked.truckType;
                          });
                        },
                      ),

                    const SizedBox(height: 18),

                    // Field 2: Landmark / KM Stone
                    _FieldLabel(s.t('landmark_label')),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _landmarkCtrl,
                      style: const TextStyle(
                        fontSize: 14.2,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _cleanFieldDecoration(
                        hint: isHi ? 'उदा. नीमराना फ़्लाईओवर, KM 122' : 'e.g. Neemrana Flyover, KM 122',
                        icon: Icons.pin_drop_outlined,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Field 3: Highway Direction
                    _FieldLabel(s.t('direction_label')),
                    const SizedBox(height: 7),
                    DropdownButtonFormField<String>(
                      initialValue: _direction,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 14.2,
                        fontWeight: FontWeight.w600,
                        color: MarglyColors.textPrimary,
                      ),
                      decoration: _cleanFieldDecoration(
                        hint: isHi ? 'हाइवे साइड चुनें' : 'Select highway side',
                        icon: Icons.alt_route_rounded,
                      ),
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

            const SizedBox(height: 26),

            // STEP 3: Simple Service Speed Selection (Normal vs Emergency)
            _StepHeader(
              number: '3',
              title: isHi ? 'कितनी जल्दी मदद चाहिए?' : 'Service speed',
              subtitle: isHi ? 'पक्का बेस इंस्पेक्शन चार्ज देखें' : 'Transparent base inspection charge',
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _SpeedOptionCard(
                    title: isHi ? 'सामान्य' : 'Standard',
                    price: '₹${pricing.baseInspectionFee}',
                    subtitle: isHi ? 'नॉर्मल डिस्पैच' : 'Regular queue',
                    icon: Icons.schedule_rounded,
                    selected: !_isEmergency,
                    accent: MarglyColors.royalBlue,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isEmergency = false);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SpeedOptionCard(
                    title: isHi ? 'तुरंत / रात' : 'Emergency',
                    price: user.hasActiveFleetPlan
                        ? '₹${pricing.baseInspectionFee}'
                        : '₹${pricing.baseInspectionFee + 299}',
                    subtitle: user.hasActiveFleetPlan
                        ? (isHi ? 'फ़्लीट प्लान ₹0' : 'Fleet ₹0 surge')
                        : (isHi ? 'सबसे तेज़ अलर्ट' : 'Priority dispatch'),
                    icon: Icons.bolt_rounded,
                    selected: _isEmergency,
                    accent: MarglyColors.highwayOrange,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isEmergency = true);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            // Clean single total strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isHi ? 'कुल इंस्पेक्शन चार्ज' : 'Total inspection fee',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: MarglyColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₹$totalFee',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: MarglyColors.royalBlue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Big Tactile SOS CTA Button
            SosPrimaryButton(
              label: _submitting
                  ? (isHi ? 'SOS भेजा जा रहा है...' : 'Sending SOS...')
                  : s.t('find_mechanic'),
              icon: Icons.bolt_rounded,
              onPressed: _submitting ? null : _submitSos,
            ),

            const SizedBox(height: 12),
            Center(
              child: MarglyPressScale(
                pressedScale: 0.95,
                child: TextButton.icon(
                  onPressed: () => ExternalLauncher.callNhaiHelpline(),
                  icon: const Icon(Icons.phone_in_talk_rounded, color: MarglyColors.danger, size: 18),
                  label: Text(
                    isHi ? 'NHAI 1033 • फ़्री हाइवे हेल्पलाइन' : 'NHAI 1033 • Free Highway Helpline',
                    style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueVisual {
  final String assetPath;
  final String hintHi;
  final String hintEn;
  const _IssueVisual(this.assetPath, this.hintHi, this.hintEn);
}

class _StepHeader extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _StepHeader({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: MarglyColors.royalBlue,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: MarglyColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: MarglyColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.95,
      child: Material(
        color: active ? activeColor.withValues(alpha: 0.1) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? activeColor : MarglyColors.border,
                width: active ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: active ? activeColor : MarglyColors.royalBlue),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.2,
                      fontWeight: FontWeight.w700,
                      color: active ? activeColor : MarglyColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedOptionCard extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _SpeedOptionCard({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.96,
      child: Material(
        color: selected ? accent.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? accent : MarglyColors.border,
                width: selected ? 2.0 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: selected ? accent : MarglyColors.textMuted),
                    const Spacer(),
                    if (selected)
                      Icon(Icons.check_circle_rounded, size: 18, color: accent),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: MarglyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  price,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: selected ? accent : MarglyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: MarglyColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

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

InputDecoration _cleanFieldDecoration({
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: MarglyColors.textMuted,
      fontWeight: FontWeight.w500,
    ),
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
